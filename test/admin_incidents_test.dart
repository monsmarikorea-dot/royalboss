import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/admin/client_logs_page.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:royalboss/core/totp.dart';

/// 관리자 쪽: 클라이언트 문제 수집 → 패치 대기열 → 패치 후 자동 판정(재발 없음/재발), Ollama 공유.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = null);

  late Directory tmp;
  late AdminServer s;
  late String base;
  late String ut;

  Future<http.Response> post(String p, Map<String, dynamic> body, {String? token}) => http.post(Uri.parse('$base$p'),
      headers: {'content-type': 'application/json', if (token != null) 'authorization': 'Bearer $token'}, body: jsonEncode(body));
  Future<http.Response> get(String p, {String? token}) =>
      http.get(Uri.parse('$base$p'), headers: token == null ? null : {'authorization': 'Bearer $token'});
  Map<String, dynamic> j(http.Response r) => jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;

  Future<Map<String, dynamic>> beat(String device, int build, [List<Map<String, dynamic>> incidents = const []]) async {
    final r = await post('/api/heartbeat', {'device': device, 'platform': 'windows', 'version': '1.4.0', 'build': build, 'incidents': incidents},
        token: ut);
    expect(r.statusCode, 200);
    return j(r);
  }

  Map<String, dynamic> inc(String sig, {String kind = 'error', int count = 1, int? build}) =>
      {'sig': sig, 'kind': kind, 'message': '문제 $sig', 'version': '1.4.0', 'count': count, if (build != null) 'build': build};

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_incidents');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    // 이 PC에 Ollama가 없다고 가정(테스트마다 필요하면 바꿔 끼운다).
    s.ollamaClient = MockClient((_) async => throw const SocketException('refused'));
    await s.start(port: 0);
    base = 'http://127.0.0.1:${s.port}';
    await s.createAccount('dana', 'dpw');
    ut = j(await post('/api/login', {'account': 'dana', 'password': 'dpw'}))['token'] as String;
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  test('보고된 문제가 같은 것끼리 묶여 쌓이고 패치 대기열 파일로도 나온다', () async {
    await beat('PC-A', 19, [inc('error-aaaa0001', count: 3), inc('crash-bbbb0002', kind: 'crash')]);
    await beat('PC-B', 19, [inc('error-aaaa0001', count: 2)]);
    expect(s.incidents.length, 2);
    final a = s.incidents.cast<Map>().firstWhere((i) => i['sig'] == 'error-aaaa0001');
    expect(a['count'], 5);
    expect((a['devices'] as List).toSet(), {'PC-A', 'PC-B'});
    expect(s.openIncidents, 2);
    final q = s.patchQueue();
    expect(q.first['sig'], 'error-aaaa0001', reason: '많이 난 것부터');
    final f = File('${tmp.path}/patch_queue.json');
    expect(f.existsSync(), true);
    final file = jsonDecode(f.readAsStringSync()) as Map;
    expect((file['items'] as List).length, 2);
    expect(file['maxClientBuild'], 19);
  });

  test('로그인 없이는 보고할 수 없고, 이상한 기록은 버린다', () async {
    final r = await post('/api/heartbeat', {'device': 'x', 'build': 19, 'incidents': [inc('error-cccc0003')]});
    expect(r.statusCode, 401);
    await beat('PC-A', 19, [
      {'sig': '', 'message': '서명 없음'},
      {'sig': 'x' * 80, 'message': '너무 긴 서명'},
      inc('error-ok000001', count: 999999999),
    ]);
    expect(s.incidents.length, 1);
    expect(s.incidents.first['count'], 100000, reason: '횟수는 상한으로 자른다');
  });

  test('패치 후 자동 판정: 새 빌드가 접속했는데 재발이 없으면 "패치 후 재발 없음"', () async {
    await beat('PC-A', 19, [inc('hang-dddd0004', kind: 'hang')]);
    final i = s.incidents.first as Map;
    expect(s.incidentState(i), 'open');
    await s.setIncident('hang-dddd0004', status: 'queued');
    expect(s.incidentState(i), 'queued');
    expect(s.patchQueue().single['state'], 'queued');

    await beat('PC-A', 20); // 새 빌드로 올라옴, 재발 보고 없음
    expect(s.maxClientBuild, 20);
    expect(s.incidentState(i), 'verified');
    expect(s.patchQueue(), isEmpty, reason: '고쳐진 것은 대기열에서 빠진다');
    expect(s.openIncidents, 0);
  });

  test('패치 완료로 표시한 뒤 더 새 빌드에서 또 나오면 "재발"로 대기열에 돌아온다', () async {
    await beat('PC-A', 19, [inc('error-eeee0005')]);
    await s.setIncident('error-eeee0005', status: 'done');
    final i = s.incidents.first as Map;
    expect(s.incidentState(i), 'done');
    expect(s.patchQueue(), isEmpty);

    await beat('PC-A', 20, [inc('error-eeee0005')]);
    expect(s.incidentState(i), 'recurred');
    expect(s.patchQueue().single['state'], 'recurred');
    expect(s.openIncidents, 1);
  });

  test('무시한 문제는 대기열에 들어가지 않고, 모르는 상태·없는 기록은 거절', () async {
    await beat('PC-A', 19, [inc('error-ffff0006')]);
    await s.setIncident('error-ffff0006', status: 'ignored');
    expect(s.patchQueue(), isEmpty);
    expect(() => s.setIncident('error-ffff0006', status: '엉뚱'), throwsStateError);
    expect(() => s.setIncident('none', status: 'done'), throwsStateError);
  });

  test('문제 기록은 서버를 다시 켜도 남는다', () async {
    await beat('PC-A', 19, [inc('error-gggg0007', count: 4)]);
    await s.stop();
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    await s.start(port: 0);
    expect(s.incidents.single['count'], 4);
    expect(s.maxClientBuild, 19);
  });

  test('관리자 API: 상태에 클라이언트 로그가 실리고, 상태 변경·대기열 조회가 된다', () async {
    final secret = await s.setupAdmin('pw1234', secret: Totp.newSecret());
    final at = j(await post('/admin/api/login', {'password': 'pw1234', 'code': Totp.code(secret)}))['token'] as String;
    await beat('PC-A', 19, [inc('stall-hhhh0008', kind: 'stall')]);
    final st = j(await get('/admin/api/state', token: at));
    expect((st['incidents'] as List).single['state'], 'open');
    expect(st['openIncidents'], 1);
    expect((await post('/admin/api/incident', {'sig': 'stall-hhhh0008', 'status': 'queued'}, token: at)).statusCode, 200);
    final q = j(await get('/admin/api/patch_queue', token: at));
    expect((q['items'] as List).single['state'], 'queued');
    expect((await get('/admin/api/patch_queue')).statusCode, isNot(200), reason: '관리자만');
  });

  group('Ollama 공유', () {
    MockClient ollama(List<String> seen) => MockClient((req) async {
          seen.add('${req.method} ${req.url.path}');
          if (req.url.path == '/api/tags') return http.Response('{"models":[{"name":"qwen3:4b"}]}', 200);
          if (req.url.path == '/v1/chat/completions') {
            final body = jsonDecode(req.body) as Map;
            expect(body['stream'], false);
            return http.Response.bytes(
                utf8.encode(jsonEncode({
                  'choices': [
                    {'message': {'role': 'assistant', 'content': '서버 Ollama 답'}}
                  ]
                })),
                200);
          }
          return http.Response('{}', 404);
        });

    test('서버 PC에 Ollama가 있으면 하트비트로 모델을 알리고, 멤버 요청을 넘겨준다', () async {
      final seen = <String>[];
      s.ollamaClient = ollama(seen);
      await s.setOllamaShare(true);
      expect((await beat('PC-A', 19))['adminOllama'], ['qwen3:4b']);
      final r = await post('/api/ollama/v1/chat/completions', {
        'model': 'qwen3:4b',
        'messages': [{'role': 'user', 'content': '안녕'}],
        'stream': true,
      }, token: ut);
      expect(r.statusCode, 200);
      expect((j(r)['choices'] as List).first['message']['content'], '서버 Ollama 답');
      expect(seen, contains('POST /v1/chat/completions'));
    });

    test('로그인하지 않은 요청은 넘겨주지 않는다', () async {
      final seen = <String>[];
      s.ollamaClient = ollama(seen);
      await s.setOllamaShare(true);
      final r = await post('/api/ollama/v1/chat/completions', {'model': 'qwen3:4b', 'messages': []});
      expect(r.statusCode, 401);
      expect(seen.where((x) => x.startsWith('POST')), isEmpty);
    });

    test('공유를 끄면 모델을 알리지 않고 요청도 거절한다', () async {
      final seen = <String>[];
      s.ollamaClient = ollama(seen);
      await s.setOllamaShare(false);
      expect((await beat('PC-A', 19))['adminOllama'], isEmpty);
      final r = await post('/api/ollama/v1/chat/completions', {'model': 'qwen3:4b', 'messages': []}, token: ut);
      expect(r.statusCode, 503);
      expect(seen, isEmpty, reason: '꺼져 있으면 Ollama에 닿지도 않는다');
    });

    test('서버 PC에 Ollama가 없으면 빈 목록, 요청은 503', () async {
      await s.setOllamaShare(true);
      expect((await beat('PC-A', 19))['adminOllama'], isEmpty);
      expect((await post('/api/ollama/v1/chat/completions', {'model': 'x', 'messages': []}, token: ut)).statusCode, 503);
    });
  });

  group('관리자 화면 · 클라이언트 로그', () {
    Future<void> show(WidgetTester t) async {
      t.view.physicalSize = const Size(1400, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(home: Scaffold(body: ClientLogsPage(s))));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }

    for (final lang in ['ko', 'en', 'ja', 'zh', 'de']) {
      testWidgets('$lang: 문제 카드와 상태가 그 언어로 나오고, "패치 대기"를 누르면 대기열에 오른다', (t) async {
        T.lang = lang;
        addTearDown(() => T.lang = 'ko');
        s.recordIncidents('dana', 'PC-A', 19, [inc('crash-iiii0009', kind: 'crash', count: 2)]);
        await show(t);
        expect(find.byKey(const Key('incident.crash-iiii0009')), findsOneWidget);
        expect(find.text(T.s('비정상 종료')), findsOneWidget);
        expect(find.byKey(const Key('ollamaShare')), findsOneWidget);
        if (lang != 'ko') {
          final hangul = RegExp('[가-힣]');
          final left = t.widgetList<Text>(find.byType(Text)).map((w) => w.data ?? '').where(hangul.hasMatch).toList();
          expect(left, isEmpty, reason: '$lang 화면에 한국어가 남음');
        }
        await t.runAsync(() async {
          await t.tap(find.widgetWithText(ChoiceChip, T.s('패치 대기')));
          await Future<void>.delayed(const Duration(milliseconds: 150));
        });
        await t.pump();
        expect(s.incidents.first['status'], 'queued');
        expect(s.patchQueue().single['state'], 'queued');
        expect(t.takeException(), isNull);
      });
    }
  });
}
