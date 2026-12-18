import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_ai.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/catalog.dart';
import 'package:royalboss/core/policy.dart';
import 'package:royalboss/core/router.dart';
import 'package:royalboss/core/settings.dart';
import 'package:royalboss/core/totp.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = null);

  late AdminServer s;
  late String base;
  late String secret;
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('rbadmin');
    s = AdminServer(File('${tmp.path}/db.json'));
    await s.load();
    await s.start(port: 0);
    base = 'http://127.0.0.1:${s.port}';
    secret = await s.setupAdmin('관리자비밀번호1234');
  });
  tearDown(() async {
    await s.stop();
    await tmp.delete(recursive: true);
  });

  Future<(int, Map)> post(String p, Map body, {String? token}) async {
    final r = await http.post(Uri.parse('$base$p'),
        headers: {'content-type': 'application/json', if (token != null) 'authorization': 'Bearer $token'}, body: jsonEncode(body));
    return (r.statusCode, jsonDecode(utf8.decode(r.bodyBytes)) as Map);
  }

  Future<String> adminLogin() async {
    final (c, j) = await post('/admin/api/login', {'password': '관리자비밀번호1234', 'code': Totp.code(secret)});
    expect(c, 200);
    return j['token'] as String;
  }

  test('관리자 로그인: 비밀번호 + 2단계 코드, 5번 틀리면 잠김', () async {
    expect((await post('/admin/api/login', {'password': '관리자비밀번호1234', 'code': '000000'})).$1, 401);
    for (var i = 0; i < 4; i++) {
      await post('/admin/api/login', {'password': 'x', 'code': '1'});
    }
    expect((await post('/admin/api/login', {'password': '관리자비밀번호1234', 'code': Totp.code(secret)})).$1, 429);
  });

  test('관리 API는 로그인 없이 막힘 + 보안 헤더', () async {
    final r = await http.get(Uri.parse('$base/admin/api/state'));
    expect(r.statusCode, 401);
    expect(r.headers['x-frame-options'], 'DENY');
    final page = await http.get(Uri.parse('$base/admin'));
    expect(page.body, contains('ROYALBOSS 원격 관리'));
  });

  test('계정 생성 → 앱 로그인 → 기본은 개인정보 차단·프로젝트 승인 필요', () async {
    await s.createAccount('홍길동', 'pw1234');
    SharedPreferences.setMockInitialValues({});
    final st = await Settings.load();
    final pol = Policy(st);
    await pol.login(base, '홍길동', 'pw1234');
    expect(pol.connected, isTrue);
    expect(st.piiAllowed, isEmpty);
    expect(pol.canRunProjects, isFalse);
    expect(pol.autoAppUpdate, isFalse);
    expect(st.adminServerId, s.serverId);
    // 관리자가 개인정보 허용 → 동기화하면 반영
    await s.allowPii('홍길동', 'claude', true);
    await pol.sync();
    expect(st.piiAllowed, ['claude']);
    // 정지하면 인증 실패 → 개인정보 허용 즉시 잠김
    await s.setPerm('홍길동', 'disabled', true);
    await pol.sync();
    expect(st.piiAllowed, isEmpty);
  });

  test('승인 요청 → 관리자 "업데이트 시작" → 앱이 승인 확인', () async {
    await s.createAccount('kim', 'pw');
    SharedPreferences.setMockInitialValues({});
    final st = await Settings.load();
    final pol = Policy(st);
    await pol.login(base, 'kim', 'pw');
    final wait = pol.requestAndWait('app_update', 'v1.0.1', wait: const Duration(seconds: 20));
    await Future<void>.delayed(const Duration(seconds: 1));
    expect(s.pending.single['type'], 'app_update');
    await s.decide('${s.pending.single['id']}', true);
    expect(await wait, isTrue);
  });

  test('원격 명령: 대기열 → 하트비트로 전달 → 결과 보고, 중복 방지', () async {
    final a = await s.createAccount('lee', 'pw');
    await s.queueCommand('PC1', 'stop_jobs', {});
    await s.queueCommand('PC1', 'stop_jobs', {});
    expect(s.commands.where((c) => c['status'] == 'queued').length, 1);
    final (c, j) = await post('/api/heartbeat', {'device': 'PC1', 'platform': 'windows', 'version': '1.0.0'}, token: a['token'] as String);
    expect(c, 200);
    expect((j['commands'] as List).single['cmd'], 'stop_jobs');
    await post('/api/ack', {'id': (j['commands'] as List).single['id'], 'ok': true, 'result': '2개 중지'}, token: a['token'] as String);
    expect(s.commands.first['status'], 'done');
    expect(s.devices['PC1']['platform'], 'windows');
    expect(() => s.queueCommand('PC1', 'format_c', {}), throwsStateError);
  });

  test('새 업체: 리서치 결과는 관리자가 승인해야 앱에 전달', () async {
    final a = await s.createAccount('park', 'pw');
    s.db['knownProviders'] = ['groq'];
    s.providerNews.insert(0, {'id': 'newco', 'name': 'NewCo', 'baseUrl': 'https://api.newco.ai/v1', 'found': DateTime.now().toIso8601String(), 'status': 'pending'});
    var (_, j) = await post('/api/heartbeat', {'device': 'P'}, token: a['token'] as String);
    expect(j['providerNews'], isEmpty, reason: '승인 전에는 알림 없음');
    await s.decideProvider('newco', true);
    (_, j) = await post('/api/heartbeat', {'device': 'P'}, token: a['token'] as String);
    expect((j['providerNews'] as List).single['id'], 'newco');
    final since = (j['providerNews'] as List).single['found'];
    (_, j) = await post('/api/heartbeat', {'device': 'P', 'newsSince': since}, token: a['token'] as String);
    expect(j['providerNews'], isEmpty, reason: '한 번 받은 소식은 다시 안 옴');
  });

  test('IP가 바뀐 뒤 /hello로 서버 확인 + 앱 재탐색', () async {
    await s.createAccount('choi', 'pw');
    SharedPreferences.setMockInitialValues({});
    final st = await Settings.load();
    final pol = Policy(st);
    await pol.login(base, 'choi', 'pw');
    st.adminUrl = 'http://127.0.0.1:1'; // 옛 주소 (죽음)
    st.adminKnownUrls = ['http://127.0.0.1:2', base];
    expect(await pol.rediscover(), isTrue);
    expect(st.adminUrl, base);
  });

  test('AI 비서: 말로 계정·권한·승인 (비밀번호는 외부로 안 나감)', () async {
    SharedPreferences.setMockInitialValues({});
    final st = await Settings.load();
    final ai = AdminAssistant(s, LlmRouter(Catalog(st), st));
    expect(await ai.handle('계정 만들어 정우성 비밀번호 abc12345'), contains('만들었습니다'));
    expect(s.accounts.containsKey('정우성'), isTrue);
    expect(await ai.handle('정우성 개인정보 groq 허용'), contains('허용'));
    expect(((s.accounts['정우성'] as Map)['perms'] as Map)['piiProviders'], ['groq']);
    expect(await ai.handle('정우성 프로젝트 실행 자동 허용'), contains('자동'));
    await s.addRequest('정우성', 'project_run', 'shop: fix');
    expect(await ai.handle('승인 대기 보여줘'), contains('프로젝트 실행'));
    expect(await ai.handle('1번 승인'), contains('승인'));
    expect(s.pending, isEmpty);
    expect(await ai.handle('정우성 정지'), contains('정지'));
  });

  test('데이터 파일이 깨지면 백업으로 복구', () async {
    await s.createAccount('backup', 'pw');
    await s.createAccount('backup2', 'pw');
    await s.dataFile.writeAsString('{broken');
    final s2 = AdminServer(s.dataFile);
    await s2.load();
    expect(s2.accounts.containsKey('backup'), isTrue);
  });

  test('개선 요청: 앱에서 보내면 관리자 알림 → 열면 확인함 → 상태·답변이 앱으로', () async {
    final a = await s.createAccount('fb', 'pw');
    final tok = a['token'] as String;
    expect((await post('/api/feedback', {'text': ''}, token: tok)).$1, 400);
    expect((await post('/api/feedback', {'text': '다크모드 글자 더 진하게', 'device': 'PC1'}, token: tok)).$1, 200);
    expect(s.newFeedback, 1);
    final adm = await adminLogin();
    final st = jsonDecode((await http.get(Uri.parse('$base/admin/api/state'), headers: {'authorization': 'Bearer $adm'})).body) as Map;
    expect(st['newFeedback'], 1);
    await s.markFeedbackSeen();
    expect(s.newFeedback, 0);
    await s.setFeedback('${s.feedback.first['id']}', status: 'planned', reply: '다음 버전에 넣겠습니다');
    final (_, j) = await post('/api/heartbeat', {'device': 'PC1'}, token: tok);
    expect((j['feedback'] as List).single['reply'], contains('다음 버전'));
  });
}
