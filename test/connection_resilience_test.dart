import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/totp.dart';

/// 연결 복원력(연결 오류 0) — 실제 HTTP 서버로 여러 패턴을 바꿔가며 반복 검증.
/// 게이트웨이 완료 기준: "단 하나의 연결 오류도 없어야 한다."
/// 모든 경로는 연결 오류(5xx·끊김·예외) 없이 "처리된 응답"으로 끝나야 한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Directory tmp;
  late AdminServer s;
  late String base;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_conn');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    s.googleVerify = (t) async => t.contains('@') ? t.toLowerCase() : null;
    await s.start(port: 0);
    base = 'http://127.0.0.1:${s.port}';
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  Future<http.Response> post(String p, Map<String, dynamic> body, {String? token}) => http.post(Uri.parse('$base$p'),
      headers: {'content-type': 'application/json', if (token != null) 'authorization': 'Bearer $token'}, body: jsonEncode(body));
  Future<http.Response> get(String p, {String? token}) =>
      http.get(Uri.parse('$base$p'), headers: token == null ? null : {'authorization': 'Bearer $token'});
  Map<String, dynamic> j(http.Response r) => jsonDecode(r.body) as Map<String, dynamic>;
  void noConnError(http.Response r) => expect(r.statusCode < 500, isTrue, reason: '연결/서버 오류 없음: ${r.statusCode} ${r.body}');

  Future<String> adminToken() async {
    final secret = await s.setupAdmin('pw1234');
    return j(await post('/admin/api/login', {'password': 'pw1234', 'code': Totp.code(secret)}))['token'] as String;
  }

  group('연결 복원력 — 패턴을 바꿔가며 연결 오류 0', () {
    test('패턴A 정상 흐름: 신청→허용→상태(실 HTTP)', () async {
      final tok = await adminToken();
      await s.createGroup('A팀');
      final e = await post('/api/enroll', {'idToken': 'u@x.com', 'groupName': 'A팀', 'device': 'pc'});
      noConnError(e);
      expect(j(e)['status'], 'pending');
      await post('/admin/api/member_allow', {'email': 'u@x.com', 'allow': true}, token: tok);
      final st = await post('/api/member_status', {'idToken': 'u@x.com'});
      noConnError(st);
      expect(j(st)['allowed'], isTrue);
    });

    test('패턴B 잘못된 토큰·누락 필드 → 처리된 4xx(연결오류 아님)', () async {
      final bad = await post('/api/enroll', {'idToken': '토큰아님', 'groupName': 'A'});
      noConnError(bad);
      expect(bad.statusCode, 401);
      final missing = await post('/api/member_status', {});
      noConnError(missing);
      final nope = await get('/admin/api/state'); // 토큰 없음
      noConnError(nope);
      expect(nope.statusCode, 401);
    });

    test('패턴C 동시성: 10건 동시 신청도 모두 연결 성공', () async {
      await s.createGroup('A팀');
      final rs = await Future.wait([
        for (var i = 0; i < 10; i++) post('/api/enroll', {'idToken': 'u$i@x.com', 'groupName': 'A팀', 'device': 'pc$i'})
      ]);
      for (final r in rs) {
        noConnError(r);
        expect(r.statusCode, 200);
      }
      expect(s.members.length, 10);
    });

    test('패턴D 허용→취소→재접속: 상태가 깨끗하게 전이', () async {
      final tok = await adminToken();
      await s.createGroup('A팀');
      await post('/api/enroll', {'idToken': 'u@x.com', 'groupName': 'A팀'});
      await post('/admin/api/member_allow', {'email': 'u@x.com', 'allow': true}, token: tok);
      expect(j(await post('/api/member_status', {'idToken': 'u@x.com'}))['allowed'], isTrue);
      await post('/admin/api/member_allow', {'email': 'u@x.com', 'allow': false}, token: tok);
      final after = await post('/api/member_status', {'idToken': 'u@x.com'});
      noConnError(after);
      expect(j(after)['allowed'], isFalse, reason: '허용 취소 후 재접속해도 막힘');
    });

    test('패턴E 차단이 허용을 덮어씀', () async {
      final tok = await adminToken();
      await s.createGroup('A팀');
      await post('/api/enroll', {'idToken': 'u@x.com', 'groupName': 'A팀'});
      await post('/admin/api/member_allow', {'email': 'u@x.com', 'allow': true}, token: tok);
      await post('/admin/api/member_block', {'email': 'u@x.com', 'block': true}, token: tok);
      final st = await post('/api/member_status', {'idToken': 'u@x.com'});
      noConnError(st);
      expect(j(st)['allowed'], isFalse);
      expect(j(st)['status'], 'blocked');
    });

    test('패턴F 그룹 업데이트 롤아웃: 대상 그룹만 updateReady', () async {
      final a = await s.createGroup('A팀');
      await s.createGroup('B팀');
      await post('/api/enroll', {'idToken': 'a@x.com', 'groupName': 'A팀'});
      await post('/api/enroll', {'idToken': 'b@x.com', 'groupName': 'B팀'});
      // 업데이트는 허용된 계정만 받는다.
      await s.setMemberAllowed('a@x.com', true);
      await s.setMemberAllowed('b@x.com', true);
      await s.startGroupUpdate('${a['id']}', minBuild: 1);
      final sa = await post('/api/member_status', {'idToken': 'a@x.com', 'build': 5});
      final sb = await post('/api/member_status', {'idToken': 'b@x.com', 'build': 5});
      noConnError(sa);
      noConnError(sb);
      expect(j(sa)['updateReady'], isTrue);
      expect(j(sb)['updateReady'], isFalse);
    });

    test('패턴G 재시작(영속성): 서버 내렸다 올려도 가입 상태 유지', () async {
      await s.createGroup('A팀');
      await post('/api/enroll', {'idToken': 'u@x.com', 'groupName': 'A팀'});
      await s.stop();
      // 같은 파일로 다시 로드·기동
      final s2 = AdminServer(File('${tmp.path}/admin.json'));
      await s2.load();
      s2.googleVerify = (t) async => t.contains('@') ? t.toLowerCase() : null;
      await s2.start(port: 0);
      final base2 = 'http://127.0.0.1:${s2.port}';
      final st = await http.post(Uri.parse('$base2/api/member_status'),
          headers: {'content-type': 'application/json'}, body: jsonEncode({'idToken': 'u@x.com'}));
      noConnError(st);
      expect((jsonDecode(st.body) as Map)['status'], 'pending', reason: '영속 상태 유지');
      await s2.stop();
      // tearDown이 s.stop()을 또 부르지만 이미 멈춰 안전
      s = s2;
    });

    test('패턴H 알 수 없는 경로도 깨끗하게 처리(연결오류 아님)', () async {
      final r = await get('/api/없는경로');
      noConnError(r);
      // 토큰 없는 /api/* 는 401, 토큰 있는 미지원 경로는 404 — 둘 다 처리된 응답(연결오류 아님).
      expect(r.statusCode, anyOf(401, 404));
    });
  });
}
