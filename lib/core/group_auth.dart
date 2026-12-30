import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import 'discovery.dart';
import 'i18n.dart';
import 'settings.dart';

/// 구글 로그인 제공자(주입형). 실제 구현은 플랫폼의 google_sign_in 플러그인으로 연결하고,
/// 테스트·미구성 환경에서는 가짜/스텁을 주입한다. idToken은 서버가 구글에 검증한다.
abstract class GoogleSignInProvider {
  Future<String?> signIn(); // 성공 시 idToken, 취소/실패 시 null
  String get lastError; // 실패 사유(없으면 빈 문자열)
  Future<void> signOut();
  String get email; // 마지막 로그인 이메일(표시용)
}

/// 아직 플러그인을 안 붙인 기본 스텁 — "구글 로그인 미구성"으로 안내만.
class StubGoogleSignIn implements GoogleSignInProvider {
  @override
  String email = '';
  @override
  String get lastError => T.s('이 기기에서는 구글 로그인을 아직 지원하지 않습니다');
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
  GroupAuth(this.settings, {http.Client? client, GoogleSignInProvider? google, this.candidates})
      : _c = client ?? http.Client(),
        google = google ?? StubGoogleSignIn();
  final Settings settings;
  final http.Client _c;
  final GoogleSignInProvider google;

  /// 서버 후보 주소를 내는 함수(테스트 주입용). 기본: 같은 PC(루프백) + 같은 네트워크 방송 탐색.
  final Future<List<String>> Function()? candidates;

  Future<List<String>> _candidates() async =>
      candidates != null ? candidates!() : [...Discovery.loopbackCandidates(), ...await Discovery.lanSearch(service: 'admin')];

  /// 서버 주소를 몰라도 그룹 이름만으로 그 그룹이 있는 관리 서버를 찾아 붙는다.
  /// (같은 PC 또는 같은 네트워크. 밖에서 접속할 때는 설정에 서버 주소를 넣는다.)
  Future<bool> locateServer(String groupName) async {
    for (final url in await _candidates()) {
      try {
        final r = await _c
            .post(Uri.parse('$url/api/group_exists'),
                headers: {'content-type': 'application/json'}, body: jsonEncode({'name': groupName}))
            .timeout(const Duration(seconds: 4));
        if (r.statusCode == 200 && (jsonDecode(utf8.decode(r.bodyBytes)) as Map)['exists'] == true) {
          settings.adminUrl = url;
          await settings.save();
          return true;
        }
      } catch (_) {}
    }
    return false;
  }

