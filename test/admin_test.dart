import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/totp.dart';
import 'package:royalboss/core/trust.dart';

/// 관리(Admin) 서버 '동작' 기능성 테스트 — 실제 HTTP 서버를 띄워 흐름을 검증한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Directory tmp;
  late AdminServer s;
  late String base;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_admin');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    await s.start(port: 0);
    base = 'http://127.0.0.1:${s.port}';
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  Future<http.Response> get(String p, {String? token}) =>
      http.get(Uri.parse('$base$p'), headers: token == null ? null : {'authorization': 'Bearer $token'});
  Future<http.Response> post(String p, Map<String, dynamic> body, {String? token}) => http.post(Uri.parse('$base$p'),
      headers: {'content-type': 'application/json', if (token != null) 'authorization': 'Bearer $token'}, body: jsonEncode(body));
  Map<String, dynamic> j(http.Response r) => jsonDecode(r.body) as Map<String, dynamic>;

  test('healthz: 설정 전/후 상태를 알려준다', () async {
    final r = await get('/healthz');
    expect(r.statusCode, 200);
    final h = j(r);
    expect(h['ok'], true);
    expect(h['service'], 'admin');
    expect(h['setUp'], false);
    expect(h['serverId'], s.serverId);
  });

  test('관리자 인증: 틀린 코드 거부, 맞으면 토큰 발급', () async {
    final secret = await s.setupAdmin('pw1234', secret: Totp.newSecret());
    expect(s.isSetUp, true);
    final bad = await post('/admin/api/login', {'password': 'pw1234', 'code': '000000'});
    expect(bad.statusCode, 401);
    final ok = await post('/admin/api/login', {'password': 'pw1234', 'code': Totp.code(secret)});
    expect(ok.statusCode, 200);
    expect(j(ok)['token'], isNotEmpty);
    // 토큰 없이는 관리자 API 거부
    expect((await get('/admin/api/state')).statusCode, 401);
  });

  test('계정 생성 → 앱 로그인 → 하트비트로 원격 명령 수신·완료', () async {
    final secret = await s.setupAdmin('pw1234');
    final at = j(await post('/admin/api/login', {'password': 'pw1234', 'code': Totp.code(secret)}))['token'] as String;
    expect((await post('/admin/api/accounts', {'name': 'Dana', 'password': 'dpw'}, token: at)).statusCode, 200);

    final login = await post('/api/login', {'account': 'dana', 'password': 'dpw'});
    expect(login.statusCode, 200);
    final ut = j(login)['token'] as String;
    expect((await post('/api/login', {'account': 'dana', 'password': 'wrong'})).statusCode, 401);

    // 관리자가 명령 큐에 넣고, 앱 하트비트가 가져간다
    await post('/admin/api/command', {'device': 'dev1', 'cmd': 'lock', 'args': {}}, token: at);
    final hb = await post('/api/heartbeat', {'device': 'dev1', 'platform': 'windows', 'version': '1'}, token: ut);
    expect(hb.statusCode, 200);
    final cmds = (j(hb)['commands'] as List);
    expect(cmds.length, 1);
    expect(cmds.first['cmd'], 'lock');
    // 완료 보고
    await post('/api/ack', {'id': cmds.first['id'], 'ok': true}, token: ut);
    expect(s.commands.cast<Map>().firstWhere((c) => c['id'] == cmds.first['id'])['status'], 'done');
  });

  test('승인 흐름: 앱이 개인정보 허용 요청 → 관리자 승인 → 권한 반영', () async {
    final secret = await s.setupAdmin('pw1234');
    final at = j(await post('/admin/api/login', {'password': 'pw1234', 'code': Totp.code(secret)}))['token'] as String;
    await post('/admin/api/accounts', {'name': 'Dana', 'password': 'dpw'}, token: at);
    final ut = j(await post('/api/login', {'account': 'dana', 'password': 'dpw'}))['token'] as String;

    final req = j(await post('/api/requests', {'type': 'pii', 'detail': 'claude'}, token: ut));
    expect(s.pending.length, 1);
    await post('/admin/api/decide', {'id': req['id'], 'approve': true}, token: at);
    final perms = (s.accounts['dana'] as Map)['perms'] as Map;
    expect((perms['piiProviders'] as List), contains('claude'));
    // 모든 변경은 감사 로그에 남는다
    expect(s.audit, isNotEmpty);
    expect(s.audit.cast<Map>().any((e) => '${e['what']}'.contains('개인정보 허용')), true);
  });

  test('개선 요청 접수 + 관리자 상태 조회', () async {
    final secret = await s.setupAdmin('pw1234');
    final at = j(await post('/admin/api/login', {'password': 'pw1234', 'code': Totp.code(secret)}))['token'] as String;
    await post('/admin/api/accounts', {'name': 'Dana', 'password': 'dpw'}, token: at);
    final ut = j(await post('/api/login', {'account': 'dana', 'password': 'dpw'}))['token'] as String;

    expect((await post('/api/feedback', {'text': '글자 더 크게 해주세요', 'device': 'dev1'}, token: ut)).statusCode, 200);
    expect(s.newFeedback, 1);
    final state = j(await get('/admin/api/state', token: at));
    expect((state['feedback'] as List), isNotEmpty);
    expect(state['newFeedback'], 1);
  });

  test('관리자 PC 신원: 루트 생성 + 폐기/복구 + 업데이트 서명', () async {
    expect(s.rootPub, isNotEmpty); // load()에서 루트 CA 자동 생성
    await s.setRevoked('bad-admin', true);
    expect(s.revoked, contains('bad-admin'));
    await s.setRevoked('bad-admin', false);
    expect(s.revoked, isNot(contains('bad-admin')));
    final signed = await s.signManifest({'version': '1.0.9', 'url': 'x'});
    expect(signed['sig'], isNotEmpty);
    expect(signed['cert'], isNotNull);
  });

  test('업데이트 거버넌스: 기본은 수동(차단), 정책 켜고 조건 맞으면 승인 후 허용', () async {
    // 기본값: 꺼짐 → 자동 적용 안 됨(수동)
    expect(s.updateAllowed(target: 'client', build: 10).allowed, isFalse);
    // 관리자가 정책 설정: client 대상, 최소빌드 5, 0~24시, 승인 필요
    await s.setUpdatePolicy({'enabled': true, 'target': 'client', 'minBuild': 5, 'requireApproval': true});
    // 최소빌드 미만 → 거부
    expect(s.updateAllowed(target: 'client', build: 3).allowed, isFalse);
    // 대상 아님(admin) → 거부
    expect(s.updateAllowed(target: 'admin', build: 10).allowed, isFalse);
    // 조건 충족하지만 승인 전 → needsApproval
    final pending = s.updateAllowed(target: 'client', build: 10);
    expect(pending.allowed, isFalse);
    expect(pending.needsApproval, isTrue);
    // 승인 시작 후 → 허용
    expect(s.updateAllowed(target: 'client', build: 10, approved: true).allowed, isTrue);
  });

  test('업데이트 정책: 허용 시간대 밖이면 막고(자정 넘김 구간 지원), 관리자 API로 설정된다', () async {
    final secret = await s.setupAdmin('pw1234');
    final at = j(await post('/admin/api/login', {'password': 'pw1234', 'code': Totp.code(secret)}))['token'] as String;
    // 22시~6시(자정 넘김)만 허용, 승인 불요, 자동적용
    final r = await post('/admin/api/update_policy',
        {'enabled': true, 'target': 'both', 'windowStartHour': 22, 'windowEndHour': 6, 'requireApproval': false, 'autoApply': true}, token: at);
    expect(r.statusCode, 200);
    // 23시=허용, 12시=차단
    expect(s.updateAllowed(target: 'admin', build: 1, now: DateTime(2026, 1, 1, 23)).allowed, isTrue);
    expect(s.updateAllowed(target: 'admin', build: 1, now: DateTime(2026, 1, 1, 12)).allowed, isFalse);
    // 클라이언트 me/heartbeat 응답에 정책이 실려 내려간다
    final state = j(await get('/admin/api/state', token: at));
    expect(state['updatePolicy'], isNotNull);
    expect((state['updatePolicy'] as Map)['windowStartHour'], 22);
  });

  test('업데이트 성공 자가확인: 기기 보고 버전으로 적용 여부를 대조한다', () async {
    await s.createAccount('u1', 'pw1234');
    final token = j(await post('/api/login', {'account': 'u1', 'password': 'pw1234'}))['token'] as String;
    // 구버전 보고
    await post('/api/heartbeat', {'device': 'pc-1', 'platform': 'windows', 'version': '1.0.8', 'current': true}, token: token);
    expect(s.updateFullyApplied('1.0.9'), isFalse);
    expect(s.updateStatus('1.0.9').first['applied'], isFalse);
    // 업데이트 후 새 버전 보고
    await post('/api/heartbeat', {'device': 'pc-1', 'platform': 'windows', 'version': '1.0.9', 'current': true}, token: token);
    expect(s.updateFullyApplied('1.0.9'), isTrue);
    expect(s.updateStatus('1.0.9').first['applied'], isTrue);
  });

  test('로그인 계정 인증 방식 선택: 비밀번호+2단계(TOTP)', () async {
    await s.setupAdmin('pw1234');
    final a = await s.createAccount('dana', 'dpw', authMethod: 'password_totp');
    final secret = '${a['totp']}';
    expect(secret, isNotEmpty);
    // 비밀번호만 → 코드 필요(401, needCode)
    final noCode = await post('/api/login', {'account': 'dana', 'password': 'dpw'});
    expect(noCode.statusCode, 401);
    expect(j(noCode)['needCode'], true);
    // 틀린 코드 → 401
    expect((await post('/api/login', {'account': 'dana', 'password': 'dpw', 'code': '000000'})).statusCode, 401);
    // 맞는 코드 → 200
    final ok = await post('/api/login', {'account': 'dana', 'password': 'dpw', 'code': Totp.code(secret)});
    expect(ok.statusCode, 200);
    expect(j(ok)['token'], isNotEmpty);
  });

  test('주기적 재인증(매달 등): 기간 지나면 reauthDue', () async {
    await s.setupAdmin('pw1234');
    final a = await s.createAccount('u2', 'pw', reauthDays: 30);
    expect(s.reauthDue(a), isFalse); // 방금 만듦
    a['lastAuthAt'] = DateTime.now().subtract(const Duration(days: 40)).toIso8601String();
    expect(s.reauthDue(a), isTrue, reason: '30일 지남');
    // 재인증 없음(0)이면 항상 false
    final b = await s.createAccount('u3', 'pw');
    b['lastAuthAt'] = DateTime.now().subtract(const Duration(days: 999)).toIso8601String();
    expect(s.reauthDue(b), isFalse);
    // 방식 변경 API
    await s.setAuthMethod('u3', 'password_totp', reauthDays: 7);
    expect(accountsAuth(s, 'u3'), 'password_totp');
  });

  test('업데이트 인증: 서명된 매니페스트는 신뢰된 관리자로 검증되고, 위조는 거부', () async {
    final signed = await s.signManifest({'version': '1.2.0', 'url': 'https://x/app.zip'});
    final cert = AdminCert.fromJson((signed['cert'] as Map));
    final base = {...signed}..remove('sig');
    final payload = utf8.encode(canonicalJson(base));
    // 진짜 서명 → 통과
    expect(await AdminTrust.verifySignedByTrustedAdmin(payload, '${signed['sig']}', cert, s.rootPub), isTrue);
    // 내용 위조(버전 바꿔치기) → 거부
    final tampered = {...base, 'version': '9.9.9'};
    final tpayload = utf8.encode(canonicalJson(tampered));
    expect(await AdminTrust.verifySignedByTrustedAdmin(tpayload, '${signed['sig']}', cert, s.rootPub), isFalse);
  });
  group('그룹 + 구글 로그인 가입/허용 게이트', () {
    // 테스트는 실제 구글 호출 대신 idToken=email 로 검증(주입).
    setUp(() => s.googleVerify = (t) async => t.contains('@') ? t.toLowerCase() : null);

    test('가입 흐름: 신청→pending, 관리자 허용→allowed, 채팅 게이트 열림', () async {
      await s.createGroup('A팀');
      final r = await post('/api/enroll', {'idToken': 'user@gmail.com', 'groupName': 'A팀', 'device': 'pc1'});
      expect(r.statusCode, 200);
      expect(j(r)['status'], 'pending');
      expect(j(r)['allowed'], isFalse);
      // 관리자가 허용하기 전에는 미허용
      expect(s.isMemberAllowed('user@gmail.com'), isFalse);
      await s.setMemberAllowed('user@gmail.com', true);
      expect(s.isMemberAllowed('user@gmail.com'), isTrue);
      final st = await post('/api/member_status', {'idToken': 'USER@gmail.com'});
      expect(j(st)['allowed'], isTrue, reason: '이메일 대소문자 무시');
      expect(j(st)['groupId'], isNotEmpty, reason: '허용 시 그룹에 묶임');
    });

    test('허용 취소하면 다시 막힘', () async {
      await s.createGroup('A');
      await s.enroll('u@x.com', 'A');
      await s.setMemberAllowed('u@x.com', true);
      await s.setMemberAllowed('u@x.com', false);
      expect(s.isMemberAllowed('u@x.com'), isFalse);
      expect(s.memberStatus('u@x.com'), 'pending');
    });

    test('차단은 허용보다 우선 — 차단되면 가입/허용으로 못 뚫음', () async {
      await s.createGroup('A');
      await s.enroll('bad@x.com', 'A');
      await s.setMemberAllowed('bad@x.com', true);
      await s.blockAccount('bad@x.com', true);
      expect(s.memberStatus('bad@x.com'), 'blocked');
      // 다시 가입 신청해도 차단 유지
      final r = await post('/api/enroll', {'idToken': 'bad@x.com', 'groupName': 'A'});
      expect(j(r)['status'], 'blocked');
      // 허용 토글도 차단 중엔 무효
      await s.setMemberAllowed('bad@x.com', true);
      expect(s.isMemberAllowed('bad@x.com'), isFalse);
    });

    test('계정 삭제하면 목록에서 사라짐', () async {
      await s.enroll('del@x.com', 'A');
      expect(s.memberByEmail('del@x.com'), isNotNull);
      await s.deleteMember('del@x.com');
      expect(s.memberByEmail('del@x.com'), isNull);
      expect(s.memberStatus('del@x.com'), 'none');
    });

    test('구글 검증 실패하면 가입 거부(401)', () async {
      final r = await post('/api/enroll', {'idToken': 'not-a-token', 'groupName': 'A'});
      expect(r.statusCode, 401);
    });

    test('그룹 삭제하면 소속 멤버는 대기로 되돌아감', () async {
      final g = await s.createGroup('팀Z');
      await s.enroll('z@x.com', '팀Z');
      await s.setMemberAllowed('z@x.com', true);
      expect(s.isMemberAllowed('z@x.com'), isTrue);
      await s.deleteGroup('${g['id']}');
      expect(s.memberStatus('z@x.com'), 'pending');
    });

    test('관리자 state에 groups·members(ip 포함)가 노출된다', () async {
      final secret = await s.setupAdmin('pw1234');
      final login = await post('/admin/api/login', {'password': 'pw1234', 'code': Totp.code(secret)});
      final tok = j(login)['token'] as String;
      await s.createGroup('A');
      await post('/api/enroll', {'idToken': 'm@x.com', 'groupName': 'A', 'device': 'pc'});
      final st = await get('/admin/api/state', token: tok);
      final state = j(st);
      expect((state['groups'] as List).length, 1);
      expect((state['members'] as List).any((m) => (m as Map)['email'] == 'm@x.com' && m['ip'] != null), isTrue);
    });

    test('그룹 단위 업데이트 롤아웃: 해당 그룹만 updateReady', () async {
      final a = await s.createGroup('A팀');
      final b = await s.createGroup('B팀');
      await post('/api/enroll', {'idToken': 'a@x.com', 'groupName': 'A팀', 'device': 'pa'});
      await post('/api/enroll', {'idToken': 'b@x.com', 'groupName': 'B팀', 'device': 'pb'});
      await s.setMemberAllowed('a@x.com', true);
      await s.setMemberAllowed('b@x.com', true);
      // A팀만 '업데이트 시작'
      await s.startGroupUpdate('${a['id']}', minBuild: 5);
      final sa = j(await post('/api/member_status', {'idToken': 'a@x.com', 'build': 10}));
      final sb = j(await post('/api/member_status', {'idToken': 'b@x.com', 'build': 10}));
      expect(sa['updateReady'], isTrue, reason: '대상 그룹은 적용 대상');
      expect(sb['updateReady'], isFalse, reason: '다른 그룹은 제외');
      expect(b['id'], isNotEmpty);
      // 최소 빌드 미만이면 대상 그룹이라도 제외
      final low = j(await post('/api/member_status', {'idToken': 'a@x.com', 'build': 1}));
      expect(low['updateReady'], isFalse, reason: 'minBuild 미만');
    });

    test('없는 그룹을 신청한 계정은 허용할 수 없다(그룹 소속 필수)', () async {
      final secret = await s.setupAdmin('pw1234');
      final tok = j(await post('/admin/api/login', {'password': 'pw1234', 'code': Totp.code(secret)}))['token'] as String;
      await post('/api/enroll', {'idToken': 'x@x.com', 'groupName': '없는팀', 'device': 'p'});
      final r = await post('/admin/api/member_allow', {'email': 'x@x.com', 'allow': true}, token: tok);
      expect(r.statusCode, inInclusiveRange(400, 499), reason: '서버 오류(5xx)가 아니라 처리된 거절');
      expect(s.isMemberAllowed('x@x.com'), isFalse);
    });

    test('승인 필요 정책은 member_status로 우회되지 않는다', () async {
      await s.createGroup('A팀');
      await post('/api/enroll', {'idToken': 'a@x.com', 'groupName': 'A팀', 'device': 'pa'});
      await s.setUpdatePolicy({'enabled': true, 'requireApproval': true, 'target': 'client'});
      final st = j(await post('/api/member_status', {'idToken': 'a@x.com', 'build': 9}));
      expect(st['updateReady'], isFalse);
    });

    test('groupId 비우면 전체 그룹 롤아웃', () async {
      await s.createGroup('A팀');
      await post('/api/enroll', {'idToken': 'a@x.com', 'groupName': 'A팀', 'device': 'pa'});
      await s.setMemberAllowed('a@x.com', true);
      await s.startGroupUpdate('', minBuild: 0);
      final sa = j(await post('/api/member_status', {'idToken': 'a@x.com', 'build': 3}));
      expect(sa['updateReady'], isTrue);
    });
  });
}

String accountsAuth(AdminServer s, String id) => '${(s.accounts[id] as Map)['authMethod']}';
