import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'group_auth.dart';
import 'settings.dart';
import 'i18n.dart';

/// 구글 로그인 때 함께 받는 권한.
/// openid·email = 누구인지 확인. drive.appdata = 앱 전용 숨은 폴더(PC 간 공유용, 사용자 드라이브 파일은 못 봄).
/// 공유 기능을 나중에 켜도 다시 로그인하지 않게 처음부터 함께 받는다(민감하지 않은 권한이라 구글 검토 불필요).
const kGoogleScopes = 'openid email https://www.googleapis.com/auth/drive.appdata';

/// 빌드 때 넣는 기본 구글 OAuth 클라이언트(데스크톱 앱 유형). 없으면 관리자 툴에서 넣는다.
/// 데스크톱 앱의 클라이언트 보안 비밀은 구글 문서상 비밀로 취급되지 않는다(앱 안에 들어가도 됨).
const kGoogleClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');
const kGoogleClientSecret = String.fromEnvironment('GOOGLE_CLIENT_SECRET');

/// 시스템 브라우저 + 이 PC 임시 주소(127.0.0.1) + PKCE로 구글 인가 코드를 받고, [exchange]로 토큰을 바꾼다.
/// 관리자 툴(서버가 같은 프로그램 안)과 클라이언트(관리 서버에 교환을 맡김)가 함께 쓴다.
/// 반환: exchange가 돌려준 맵(idToken·refreshToken). 취소·실패면 null이고 [onError]에 사유.
Future<Map<String, dynamic>?> googleDesktopLogin({
  required String clientId,
  required Future<void> Function(Uri url) openBrowser,
  required Future<Map<String, dynamic>> Function(String code, String verifier, String redirect) exchange,
  String authEndpoint = 'https://accounts.google.com/o/oauth2/v2/auth',
  String scopes = kGoogleScopes,
  Duration timeout = const Duration(minutes: 3),
  void Function(String why)? onError,
}) async {
  String rand(int bytes) {
    final r = Random.secure();
    return base64Url.encode(List<int>.generate(bytes, (_) => r.nextInt(256))).replaceAll('=', '');
  }

  HttpServer? local;
  try {
    local = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final redirect = 'http://127.0.0.1:${local.port}';
    final state = rand(16);
    final verifier = rand(48);
    final challenge = base64Url.encode(sha256.convert(ascii.encode(verifier)).bytes).replaceAll('=', '');
    final url = Uri.parse(authEndpoint).replace(queryParameters: {
      'client_id': clientId, 'redirect_uri': redirect, 'response_type': 'code',
      'scope': scopes, 'state': state, 'code_challenge': challenge, 'code_challenge_method': 'S256',
      'prompt': 'select_account', 'access_type': 'offline', 'include_granted_scopes': 'true',
    });
    final waiting = _waitForCode(local, state, timeout, onError);
    await openBrowser(url);
    final code = await waiting;
    if (code == null) return null;
    return await exchange(code, verifier, redirect);
  } on TimeoutException {
    onError?.call(T.s('로그인 시간이 지났습니다. 다시 시도해 주세요'));
    return null;
  } catch (e) {
    onError?.call(T.s('구글 로그인 중 문제가 생겼습니다: {0}', [e]));
    return null;
  } finally {
    await local?.close(force: true);
  }
}

/// 브라우저가 돌아오길 기다린다. state가 맞는 요청만 받고, 나머지는 무시한다.
Future<String?> _waitForCode(HttpServer local, String state, Duration timeout, void Function(String)? onError) async {
  await for (final req in local.timeout(timeout)) {
    final q = req.uri.queryParameters;
    final ok = q['state'] == state && (q['code'] ?? '').isNotEmpty;
    final denied = q['state'] == state && q.containsKey('error');
    req.response
      ..headers.contentType = ContentType.html
      ..write('<!doctype html><meta charset="utf-8"><title>ROYALBOSS</title>'
          '<body style="font-family:sans-serif;text-align:center;padding-top:15vh">'
          '<h2>${ok ? T.s('로그인되었습니다') : T.s('로그인하지 못했습니다')}</h2>'
          '<p>${T.s('이 창을 닫고 ROYALBOSS로 돌아가세요.')}</p></body>');
    await req.response.close();
    if (ok) return q['code'];
    if (denied) {
      onError?.call(T.s('구글 로그인을 취소했습니다'));
      return null;
    }
  }
  return null;
}

