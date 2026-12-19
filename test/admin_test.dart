import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/totp.dart';

/// 관리(Admin) 서버 '동작' 기능성 테스트 — 실제 HTTP 서버를 띄워 흐름을 검증한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = null);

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

    final req = j(await post('/api/requests', {'type': 'pii', 'detail': 'ovh'}, token: ut));
    expect(s.pending.length, 1);
    await post('/admin/api/decide', {'id': req['id'], 'approve': true}, token: at);
    final perms = (s.accounts['dana'] as Map)['perms'] as Map;
    expect((perms['piiProviders'] as List), contains('ovh'));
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
}