  /// 설치 직후(서버 주소가 아직 없을 때): 같은 PC·같은 네트워크에서 **구글 확인을 요구하는** 관리 서버를 찾는다.
  /// 찾으면 그 서버에 붙고 잠금을 건다 → 구글 계정으로 확인받기 전에는 쓸 수 없다. 못 찾으면 false.
  Future<bool> findVerifyServer() async {
    if (settings.adminUrl.isNotEmpty) return false;
    for (final url in await _candidates()) {
      try {
        final r = await _c.get(Uri.parse('$url/healthz')).timeout(const Duration(seconds: 4));
        if (r.statusCode != 200) continue;
        final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
        if (j['service'] == 'admin' && j['googleRequired'] == true) {
          settings
            ..adminUrl = url
            ..googleRequired = true
            ..groupGateEnabled = true;
          await settings.save();
          return true;
        }
      } catch (_) {}
    }
    return false;
  }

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
        return T.of('gatePending');
      case 'blocked':
        return T.of('gateBlocked');
      case 'pc_limit':
        return T.s('이 계정은 설치 PC {0}대를 모두 쓰고 있습니다. "이 PC로 옮기기"를 누르면 가장 오래 안 쓴 PC를 해제하고 이 PC에서 씁니다. 대수를 늘리려면 관리자에게 문의하세요.', [pcLimitMax]);
      default:
        return T.of(settings.googleRequired ? 'gateApplyGoogle' : 'gateApply');
    }
  }

  /// 서버 응답(가입/상태)을 설정에 반영: 상태·그룹·게이트 여부, 허용이면 접속 토큰까지.
  /// 허용이 아니면 구글로 받았던 토큰은 지운다(취소·차단·삭제 즉시 반영).
  void _applyStatus(Map j) {
    settings.googleEmail = '${j['email'] ?? settings.googleEmail}';
    settings.memberStatus = '${j['status'] ?? settings.memberStatus}';
    if ('${j['groupId'] ?? ''}'.isNotEmpty) settings.groupId = '${j['groupId']}';
    if (j['groupGate'] is bool) settings.groupGateEnabled = j['groupGate'] as bool;
    updateReady = j['updateReady'] == true;
    if (j['maxDevices'] is num) pcLimitMax = (j['maxDevices'] as num).toInt();
    final up = j['updatePolicy'];
    if (up is Map && (up['sourceMode'] == 'public' || up['sourceMode'] == 'private')) settings.setString('sourceMode', '${up['sourceMode']}');
    // 회사 저장소(회사 그룹이면 이름·종류만 온다). 바뀌면 동의를 다시 받는다.
    if (j.containsKey('company')) {
      final c = j['company'];
      final key = c is Map ? '${c['name']}|${c['storage']}' : '';
      if (key != (settings.getString('company.key') ?? '')) {
        settings.setString('company.key', key);
        settings.setString('company.consent', '');
      }
    }
    final rules = j['rules'];
    if (rules is Map) settings.setRules('${rules['version'] ?? ''}', [for (final r in (rules['upper'] as List? ?? const [])) '$r'], [for (final r in (rules['lower'] as List? ?? const [])) '$r']);
    if ('${j['memberKey'] ?? ''}'.isNotEmpty) settings.memberKey = '${j['memberKey']}';
    final sess = j['session'];
    if (sess is Map && settings.memberStatus == 'allowed') {
      final root = '${sess['rootKey'] ?? ''}';
      if (root.isNotEmpty) {
        if (settings.adminRootKey.isEmpty) {
          settings.adminRootKey = root;
        } else if (settings.adminRootKey != root) {
          throw T.s('이 관리 서버의 신원 키가 기존에 신뢰한 키와 다릅니다. 가짜 서버일 수 있어 연결을 멈췄습니다.');
        }
      }
      settings.account = settings.googleEmail;
      settings.accountToken = '${sess['token']}';
      settings.adminServerId = '${sess['serverId'] ?? settings.adminServerId}';
      settings.adminKey = '${sess['serverKey'] ?? settings.adminKey}';
      settings.authVia = 'google';
    } else if (settings.authVia == 'google') {
      settings.accountToken = '';
    }
  }

  /// 내 그룹이 업데이트 배포 대상인가(마지막 상태 확인 기준).
  bool updateReady = false;

  /// 계정의 설치 PC 대수(대수 초과 안내용).
  int pcLimitMax = 1;

  /// 이 PC를 가리키는 고정 ID(구글 로그인 때도 PC 대수를 세는 데 쓴다). 없으면 한 번 만든다.
  Future<String> _ensureDeviceId() async {
    if (settings.deviceId.isEmpty) {
      final r = Random.secure();
      settings.deviceId = List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join();
      await settings.save();
    }
    return settings.deviceId;
  }

  /// 이 서버가 그룹 인증을 요구하는지 확인(로그인 전에도 잠글 수 있게). 실패하면 기존 값 유지.
  Future<bool> refreshGate() async {
    if (settings.adminUrl.isEmpty) return settings.groupGateEnabled;
    try {
      final r = await _c.get(_u('/healthz')).timeout(const Duration(seconds: 8));
      if (r.statusCode == 200) {
        final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
        final tag = '${j['qwenLatestTag'] ?? ''}';
        final gate = j['groupGate'] is bool ? j['groupGate'] as bool : settings.groupGateEnabled;
        final greq = j['googleRequired'] is bool ? j['googleRequired'] as bool : settings.googleRequired;
        if (gate != settings.groupGateEnabled || greq != settings.googleRequired || (tag.isNotEmpty && tag != settings.qwenLatestTag)) {
          settings.groupGateEnabled = gate;
          settings.googleRequired = greq;
          if (tag.isNotEmpty) settings.qwenLatestTag = tag;
          await settings.save();
        }
      }
    } catch (_) {}
    return settings.groupGateEnabled;
  }

  Uri _u(String p) => Uri.parse('${settings.adminUrl.replaceAll(RegExp(r'/$'), '')}$p');

  /// 구글 로그인 → 그룹 이름으로 이용 신청. 반환: 현재 상태 문자열.
  Future<String> signInAndEnroll(String groupName, {String device = '', String hw = '', bool moveHere = false}) async {
    // 구글 확인을 요구하는 서버는 그룹 이름 없이도 받는다(기본 그룹에 넣는다).
    if (groupName.trim().isEmpty && !(settings.adminUrl.isNotEmpty && settings.googleRequired)) throw T.s('그룹 이름을 입력해 주세요');
    if (settings.adminUrl.isEmpty && !await locateServer(groupName)) {
      throw T.s('"{0}" 그룹이 있는 서버를 같은 네트워크에서 찾지 못했습니다. 그룹 이름을 확인하거나 설정에 서버 주소를 넣어 주세요', [groupName.trim()]);
    }
    await refreshGate(); // 서버가 구글 로그인을 요구하는지 확인
    String? token;
    if (settings.googleRequired) {
      token = await google.signIn();
      if (token == null) throw google.lastError.isNotEmpty ? google.lastError : T.s('구글 로그인이 취소되었거나 실패했습니다');
      _lastIdToken = token;
    }
    // 이 기기를 가리키는 고정 ID(구글 없이 신청할 때는 신청자 ID, 구글일 때는 설치 PC 대수 세기용).
    final devId = await _ensureDeviceId();
    final r = await _c
        .post(_u('/api/enroll'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({if (token != null) 'idToken': token, 'deviceId': devId, 'groupName': groupName, 'device': device,
              if (hw.isNotEmpty) 'hw': hw, if (moveHere) 'moveHere': true}))
        .timeout(const Duration(seconds: 15));
    final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
    if (r.statusCode != 200) throw '${j['error'] ?? '가입 신청 실패'}';
    settings.groupNameWanted = groupName.trim();
    settings.groupGateEnabled = true;
    _applyStatus(j);
    await settings.save();
    return settings.memberStatus;
  }

  /// 서버에 현재 허용 상태를 다시 묻는다(승인됐는지 폴링). idToken이 없으면 다시 로그인.
  Future<String> refreshStatus({int build = 0, String device = '', String hw = ''}) async {
    if (settings.adminUrl.isEmpty) return settings.memberStatus;
    // 가입 때 받은 memberKey로 묻는다(구글 재로그인 없음). 키가 없을 때만 구글 토큰으로.
    final Map<String, dynamic> body = {'build': build, if (device.isNotEmpty) 'device': device, if (hw.isNotEmpty) 'hw': hw,
      'rulesVersion': settings.rulesVersion,
      if (settings.deviceId.isNotEmpty) 'deviceId': settings.deviceId};
    if (settings.memberKey.isNotEmpty) {
      body['memberKey'] = settings.memberKey;
    } else {
      var token = _lastIdToken;
      if (token.isEmpty) {
        final t = await google.signIn();
        if (t == null) return settings.memberStatus;
        token = _lastIdToken = t;
      }
      body['idToken'] = token;
    }
    final r = await _c
        .post(_u('/api/member_status'), headers: {'content-type': 'application/json'}, body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) return settings.memberStatus;
    _applyStatus(jsonDecode(utf8.decode(r.bodyBytes)) as Map);
    await settings.save();
    return settings.memberStatus;
  }

  Future<void> signOutGoogle() async {
    await google.signOut();
    _lastIdToken = '';
    settings.googleEmail = '';
    settings.memberStatus = '';
    settings.memberKey = '';
    if (settings.authVia == 'google') {
      settings.accountToken = '';
      settings.authVia = '';
    }
    await settings.save();
  }
}
