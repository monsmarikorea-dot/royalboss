import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/google_loopback.dart';
import 'package:royalboss/core/frame_menus.dart';
import 'package:royalboss/core/group_auth.dart';
import 'package:royalboss/core/policy.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 구글 로그인 종단 검증: 실제 관리 서버 + 실제 클라이언트 로그인 코드 + '가짜 구글'(토큰 서버).
/// 가짜 구글은 진짜처럼 PKCE·클라이언트 ID·시크릿·redirect_uri를 검사한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  const clientId = 'rb-test.apps.googleusercontent.com';
  const secret = 's3cret';

  late Directory tmp;
  late AdminServer s;
  late HttpServer google;
  late Settings st;
  final issued = <String, Map<String, String>>{}; // code → {challenge, redirect, email, aud}
  late String who; // 브라우저에서 로그인하는 사람
  late String browserMode; // ok | deny | wrongstate-then-ok
  var browserOpened = 0;

  Future<void> browser(Uri url) async {
    browserOpened++;
    final q = url.queryParameters;
    expect(q['client_id'], clientId);
    expect(q['response_type'], 'code');
    expect(q['code_challenge_method'], 'S256');
    expect(q['scope'], contains('email'));
    final redirect = q['redirect_uri']!;
    expect(Uri.parse(redirect).host, '127.0.0.1');
    if (browserMode == 'deny') {
      await http.get(Uri.parse('$redirect/?error=access_denied&state=${q['state']}'));
      return;
    }
    final code = 'code-${issued.length}';
    issued[code] = {'challenge': q['code_challenge']!, 'redirect': redirect, 'email': who, 'aud': clientId};
    if (browserMode == 'wrongstate-then-ok') {
      await http.get(Uri.parse('$redirect/?code=evil&state=forged')); // 다른 페이지가 끼어든 위조 요청
    }
    await http.get(Uri.parse('$redirect/?code=$code&state=${q['state']}'));
  }

  setUp(() async {
    issued.clear();
    browserOpened = 0;
    who = 'kim@gmail.com';
    browserMode = 'ok';
    google = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    google.listen((req) async {
      final f = Uri.splitQueryString(await utf8.decodeStream(req));
      void send(int code, Map j) {
        req.response
          ..statusCode = code
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(j));
        req.response.close();
      }

      if (req.uri.path == '/token') {
        final c = issued[f['code']];
        final okPkce = c != null &&
            base64Url.encode(sha256.convert(ascii.encode(f['code_verifier'] ?? '')).bytes).replaceAll('=', '') == c['challenge'];
        if (c == null || !okPkce || f['client_id'] != clientId || f['client_secret'] != secret || f['redirect_uri'] != c['redirect']) {
          return send(400, {'error': 'invalid_grant'});
        }
        return send(200, {'id_token': 'idt|${c['aud']}|${c['email']}'});
      }
      if (req.uri.path == '/tokeninfo') {
        final p = (f['id_token'] ?? '').split('|');
        if (p.length != 3 || p[0] != 'idt') return send(400, {'error': 'invalid_token'});
        return send(200, {
          'aud': p[1], 'email': p[2], 'email_verified': 'true',
          'exp': '${DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000}'
        });
      }
      send(404, {});
    });
    final gbase = 'http://127.0.0.1:${google.port}';

    tmp = Directory.systemTemp.createTempSync('rb_glogin');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    s
      ..googleTokenUrl = '$gbase/token'
      ..googleTokenInfoUrl = '$gbase/tokeninfo';
    await s.setGoogleOAuth(clientId, secret);
    await s.start(port: 0);
    await s.createGroup('영업팀');
    SharedPreferences.setMockInitialValues({});
    st = await Settings.load();
    st.adminUrl = 'http://127.0.0.1:${s.port}';
  });
  tearDown(() async {
    await s.stop();
    await google.close(force: true);
    tmp.deleteSync(recursive: true);
  });

  GroupAuth auth({Duration timeout = const Duration(seconds: 5)}) => GroupAuth(st,
      google: LoopbackGoogleSignIn(st, openBrowser: browser, authEndpoint: 'http://127.0.0.1:${google.port}/auth', timeout: timeout));

  test('브라우저 로그인 → 신청 접수 → 허용 → 채팅 열림(처음부터 끝까지)', () async {
    final a = auth();
    expect(await a.signInAndEnroll('영업팀', device: 'PC-1'), 'pending');
    expect(browserOpened, 1);
    expect(s.memberByEmail('kim@gmail.com')?['groupName'], '영업팀');
    expect(a.chatUnlocked, isFalse);
    await s.setMemberAllowed('kim@gmail.com', true);
    expect(await a.refreshStatus(), 'allowed');
    expect(browserOpened, 1, reason: '허용 확인에 브라우저를 다시 열지 않음');
    expect(a.chatUnlocked, isTrue);
    expect(st.accountToken, isNotEmpty);
  });

  test('구글 계정으로 확인된 사람에게 계정별·프레임별 메뉴가 그대로 내려간다', () async {
    final a = auth();
    await a.signInAndEnroll('영업팀', device: 'PC-1');
    await s.setMemberAllowed('kim@gmail.com', true);
    expect(await a.refreshStatus(), 'allowed');
    // 관리자 화면의 계정 목록에 구글 계정이 그대로 보인다.
    expect(s.accounts.keys, contains('g:kim@gmail.com'));
    expect((s.accounts['g:kim@gmail.com'] as Map)['authMethod'], 'google');
    await s.setFrameMenus('g:kim@gmail.com', 'claude', ['projects', 'usage']);
    await s.setFrameMenus('g:kim@gmail.com', 'free', []);
    final pol = Policy(st);
    await pol.sync();
    expect(st.frameMenus, {'claude': ['projects', 'usage'], 'free': <String>[]});
    expect(FrameMenus.open(st.frameMenus, 'claude', 'projects'), true);
    expect(FrameMenus.open(st.frameMenus, 'claude', 'keys'), false);
    expect(FrameMenus.open(st.frameMenus, 'free', 'projects'), false);
    expect(FrameMenus.open(st.frameMenus, 'gemini', 'keys'), true, reason: '정하지 않은 프레임은 전부 열림');
    // 다른 구글 계정은 영향받지 않는다.
    who = 'lee@gmail.com';
    SharedPreferences.setMockInitialValues({});
    final st2 = await Settings.load()..adminUrl = st.adminUrl;
    final b = GroupAuth(st2, google: LoopbackGoogleSignIn(st2, openBrowser: browser, authEndpoint: 'http://127.0.0.1:${google.port}/auth'));
    await b.signInAndEnroll('영업팀', device: 'PC-2');
    await s.setMemberAllowed('lee@gmail.com', true);
    await b.refreshStatus();
    await Policy(st2).sync();
    expect(st2.frameMenus, isEmpty);
    // 허용을 취소하면 토큰이 죽어 더는 권한을 받지 못한다(메뉴 제한은 마지막 상태로 남는다).
    await s.setMemberAllowed('kim@gmail.com', false);
    await pol.sync();
    expect(st.frameMenus['free'], isEmpty);
  });

  test('설치 직후: 서버 주소를 몰라도 구글 확인을 요구하는 서버를 찾아 잠그고, 그룹 이름 없이 구글 계정만으로 확인받는다', () async {
    SharedPreferences.setMockInitialValues({});
    final fresh = await Settings.load(); // 방금 설치한 클라이언트: 서버 주소 없음
    final a = GroupAuth(fresh,
        candidates: () async => ['http://127.0.0.1:1', 'http://127.0.0.1:${s.port}'], // 죽은 주소가 앞에 있어도 찾는다
        google: LoopbackGoogleSignIn(fresh, openBrowser: browser, authEndpoint: 'http://127.0.0.1:${google.port}/auth'));
    expect(a.chatUnlocked, isTrue, reason: '서버를 찾기 전');
    expect(await a.findVerifyServer(), isTrue);
    expect(a.chatUnlocked, isFalse, reason: '찾은 순간부터 구글 확인 전에는 잠김');
    expect(await a.signInAndEnroll('', device: 'DESKTOP-KIM', hw: 'HW-12AB-34CD-56EF-7890'), 'pending');
    final m = s.memberByEmail('kim@gmail.com')!;
    expect(m['groupName'], AdminServer.defaultGroupName);
    expect(m['device'], 'DESKTOP-KIM');
    expect(m['hw'], 'HW-12AB-34CD-56EF-7890');
    expect(m['ip'], '127.0.0.1');
    expect(a.chatUnlocked, isFalse, reason: '관리자가 허용하기 전');
    await s.setMemberAllowed('kim@gmail.com', true);
    // PC 이름이 바뀌어도 다음 확인 때 관리자 화면에 반영된다.
    expect(await a.refreshStatus(device: 'DESKTOP-KIM2', hw: 'HW-12AB-34CD-56EF-7890'), 'allowed');
    expect(s.memberByEmail('kim@gmail.com')!['device'], 'DESKTOP-KIM2');
    expect(a.chatUnlocked, isTrue);
    // 이상한 하드웨어 코드는 저장하지 않는다.
    await a.refreshStatus(device: 'DESKTOP-KIM2', hw: '<script>alert(1)</script>');
    expect(s.memberByEmail('kim@gmail.com')!['hw'], 'HW-12AB-34CD-56EF-7890');
  });

  test('구글 확인이 꺼진 서버는 설치 직후 잠그지 않는다(지금까지와 같음)', () async {
    final tmp2 = Directory.systemTemp.createTempSync('rb_nog');
    final plain = AdminServer(File('${tmp2.path}/admin.json'));
    await plain.load();
    await plain.start(port: 0);
    addTearDown(() async {
      await plain.stop();
      tmp2.deleteSync(recursive: true);
    });
    SharedPreferences.setMockInitialValues({});
    final fresh = await Settings.load();
    final a = GroupAuth(fresh, candidates: () async => ['http://127.0.0.1:${plain.port}']);
    expect(await a.findVerifyServer(), isFalse);
    expect(fresh.adminUrl, isEmpty);
    expect(a.chatUnlocked, isTrue);
  });

  test('위조된 응답(state 불일치)은 무시하고 진짜 응답만 받는다', () async {
    browserMode = 'wrongstate-then-ok';
    expect(await auth().signInAndEnroll('영업팀'), 'pending');
    expect(s.members.length, 1);
  });

  test('사용자가 구글에서 취소하면 안내하고 아무것도 등록하지 않는다', () async {
    browserMode = 'deny';
    await expectLater(auth().signInAndEnroll('영업팀'), throwsA(contains('취소')));
    expect(s.members, isEmpty);
  });

  test('브라우저에서 아무것도 안 하면 시간 초과로 끝난다(멈추지 않음)', () async {
    final a = GroupAuth(st,
        google: LoopbackGoogleSignIn(st, openBrowser: (_) async {}, timeout: const Duration(milliseconds: 300)));
    await expectLater(a.signInAndEnroll('영업팀'), throwsA(contains('시간')));
  });

  test('다른 앱용으로 발급된 구글 토큰은 거절(사칭 방지)', () async {
    final r = await http.post(Uri.parse('${st.adminUrl}/api/enroll'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({'idToken': 'idt|other-app.apps.googleusercontent.com|kim@gmail.com', 'groupName': '영업팀'}));
    expect(r.statusCode, 401);
    expect(s.members, isEmpty);
  });

  test('PKCE 검증값이 틀리거나 로그인 경로가 이 PC가 아니면 교환 거절', () async {
    issued['c1'] = {'challenge': 'x', 'redirect': 'http://127.0.0.1:9', 'email': who, 'aud': clientId};
    Future<int> ex(Map b) async => (await http.post(Uri.parse('${st.adminUrl}/api/google_exchange'),
            headers: {'content-type': 'application/json'}, body: jsonEncode(b)))
        .statusCode;
    expect(await ex({'code': 'c1', 'codeVerifier': 'wrong', 'redirectUri': 'http://127.0.0.1:9'}), 400);
    expect(await ex({'code': 'c1', 'codeVerifier': 'v', 'redirectUri': 'https://evil.example/cb'}), 400);
  });

  test('시크릿은 서버 밖으로 나가지 않는다(healthz에는 클라이언트 ID만)', () async {
    final h = (await http.get(Uri.parse('${st.adminUrl}/healthz'))).body;
    expect(h, contains(clientId));
    expect(h, isNot(contains(secret)));
  });
}
