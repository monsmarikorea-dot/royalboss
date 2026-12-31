import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/app/local_commands.dart';
import 'package:royalboss/core/ai_board.dart';
import 'package:royalboss/core/keys.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/openclaw.dart';
import 'package:royalboss/core/roles.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/net.dart';

/// v1.5.8 OpenClaw = 로컬 모델 고르는 줄 맨 위, 최상위 지휘.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  group('설정 읽기 (JSON5)', () {
    const cfg = '''
// ~/.openclaw/openclaw.json
{
  gateway: {
    port: 18790,
    auth: { mode: "token", token: "gw-secret-123" },
    http: { endpoints: { chatCompletions: { enabled: true } } },
  },
  agents: { defaults: { model: { primary: "ollama/gemma4:12b", fallbacks: ["anthropic/x"] } } },
}
''';
    test('포트·키·창구·두뇌 모델을 읽는다', () {
      final c = OpenClawConfig.parse(cfg);
      expect(c.port, 18790);
      expect(c.token, 'gw-secret-123');
      expect(c.httpEnabled, isTrue);
      expect(c.primary, 'ollama/gemma4:12b');
      expect(c.brainLocal, isTrue);
    });

    test('환경 변수가 설정 파일보다 먼저, 빈 설정은 기본 포트', () {
      final c = OpenClawConfig.parse(cfg, env: {'OPENCLAW_GATEWAY_PORT': '19000', 'OPENCLAW_GATEWAY_TOKEN': 'env-tok'});
      expect(c.port, 19000);
      expect(c.token, 'env-tok');
      final none = OpenClawConfig.parse('{}');
      expect(none.port, OpenClaw.defaultPort);
      expect(none.httpEnabled, isFalse);
    });

    test('두뇌가 클라우드 모델이면 로컬 두뇌가 아니다', () {
      expect(OpenClaw.brainIsLocal('anthropic/claude-opus'), isFalse);
      expect(OpenClaw.brainIsLocal('claude-cli/claude-sonnet-5'), isFalse);
      expect(OpenClaw.brainIsLocal(''), isFalse);
      expect(OpenClaw.brainIsLocal('lmstudio/qwen'), isTrue);
    });
  });

  group('안전 점검', () {
    test('127.0.0.1 밖으로 열렸거나 오래된 버전이면 막는다', () {
      expect(OpenClawSafety.blocking(const OpenClawConfig(), '2026.12.24'), isEmpty);
      expect(OpenClawSafety.blocking(const OpenClawConfig(bind: 'lan'), '2026.12.24'), ['bind']);
      expect(OpenClawSafety.blocking(const OpenClawConfig(), 'openclaw 2026.2.14'), ['version']);
      expect(OpenClawSafety.blocking(const OpenClawConfig(), null), ['version'], reason: '버전을 못 읽으면 막음');
      expect(OpenClawSafety.versionOk('2026.2.15'), isTrue);
      expect(OpenClawSafety.versionOk('2027.1.1'), isTrue);
    });
    test('bind·세션 보기 범위를 설정에서 읽는다', () {
      final c = OpenClawConfig.parse('{ gateway: { bind: "lan" }, tools: { sessions: { visibility: "self" } } }');
      expect(c.bind, 'lan');
      expect(c.sessionsVisibility, 'self');
      expect(OpenClawSafety.wideSessions(c), isFalse);
      expect(OpenClawSafety.wideSessions(OpenClawConfig.parse('{}')), isTrue, reason: '기본값 all');
    });
  });

  group('게이트웨이 찾기', () {
    Future<OpenClawState> probe(int code, [String body = '']) =>
        OpenClawProbe(client: MockClient((_) async => http.Response(body, code))).check(const OpenClawConfig(token: 't'));
    test('상태 구분', () async {
      expect(await probe(200, '{"data":[{"id":"openclaw/default"}]}'), OpenClawState.up);
      expect(await probe(404), OpenClawState.httpOff, reason: 'OpenAI 호환 창구는 기본 꺼짐');
      expect(await probe(401), OpenClawState.needsToken);
      final err = OpenClawProbe(client: MockClient((_) async => throw const SocketException('no')));
      expect(await err.check(null), OpenClawState.missing);
    });
  });

  group('지휘판', () {
    test('OpenClaw가 맨 위. 고르면 최상위 지휘, 로컬 모델은 그 아래', () {
      final off = AiBoard.build(const BoardInput(localMain: 'gemma4:12b', localUp: true));
      expect(off.first.id, 'openclaw');
      expect(off.first.state, NodeState.off, reason: '설치 전');
      expect(AiBoard.commander(off).id, 'local', reason: '고르기 전엔 로컬 AI가 총괄');

      final on = AiBoard.build(const BoardInput(
          localMain: 'gemma4:12b',
          localUp: true,
          openclaw: OpenClawState.up,
          openclawCommands: true,
          openclawBrain: 'ollama/gemma4:12b',
          lastProvider: OpenClaw.id));
      expect(on.first.id, 'openclaw');
      expect(on.first.state, NodeState.on);
      expect(on.first.active, isTrue);
      expect(on.first.role, contains('ollama/gemma4:12b'));
      expect(AiBoard.commander(on).id, 'openclaw');
      expect(on.firstWhere((n) => n.id == 'local').commander, isFalse);
      expect(on.firstWhere((n) => n.id == 'local').active, isFalse);
    });
  });

  test('채팅 명령', () {
    expect(LocalCommands.match('openclaw 지휘'), LocalCmd.openclawOn);
    expect(LocalCommands.match('openclaw를 최상위로 써줘'), LocalCmd.openclawOn);
    expect(LocalCommands.match('openclaw 지휘 끄기'), LocalCmd.openclawOff);
    expect(LocalCommands.match('openclaw 창구 켜줘'), LocalCmd.openclawHttp);
    expect(LocalCommands.match('오픈클로 상태'), LocalCmd.openclawStatus);
    expect(LocalCommands.match('로컬 ai 설치해줘'), LocalCmd.install);
  });

  group('라우터', () {
    tearDown(() async => KeyStore.put(OpenClaw.id, ''));

    http.Response reply(String text) => http.Response.bytes(
        utf8.encode(jsonEncode({
          'choices': [
            {'message': {'role': 'assistant', 'content': text}}
          ],
          'usage': {'total_tokens': 10}
        })),
        200,
        headers: {'content-type': 'application/json'});

    Future<(AppState, List<http.Request>)> setup({required bool commander, bool brainLocal = true}) async {
      SharedPreferences.setMockInitialValues({});
      final a = await AppState.create();
      await a.catalog.addProviders([
        OpenClaw.provider(18789),
        Provider(id: 'local-ollama', name: 'Ollama', baseUrl: 'http://127.0.0.1:11434/v1', tier: Tier.keyless, models: ['gemma4:12b']),
      ]);
      await KeyStore.put(OpenClaw.id, 'gw-secret-123');
      a.settings
        ..commander = commander ? 'openclaw' : ''
        ..openclawBrainLocal = brainLocal;
      final reqs = <http.Request>[];
      a.router
        ..cliReady = ((id) => id == 'claude')
        ..onCliChat = ((id, prompt) async => 'major')
        ..client = MockClient((req) async {
          reqs.add(req);
          return reply(req.url.port == 18789 ? 'openclaw' : 'ollama');
        });
      a.frame.selectMain('claude');
      return (a, reqs);
    }

    test('OpenClaw가 지휘면 로컬 칸 일을 OpenClaw가 먼저 맡는다(게이트웨이 키·에이전트 모델로)', () async {
      final (a, reqs) = await setup(commander: true);
      expect(a.router.localTextProvider()!.id, OpenClaw.id);
      final r = await a.router.chat([ChatMessage('user', '이 로그 요약해줘')]);
      expect(a.router.lastPlan!.role, TaskRole.local);
      expect(r.provider.id, OpenClaw.id);
      final hit = reqs.firstWhere((q) => q.url.port == 18789);
      expect(hit.headers['authorization'], 'Bearer gw-secret-123');
      expect(jsonDecode(hit.body)['model'], OpenClaw.agentModel);
    });

    test('지휘가 아니면 OpenClaw를 쓰지 않는다', () async {
      final (a, reqs) = await setup(commander: false);
      expect(a.router.localTextProvider()!.id, 'local-ollama');
      final r = await a.router.chat([ChatMessage('user', '이 로그 요약해줘')]);
      expect(r.provider.id, 'local-ollama');
      expect(reqs.any((q) => q.url.port == 18789), isFalse);
    });

    test('위험한 일은 OpenClaw가 지휘여도 유료 코딩 AI로', () async {
      final (a, reqs) = await setup(commander: true);
      final r = await a.router.chat([ChatMessage('user', '운영 서버에 배포해줘')]);
      expect(r.provider.id, 'cli-claude');
      expect(reqs.any((q) => q.url.port == 18789), isFalse);
    });

    test('두뇌가 클라우드면 개인정보가 든 대화는 OpenClaw에 아예 보내지 않는다(가리지도 않고 건너뜀)', () async {
      final (a, reqs) = await setup(commander: true, brainLocal: false);
      final r = await a.router.chat([ChatMessage('user', '이 로그 요약해줘 고객 010-1234-5678')]);
      expect(reqs.any((q) => q.url.port == 18789), isFalse);
      expect(r.provider.id, 'local-ollama');
      expect(a.router.auditLog.any((e) => e['action'] == 'pii_skipped'), isTrue);
    });

    test('OpenClaw가 멈추면 로컬 AI 총괄이 이어받는다', () async {
      final (a, reqs) = await setup(commander: true);
      a.router.openclawUp = false;
      expect(a.router.localTextProvider()!.id, 'local-ollama');
      final r = await a.router.chat([ChatMessage('user', '이 로그 요약해줘')]);
      expect(r.provider.id, 'local-ollama');
      expect(reqs.any((q) => q.url.port == 18789), isFalse);
    });

    test('OpenClaw 호출이 실패하면 같은 요청을 다음 로컬 AI가 받고, 감사 기록이 남는다', () async {
      final (a, reqs) = await setup(commander: true);
      a.router.client = MockClient((req) async {
        reqs.add(req);
        return req.url.port == 18789 ? http.Response('down', 500) : reply('ollama');
      });
      final r = await a.router.chat([ChatMessage('user', '이 로그 요약해줘')]);
      expect(r.provider.id, 'local-ollama');
      expect(reqs.any((q) => q.url.port == 18789), isTrue);

      final (b, _) = await setup(commander: true);
      await b.router.chat([ChatMessage('user', '이 로그 요약해줘')]);
      expect(b.router.auditLog.where((e) => e['action'] == 'openclaw_task'), isNotEmpty);
    });

    test('두뇌가 로컬이면 원문 그대로(PC 밖으로 안 나감)', () async {
      final (a, reqs) = await setup(commander: true, brainLocal: true);
      await a.router.chat([ChatMessage('user', '이 로그 요약해줘 고객 010-1234-5678')]);
      final hit = reqs.firstWhere((q) => q.url.port == 18789);
      expect(hit.body, contains('1234-5678'));
    });
  });

  test('채팅에서 "OpenClaw 지휘" → 게이트웨이가 있으면 지휘로, 없으면 설치 안내만', () async {
    SharedPreferences.setMockInitialValues({});
    final a = await AppState.create();
    var up = false;
    var ver = '2026.1.9';
    a.openclawVersion = () async => ver;
    a.openclawReader = () async => const OpenClawConfig(token: 'gw', primary: 'ollama/gemma4:12b');
    a.openclawProbe = () => OpenClawProbe(client: MockClient((_) async => up ? http.Response('{"data":[{"id":"openclaw/default"}]}', 200) : throw const SocketException('x')));
    await a.send('OpenClaw 지휘');
    expect(a.settings.commander, '', reason: '실행 전이면 바꾸지 않음');
    expect(a.chat.last.content, contains('install.ps1'));
    up = true;
    await a.send('OpenClaw 지휘');
    expect(a.settings.commander, '', reason: '오래된 버전은 막음');
    expect(a.chat.last.content, contains('CVE-2026-27004'));
    ver = '2026.12.24';
    await a.send('OpenClaw 지휘');
    expect(a.settings.commander, 'openclaw');
    expect(a.chat.last.content, contains('visibility self'), reason: '세션 범위 기본값 all → 좁히기 권장');
    expect(a.settings.openclawBrainLocal, isTrue);
    expect(a.catalog.byId(OpenClaw.id), isNotNull);
    expect(a.boardInput().openclawCommands, isTrue);
    await a.send('OpenClaw 지휘 끄기');
    expect(a.settings.commander, '');
    await KeyStore.put(OpenClaw.id, '');
  });
}
