import 'dart:convert';

import 'package:http/http.dart' as http;

import 'settings.dart';

/// 구글 로그인 제공자(주입형). 실제 구현은 플랫폼의 google_sign_in 플러그인으로 연결하고,
/// 테스트·미구성 환경에서는 가짜/스텁을 주입한다. idToken은 서버가 구글에 검증한다.
abstract class GoogleSignInProvider {
  Future<String?> signIn(); // 성공 시 idToken, 취소/실패 시 null
  Future<void> signOut();
  String get email; // 마지막 로그인 이메일(표시용)
}

/// 아직 플러그인을 안 붙인 기본 스텁 — "구글 로그인 미구성"으로 안내만.
class StubGoogleSignIn implements GoogleSignInProvider {
  @override
  String email = '';
  @override
  Future<String?> signIn() async => null;
  @override
  Future<void> signOut() async => email = '';
}

/// 그룹 가입(구글 로그인) + 관리자 허용 게이트.
///
/// 흐름: 구글 로그인 → 그룹 이름 입력 + 이용 신청(enroll) → 관리자가 '허용'하면 allowed →
/// 채팅 잠금 해제. 상태는 서버에 물어 갱신(refreshStatus). 차단(blocked)은 허용보다 우선.
class GroupAuth {
  GroupAuth(this.settings, {http.Client? client, GoogleSignInProvider? google})
      : _c = client ?? http.Client(),
        google = google ?? StubGoogleSignIn();
  final Settings settings;
  final http.Client _c;
  final GoogleSignInProvider google;

  String _lastIdToken = '';

  String get status => settings.memberStatus;
  String get email => settings.googleEmail;

  /// 그룹 게이트가 켜진 서버에 연결됐고 아직 '허용'이 아니면 채팅을 잠근다.
  /// 단독/게이트 없는 서버면 항상 열림(기존 동작 유지).
  bool get chatUnlocked {
    if (settings.adminUrl.isEmpty || !settings.groupGateEnabled) return true;
    return settings.memberStatus == 'allowed';
  }

  /// 사용자에게 보여줄 잠금 사유(열려 있으면 빈 문자열).
  String get lockReason {
    if (chatUnlocked) return '';
    switch (settings.memberStatus) {
      case 'pending':
        return '관리자 승인 대기 중입니다. 허용되면 바로 열립니다.';
      case 'blocked':
        return '이 계정은 차단되었습니다. 관리자에게 문의하세요.';
      default:
        return '구글 로그인 후 그룹 이용 신청을 해 주세요.';
    }
  }

  Uri _u(String p) => Uri.parse('${settings.adminUrl.replaceAll(RegExp(r'/$'), '')}$p');

  /// 구글 로그인 → 그룹 이름으로 이용 신청. 반환: 현재 상태 문자열.
  Future<String> signInAndEnroll(String groupName, {String device = ''}) async {
    final token = await google.signIn();
    if (token == null) throw '구글 로그인이 취소되었거나 실패했습니다';
    _lastIdToken = token;
    if (settings.adminUrl.isEmpty) throw '먼저 관리 서버에 연결해 주세요';
    final r = await _c
        .post(_u('/api/enroll'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({'idToken': token, 'groupName': groupName, 'device': device}))
        .timeout(const Duration(seconds: 15));
    final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
    if (r.statusCode != 200) throw '${j['error'] ?? '가입 신청 실패'}';
    settings.googleEmail = '${j['email'] ?? google.email}';
    settings.groupNameWanted = groupName.trim();
    settings.memberStatus = '${j['status'] ?? 'pending'}';
    settings.groupId = '${j['groupId'] ?? settings.groupId}';
    settings.groupGateEnabled = true;
    await settings.save();
    return settings.memberStatus;
  }

  /// 서버에 현재 허용 상태를 다시 묻는다(승인됐는지 폴링). idToken이 없으면 다시 로그인.
  Future<String> refreshStatus() async {
    if (settings.adminUrl.isEmpty) return settings.memberStatus;
    var token = _lastIdToken;
    if (token.isEmpty) {
      final t = await google.signIn();
      if (t == null) return settings.memberStatus;
      token = _lastIdToken = t;
    }
    final r = await _c
        .post(_u('/api/member_status'),
            headers: {'content-type': 'application/json'}, body: jsonEncode({'idToken': token}))
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) return settings.memberStatus;
    final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
    settings.googleEmail = '${j['email'] ?? settings.googleEmail}';
    settings.memberStatus = '${j['status'] ?? settings.memberStatus}';
    if ('${j['groupId'] ?? ''}'.isNotEmpty) settings.groupId = '${j['groupId']}';
    await settings.save();
    return settings.memberStatus;
  }

  Future<void> signOutGoogle() async {
    await google.signOut();
    _lastIdToken = '';
    settings.googleEmail = '';
    settings.memberStatus = '';
    await settings.save();
  }
}