/// 데스크톱(윈도우) 구글 로그인: 기본 브라우저를 열고 이 PC의 임시 주소(127.0.0.1)로
/// 결과를 돌려받는 표준 방식(OAuth 인가 코드 + PKCE).
///
/// 클라이언트 ID는 관리 서버가 알려 주고(/healthz), 받은 코드는 관리 서버가 구글 토큰으로
/// 바꾼다 — 시크릿과 토큰 교환은 서버에만 있고, 앱에는 구글 비밀값이 들어가지 않는다.
class LoopbackGoogleSignIn implements GoogleSignInProvider {
  LoopbackGoogleSignIn(this.settings,
      {required this.openBrowser,
      http.Client? client,
      this.authEndpoint = 'https://accounts.google.com/o/oauth2/v2/auth',
      this.timeout = const Duration(minutes: 3)})
      : _c = client ?? http.Client();

  final Settings settings;
  final Future<void> Function(Uri url) openBrowser;
  final http.Client _c;
  final String authEndpoint;
  final Duration timeout;

  /// 마지막 실패 사유(화면 안내용). 성공하면 빈 문자열.
  @override
  String lastError = '';

  @override
  String email = '';

  String get _server => settings.adminUrl.replaceAll(RegExp(r'/$'), '');

  /// 드라이브 앱 폴더용 갱신 토큰(받았으면). 클라이언트는 기기 보안 저장소에 둔다.
  String refreshToken = '';

  @override
  Future<String?> signIn() async {
    lastError = '';
    if (settings.adminUrl.isEmpty) {
      lastError = T.s('관리 서버를 먼저 찾아야 합니다');
      return null;
    }
    try {
      // 1) 서버가 쓰는 구글 클라이언트 ID
      final h = await _c.get(Uri.parse('$_server/healthz')).timeout(const Duration(seconds: 8));
      final clientId = h.statusCode == 200 ? '${(jsonDecode(utf8.decode(h.bodyBytes)) as Map)['googleClientId'] ?? ''}' : '';
      if (clientId.isEmpty) {
        lastError = T.s('이 서버에 구글 로그인이 아직 설정되지 않았습니다. 관리자에게 문의하세요');
        return null;
      }
      // 2) 브라우저 로그인 → 3) 관리 서버가 코드를 구글 토큰으로 교환(시크릿은 서버에만)
      final r = await googleDesktopLogin(
        clientId: clientId,
        openBrowser: openBrowser,
        authEndpoint: authEndpoint,
        timeout: timeout,
        onError: (w) => lastError = w,
        exchange: (code, verifier, redirect) async {
          final x = await _c
              .post(Uri.parse('$_server/api/google_exchange'),
                  headers: {'content-type': 'application/json'},
                  body: jsonEncode({'code': code, 'codeVerifier': verifier, 'redirectUri': redirect}))
              .timeout(const Duration(seconds: 20));
          final j = jsonDecode(utf8.decode(x.bodyBytes)) as Map;
          if (x.statusCode != 200) throw '${j['error'] ?? T.s('구글 로그인 확인에 실패했습니다')}';
          return j.cast<String, dynamic>();
        },
      );
      if (r == null) return null;
      refreshToken = '${r['refreshToken'] ?? ''}';
      return '${r['idToken']}';
    } on TimeoutException {
      lastError = T.s('로그인 시간이 지났습니다. 다시 시도해 주세요');
      return null;
    } catch (e) {
      lastError = '$e';
      return null;
    }
  }

  @override
  Future<void> signOut() async => email = '';
}
