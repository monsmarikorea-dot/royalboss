import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/incidents.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/updates.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 종단 테스트: 실제 관리 서버 + 실제 클라이언트(AppState)를 붙여
///  (1) 클라이언트 문제가 관리자 클라이언트 로그까지 올라가고,
///  (2) Ollama 없는 PC가 Free AI 프레임에서 관리자 서버의 Ollama로 답을 받는 길을 끝까지 확인한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = null);

  late Directory tmp;
  late AdminServer s;
  late String base;
  final ollamaSeen = <String>[];

  setUp(() async {
    ollamaSeen.clear();
    tmp = Directory.systemTemp.createTempSync('rb_frame_e2e');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    s.ollamaClient = MockClient((req) async {
      ollamaSeen.add('${req.method} ${req.url.path}');
      if (req.url.path == '/api/tags') return http.Response('{"models":[{"name":"qwen3:4b"}]}', 200);
      final body = jsonDecode(req.body) as Map;
      return http.Response.bytes(
          utf8.encode(jsonEncode({
            'choices': [
              {'message': {'role': 'assistant', 'content': '관리자 서버 ${body['model']} 답'}}
            ],
            'usage': {'total_tokens': 7}
          })),
          200,
          headers: {'content-type': 'application/json'});
    });
    await s.start(port: 0);
    base = 'http://127.0.0.1:${s.port}';
    await s.createAccount('dana', 'dpw');
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  Future<AppState> client() async {
    SharedPreferences.setMockInitialValues({});
    final a = await AppState.create();
    await a.policy.login(base, 'dana', 'dpw');
    expect(a.policy.connected, true);
    return a;
  }

  test('클라이언트 문제 → 하트비트 → 관리자 클라이언트 로그·패치 대기열, 보낸 뒤 기기에서는 비워진다', () async {
    final a = await client();
    final hb = a.heartbeatForTest();
    IncidentLog.record('hang', '화면이 7초 멈춤');
    IncidentLog.record('hang', '화면이 12초 멈춤');
    IncidentLog.record('error', 'Timeout calling provider');
    expect(IncidentLog.pending.length, 2);

    await hb.beat();
    expect(IncidentLog.pending, isEmpty, reason: '보낸 것은 기기에서 지운다');
    expect(s.incidents.length, 2);
    final hang = s.incidents.cast<Map>().firstWhere((i) => i['kind'] == 'hang');
    expect(hang['count'], 2);
    expect(hang['lastBuild'], appBuild, reason: '어느 빌드에서 났는지 남는다');
    expect((hang['versions'] as List).single, appVersion);
    expect(s.maxClientBuild, appBuild);
    expect(s.patchQueue().length, 2);
    expect(File('${tmp.path}/patch_queue.json').existsSync(), true);

    // 다음 하트비트는 다시 보내지 않는다(중복 집계 없음).
    await hb.beat();
    expect(hang['count'], 2);
  });

  test('서버가 꺼져 있으면 기록은 기기에 남았다가 다음에 보낸다', () async {
    final a = await client();
    final hb = a.heartbeatForTest();
    IncidentLog.record('crash', '시작 직후 종료');
    await s.stop();
    await hb.beat();
    expect(IncidentLog.pending.length, 1, reason: '못 보냈으면 남긴다');
    IncidentLog.sent(IncidentLog.snapshot());
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    await s.start(port: 0);
  });

  test('Free AI 프레임: 이 PC에 Ollama·FreeLLMapi가 없어도 관리자 서버 Ollama로 답을 받는다', () async {
    final a = await client();
    final hb = a.heartbeatForTest();
    expect(a.catalog.byId('admin-ollama'), isNull, reason: '서버가 알려주기 전에는 없다');
    await hb.beat();
    expect(a.settings.adminOllamaModels, ['qwen3:4b']);
    final p = a.catalog.byId('admin-ollama');
    expect(p, isNotNull);
    expect(p!.baseUrl, '$base/api/ollama/v1');

    await a.selectFrameMain('free');
    expect(a.frameConnected('free'), true, reason: '관리자 서버 Ollama만 있어도 Free AI는 연결된 것');
    expect(a.router.ordered('auto').map((x) => x.id), ['admin-ollama']);
    final r = await a.router.chat([ChatMessage('user', '안녕')]);
    expect(r.provider.id, 'admin-ollama');
    expect(r.text, '관리자 서버 qwen3:4b 답');
    expect(ollamaSeen, contains('POST /v1/chat/completions'));
  });

  test('휴대폰 ↔ PC(허브): 휴대폰에서 고른 프레임이 PC에 적용되고, PC의 상태를 휴대폰이 그대로 보여 준다', () async {
    SharedPreferences.setMockInitialValues({});
    final hub = await AppState.create();
    hub.cli.installed['claude'] = true;
    await hub.startGateway();
    addTearDown(() async => hub.gateway?.stop());
    expect(hub.gateway!.running, true);

    final phone = await AppState.create();
    phone.settings
      ..hubUrl = 'http://127.0.0.1:${hub.gateway!.port}'
      ..hubToken = hub.unifiedKey;

    // 휴대폰에서 프레임을 고른다 → PC에 적용.
    phone.frame.selectMain('gemini');
    phone.settings.frameCompanion = 'ollama';
    expect(await phone.syncFrameWithHub(push: true), true);
    expect(hub.frame.label, 'Gemini + Ollama');
    expect(phone.hubFrameConnected['claude'], true, reason: 'PC에 깔린 것은 휴대폰에서도 연결됨으로 보인다');
    expect(phone.hubFrameConnected['gemini'], false);

    // PC에서 바꾼 것을 휴대폰이 가져온다.
    await hub.selectFrameMain('free');
    await hub.setFreeComponent('ollama', false);
    expect(await phone.syncFrameWithHub(), true);
    expect(phone.frame.main, 'free');
    expect(phone.settings.ollamaEnabled, false);
    expect(phone.frame.label, hub.frame.label);

    // 엉뚱한 값은 PC를 망가뜨리지 않는다.
    phone.settings
      ..frameMain = 'hacker'
      ..frameCompanion = '../etc';
    expect(await phone.syncFrameWithHub(push: true), true);
    expect(hub.frame.active, false);
    expect(hub.settings.frameCompanion, '');

    // 통합 키가 틀리면 아무것도 바뀌지 않는다.
    await hub.selectFrameMain('claude');
    phone.settings.hubToken = 'wrong';
    phone.settings.frameMain = 'openai';
    expect(await phone.syncFrameWithHub(push: true), false);
    expect(hub.frame.main, 'claude');
  });

  test('관리자가 공유를 끄면 다음 하트비트에서 그 길이 사라진다', () async {
    final a = await client();
    final hb = a.heartbeatForTest();
    await hb.beat();
    expect(a.catalog.byId('admin-ollama'), isNotNull);
    await s.setOllamaShare(false);
    await hb.beat();
    expect(a.settings.adminOllamaModels, isEmpty);
    expect(a.catalog.byId('admin-ollama'), isNull);
    await a.selectFrameMain('free');
    expect(a.frameConnected('free'), false);
  });
}
