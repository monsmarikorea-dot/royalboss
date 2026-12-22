import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/app/connect_flow.dart';
import 'package:royalboss/core/frame.dart';
import 'package:royalboss/core/free_ai.dart';
import 'package:royalboss/core/incidents.dart';
import 'package:royalboss/core/keys.dart';
import 'package:royalboss/core/major_usage.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/router.dart';
import 'package:royalboss/core/settings.dart';
import 'package:royalboss/hub/cli.dart';
import 'package:royalboss/hub/gateway.dart';
import 'package:royalboss/ui/shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// AI 프레임(상단 프레임 바) 규칙 전용 테스트.
/// 순수 규칙 → 라우터 순서·구독 CLI 대화 → 연결 마법사 → Free AI 찾기 → 문제 수집 → 사용량 계산.

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.create();
}

Future<Settings> freshSettings() async => (await fresh()).settings;

http.Response openAiReply(String text) => http.Response.bytes(
    utf8.encode(jsonEncode({
      'choices': [
        {'message': {'role': 'assistant', 'content': text}}
      ],
      'usage': {'total_tokens': 10}
    })),
    200,
    headers: {'content-type': 'application/json'});

/// 연결 마법사가 하는 일을 흉내 내는 가짜. 무엇을 어떤 순서로 불렀는지 남긴다.
class FakeOps implements ConnectOps {
  final calls = <String>[];
  final installed = <String>{};
  bool loggedIn = false;
  bool nodeFails = false;
  FreeState freeLlm = FreeState.off;
  FreeState ollama = FreeState.off;
  List<String> freeModels = const [];
  List<String> ollamaModels = const [];
  bool canLaunchFree = false;
  bool canLaunchOllama = false;
  String goodKey = 'freellmapi-goodkey123';
  bool finished = false;

  @override
  Future<bool> has(String exe) async => installed.contains(exe);
  @override
  Future<String?> installNode() async {
    calls.add('installNode');
    if (nodeFails) return 'winget 실패';
    installed.add('npm');
    return null;
  }

  @override
  Future<String?> installCli(CliTool tool) async {
    calls.add('installCli:${tool.id}');
    installed.add(tool.exe);
    return null;
  }

  @override
  Future<void> openLogin(CliTool tool) async => calls.add('openLogin:${tool.id}');
  @override
  Future<void> openUrl(String url) async => calls.add('openUrl:$url');
  @override
  Future<String?> verifyCli(String cliId) async {
    calls.add('verify:$cliId');
    return loggedIn ? null : 'not logged in';
  }

  @override
  Future<bool> statusHook() async {
    calls.add('statusHook');
    return true;
  }

  @override
  Future<FreeStatus> probe(String which) async =>
      which == 'ollama' ? FreeStatus(ollama, models: ollamaModels) : FreeStatus(freeLlm, models: freeModels);
  @override
  Future<bool> launch(String which) async {
    calls.add('launch:$which');
    if (which == 'ollama' && canLaunchOllama) {
      ollama = FreeState.connected;
      return true;
    }
    if (which == 'freellmapi' && canLaunchFree) {
      freeLlm = FreeState.needsKey;
      return true;
    }
    return false;
  }

  @override
  Future<String?> install(String which) async {
    calls.add('install:$which');
    if (which == 'ollama') {
      canLaunchOllama = true;
    } else {
      canLaunchFree = true;
    }
    return null;
  }

  @override
  Future<FreeStatus> waitFor(String which) => probe(which);
  @override
  Future<String?> saveFreeKey(String key) async {
    calls.add('saveKey:$key');
    if (key.trim() != goodKey) return '키가 틀림';
    freeLlm = FreeState.connected;
    freeModels = const ['auto'];
    return null;
  }

  @override
  Future<String> pullDefaultModel() async {
    calls.add('pull');
    ollamaModels = const ['qwen3:4b'];
    return '모델 받음';
  }

  @override
  Future<void> finish() async => finished = true;
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('프레임 규칙 (AiFrame)', () {
    test('메인을 고르지 않으면 프레임이 꺼져 있고 풀이 비어 예전 자동 라우팅을 쓴다', () async {
      final f = AiFrame(await freshSettings());
      expect(f.active, false);
      expect(f.label, '');
      expect(f.pool('heavy'), isEmpty);
      expect(f.companion, '');
    });

    test('메이저만: 그 메이저(구독 CLI → API 키)만 쓴다', () async {
      final f = AiFrame(await freshSettings())..selectMain('claude');
      expect(f.label, 'Claude Code');
      expect(f.pool('heavy'), ['cli-claude', 'claude']);
      expect(f.pool('light'), ['cli-claude', 'claude'], reason: 'Free AI 미선택 → 가벼운 일도 메이저');
    });

    test('메이저 + FreeLLMapi: 개발은 메이저 먼저, 가벼운 일은 Free AI 먼저, 서로 이어받는다', () async {
      final f = AiFrame(await freshSettings())
        ..selectMain('gemini')
        ..selectCompanion('freellmapi');
      expect(f.label, 'Gemini + FreeLLMapi');
      expect(f.pool('heavy'), ['cli-gemini', 'gemini', 'freellmapi']);
      expect(f.pool('light'), ['freellmapi', 'cli-gemini', 'gemini']);
    });

    test('메이저 + Ollama: 이 PC Ollama 다음에 관리자 서버 Ollama', () async {
      final f = AiFrame(await freshSettings())
        ..selectMain('openai')
        ..selectCompanion('ollama');
      expect(f.pool('light'), ['local-ollama', 'admin-ollama', 'cli-codex', 'chatgpt']);
    });

    test('동반 슬롯: 같은 것을 다시 누르면 해제, Free AI 메인에서는 못 고른다', () async {
      final s = await freshSettings();
      final f = AiFrame(s)..selectMain('claude');
      f.selectCompanion('ollama');
      expect(f.companion, 'ollama');
      f.selectCompanion('ollama');
      expect(f.companion, '');
      f.selectCompanion('freellmapi');
      f.selectMain('free');
      expect(f.companionSelectable, false);
      expect(f.companion, '', reason: 'Free AI 메인이면 동반 슬롯은 꺼진다');
      f.selectCompanion('ollama');
      expect(s.frameCompanion, 'freellmapi', reason: '꺼진 슬롯은 눌러도 바뀌지 않는다');
    });

    test('Free AI 메인: FreeLLMapi → 이 PC Ollama → 관리자 서버 Ollama 순', () async {
      final f = AiFrame(await freshSettings())..selectMain('free');
      expect(f.label, 'Free AI (FreeLLMapi + Ollama)');
      expect(f.pool('heavy'), ['freellmapi', 'local-ollama', 'admin-ollama']);
      expect(f.pool('light'), f.pool('heavy'));
    });

    test('Free API는 기본 꺼짐이고, FreeLLMapi나 Ollama를 비활성화해야 켤 수 있다', () async {
      final s = await freshSettings();
      final f = AiFrame(s);
      expect(s.freeApiEnabled, false);
      expect(f.freeApiCanEnable, false);
      expect(f.setFreeApi(true), false, reason: '둘 다 켜져 있으면 못 켠다');
      expect(f.keysMenuVisible, false);

      s.ollamaEnabled = false;
      expect(f.freeApiCanEnable, true);
      expect(f.setFreeApi(true), true);
      expect(f.keysMenuVisible, true);

      // 다시 둘 다 켜면 저장값이 남아 있어도 꺼진 것으로 본다.
      s.ollamaEnabled = true;
      expect(f.freeApiActive, false);
      expect(f.keysMenuVisible, false);
    });

    test('Free API를 켜면 직결 키가 동반으로 쓰이고 Free AI 풀에도 들어간다', () async {
      final s = await freshSettings();
      final f = AiFrame(s);
      s.freeLlmApiEnabled = false;
      f.setFreeApi(true);
      f.selectMain('claude');
      f.selectCompanion('direct');
      expect(f.label, 'Claude Code + Free API');
      expect(f.pool('light'), ['@direct', 'cli-claude', 'claude']);
      f.selectMain('free');
      expect(f.pool('heavy'), ['freellmapi', 'local-ollama', '@direct', 'admin-ollama']);
      expect(f.label, 'Free AI (Ollama + Free API)');
    });

    test('비활성화한 동반은 저장돼 있어도 적용되지 않는다', () async {
      final s = await freshSettings();
      final f = AiFrame(s)
        ..selectMain('claude')
        ..selectCompanion('freellmapi');
      s.freeLlmApiEnabled = false;
      expect(f.companion, '');
      expect(f.pool('light'), ['cli-claude', 'claude']);
    });

    test('엉뚱한 값은 미선택으로 본다', () async {
      final s = await freshSettings();
      final f = AiFrame(s)..selectMain('뭔가이상');
      expect(f.active, false);
      s.frameMain = 'hacker';
      expect(f.main, '');
    });

    test('일 분류: 개발 낱말·코드는 heavy, 리서치·회의·짧은 말은 light', () {
      for (final t in ['로그인 버그 수정해줘', '```dart\nvoid main(){}\n```', 'implement the login function', 'この関数のバグを修正して']) {
        expect(AiFrame.classify(t), 'heavy', reason: t);
      }
      for (final t in ['요즘 AI 트렌드 리서치해줘', '회의 안건 아이디어 좀', '안녕', 'summarize this article for me please, thanks a lot', '市场调研一下']) {
        expect(AiFrame.classify(t), 'light', reason: t);
      }
      expect(AiFrame.classify('버그 리서치하고 코드 고쳐'), 'heavy', reason: '둘 다 있으면 개발이 이긴다');
      expect(AiFrame.classify('이번 분기 매출이 떨어진 까닭을 여러 각도에서 길게 따져 보고 다음 분기 계획을 순서대로 적어 줘'), 'heavy',
          reason: '낱말이 없고 길면 메이저');
    });

    test('프레임 관리 업체 구분', () {
      for (final id in ['cli-claude', 'cli-codex', 'freellmapi', 'admin-ollama']) {
        expect(AiFrame.managed(id), true);
      }
      for (final id in ['claude', 'groq', 'local-ollama']) {
        expect(AiFrame.managed(id), false);
      }
    });
  });

  group('좌측 메뉴 구성', () {
    test('기본: 키·모델 숨김, Free AI와 토큰 메뉴가 있다', () async {
      final f = AiFrame(await freshSettings());
      expect(navDests(f).map((d) => d.id), ['chat', 'projects', 'freeai', 'usage', 'feedback', 'settings']);
    });

    test('Free API를 켜면 Free AI 바로 뒤에 키·모델이 나온다', () async {
      final s = await freshSettings();
      final f = AiFrame(s);
      s.freeLlmApiEnabled = false;
      f.setFreeApi(true);
      final d = navDests(f, keyBadge: 3);
      expect(d.map((x) => x.id), ['chat', 'projects', 'freeai', 'keys', 'usage', 'feedback', 'settings']);
      expect(d.firstWhere((x) => x.id == 'keys').badge, 3);
    });
  });

  group('라우터: 프레임 순서와 구독 CLI 대화', () {
    tearDown(() async {
      await KeyStore.put('freellmapi', '');
    });

    test('프레임 미선택이면 프레임 관리 업체가 예전 자동 순서에 섞이지 않는다', () async {
      final a = await fresh();
      a.router.cliReady = (_) => true;
      await KeyStore.put('freellmapi', 'freellmapi-abcdefgh12');
      final ids = a.router.ordered('auto').map((p) => p.id);
      expect(ids.where(AiFrame.managed), isEmpty);
      expect(ids, isNotEmpty, reason: '첫 실행에서도 무료 업체로 대화가 된다');
    });

    test('메이저 프레임: 구독 CLI가 맨 앞, 키 없는 것은 빠진다', () async {
      final a = await fresh();
      a.router.cliReady = (id) => id == 'claude';
      a.frame.selectMain('claude');
      expect(a.router.ordered('auto').map((p) => p.id), ['cli-claude']);
      expect(a.router.current?.id, 'cli-claude');
    });

    test('구독 CLI로 답을 받는다 (API 키 없이)', () async {
      final a = await fresh();
      final prompts = <String>[];
      a.router
        ..cliReady = ((id) => id == 'claude')
        ..onCliChat = (id, prompt) async {
          prompts.add('$id|$prompt');
          return '  CLI가 답했습니다  ';
        };
      a.frame.selectMain('claude');
      final r = await a.router.chat([ChatMessage('user', '로그인 버그 수정해줘')]);
      expect(r.provider.id, 'cli-claude');
      expect(r.text, 'CLI가 답했습니다');
      expect(prompts.single, startsWith('claude|'));
      expect(prompts.single, contains('로그인 버그 수정해줘'));
    });

    test('메이저 + FreeLLMapi: 가벼운 일은 FreeLLMapi, 개발은 메이저로 간다', () async {
      final a = await fresh();
      await KeyStore.put('freellmapi', 'freellmapi-abcdefgh12');
      final hits = <String>[];
      a.router
        ..cliReady = ((id) => id == 'claude')
        ..onCliChat = ((id, prompt) async => 'major')
        ..client = MockClient((req) async {
          hits.add('${req.url}|${req.headers['authorization']}');
          return openAiReply('free');
        });
      a.frame
        ..selectMain('claude')
        ..selectCompanion('freellmapi');

      final light = await a.router.chat([ChatMessage('user', '요즘 AI 트렌드 리서치해줘')]);
      expect(light.provider.id, 'freellmapi');
      expect(light.text, 'free');
      expect(hits.single, contains('/v1/chat/completions'));
      expect(hits.single, contains('Bearer freellmapi-abcdefgh12'));

      final heavy = await a.router.chat([ChatMessage('user', '결제 모듈 버그 수정해줘')]);
      expect(heavy.provider.id, 'cli-claude');
      expect(hits.length, 1, reason: '개발은 Free AI로 보내지 않는다');
    });

    test('메이저가 한도에 걸리면 Free AI가 이어받는다', () async {
      final a = await fresh();
      await KeyStore.put('freellmapi', 'freellmapi-abcdefgh12');
      a.router
        ..cliReady = ((id) => id == 'claude')
        ..onCliChat = ((id, prompt) async => throw Exception('usage limit reached'))
        ..client = MockClient((req) async => openAiReply('이어받음'));
      a.frame
        ..selectMain('claude')
        ..selectCompanion('freellmapi');
      final r = await a.router.chat([ChatMessage('user', '결제 모듈 버그 수정해줘')]);
      expect(r.provider.id, 'freellmapi');
      expect(r.text, '이어받음');
      expect(r.log.join('\n'), contains('Claude Code'));
    });

    test('Free AI 프레임: FreeLLMapi가 죽으면 관리자 서버 Ollama로 이어진다', () async {
      final a = await fresh();
      await KeyStore.put('freellmapi', 'freellmapi-abcdefgh12');
      a.settings
        ..adminUrl = 'http://admin.test:9000'
        ..accountToken = 'member-token'
        ..adminOllamaModels = ['qwen3:4b'];
      await a.catalog.load();
      final hits = <String>[];
      a.router.client = MockClient((req) async {
        hits.add('${req.url.host}${req.url.path}|${req.headers['authorization']}');
        if (req.url.host == '127.0.0.1') return http.Response('{"error":"no credits"}', 429);
        return openAiReply('관리자 Ollama');
      });
      a.frame.selectMain('free');
      expect(a.router.ordered('auto').map((p) => p.id), ['freellmapi', 'admin-ollama']);
      final r = await a.router.chat([ChatMessage('user', '안녕')]);
      expect(r.provider.id, 'admin-ollama');
      expect(r.text, '관리자 Ollama');
      expect(hits.last, 'admin.test/api/ollama/v1/chat/completions|Bearer member-token', reason: '멤버 토큰으로 관리자 서버를 거친다');
    });

    test('로그인이 풀린 CLI는 "연결 안 됨"으로 바뀌어 연결 아이콘이 다시 뜨고, 다시 되면 풀린다', () async {
      final a = await fresh();
      a.cli.installed['claude'] = true;
      a.frame.selectMain('claude');
      expect(a.frameConnected('claude'), true);
      a.cliAsker = (id, prompt) async => throw StateError("Authentication error · Claude Code isn't signed in");
      await expectLater(a.router.chat([ChatMessage('user', '버그 수정해줘')]), throwsA(isA<NoProviderError>()));
      expect(a.cliNeedsLogin, {'claude'});
      expect(a.frameConnected('claude'), false, reason: '프레임 바에 연결 아이콘이 다시 뜬다');

      // 사용자가 마법사에서 다시 로그인 → 확인 호출이 성공하면 대기가 풀려 바로 다시 쓴다.
      a.cliAsker = (id, prompt) async => 'OK';
      expect(await a.askCli('claude', 'Reply with the single word: OK'), 'OK');
      expect(a.frameConnected('claude'), true);
      final r = await a.router.chat([ChatMessage('user', '버그 다시 수정해줘')]);
      expect(r.provider.id, 'cli-claude');
      expect(a.frameConnected('claude'), true);
    });

    test('한도 같은 다른 오류는 로그인 문제로 치지 않는다', () async {
      final a = await fresh();
      a.cli.installed['codex'] = true;
      a.cliAsker = (id, prompt) async => throw StateError('usage limit reached, try again later');
      await expectLater(a.askCli('codex', 'x'), throwsStateError);
      expect(a.cliNeedsLogin, isEmpty);
    });

    test('프레임에 쓸 AI가 하나도 없으면 연결 안내와 함께 멈춘다', () async {
      final a = await fresh();
      a.router.cliReady = (_) => false;
      a.frame.selectMain('gemini');
      expect(a.router.ordered('auto'), isEmpty);
      await expectLater(
          a.router.chat([ChatMessage('user', '안녕')]), throwsA(isA<NoProviderError>().having((e) => '$e', '안내', contains('Gemini'))));
    });

    test('구독 CLI는 코드·개인정보를 보내도 되는 업체다 (코드 보호가 켜져 있어도 개발이 된다)', () async {
      final a = await fresh();
      a.settings.protectProjectCode = true;
      a.router
        ..cliReady = ((id) => id == 'claude')
        ..onCliChat = ((id, prompt) async => '고쳤습니다');
      a.frame.selectMain('claude');
      final r = await a.router.chat([ChatMessage('user', '이 코드 고쳐줘\n```dart\nimport "dart:io";\nclass A { void f() { print(1); } }\n```')]);
      expect(r.provider.id, 'cli-claude');
    });

    test('프로젝트 실행 순서: 메이저 CLI, FreeLLMapi를 고르면 무료 풀로 도는 Claude Code가 뒤에 붙는다', () async {
      final a = await fresh();
      expect(a.frameJobPlan().$1, isNull, reason: '프레임 미선택 → 프로젝트 기본 순서');
      a.frame.selectMain('openai');
      expect(a.frameJobPlan().$1, ['codex']);
      await KeyStore.put('freellmapi', 'freellmapi-abcdefgh12');
      a.frame.selectCompanion('freellmapi');
      final (order, env) = a.frameJobPlan();
      expect(order, ['codex', 'claude@free']);
      expect(env['claude@free']!['ANTHROPIC_AUTH_TOKEN'], 'freellmapi-abcdefgh12');
      expect(env['claude@free']!['ANTHROPIC_BASE_URL'], a.settings.freeLlmApiUrl);
      a.frame.selectMain('free');
      expect(a.frameJobPlan().$1, ['claude@free']);
    });

    test('프레임 선택은 저장돼 다시 켜도 남는다', () async {
      final a = await fresh();
      await a.selectFrameMain('gemini');
      await a.selectFrameCompanion('ollama');
      final b = await AppState.create();
      expect(b.frame.label, 'Gemini + Ollama');
    });
  });

  group('채팅으로 프레임 바꾸기', () {
    test('"클로드 프레임", "제미나이 + 올라마 프레임", "Free AI 프레임", "프레임 해제"', () async {
      final a = await fresh();
      await a.send('클로드 프레임');
      expect(a.frame.label, 'Claude Code');
      await a.send('제미나이 + 올라마 프레임');
      expect(a.frame.label, 'Gemini + Ollama');
      await a.send('Free AI 프레임');
      expect(a.frame.main, 'free');
      await a.send('프레임 해제');
      expect(a.frame.active, false);
    });
  });

  group('연결 마법사 (한 번 클릭 → 자동 설치 → 필요한 것만 안내)', () {
    test('메이저: 설치는 묻지 않고 다 하고, 로그인에서만 멈춘다', () async {
      final ops = FakeOps();
      final flow = ConnectFlow('claude', ops);
      expect(flow.steps.map((s) => s.id), ['m.node', 'm.cli', 'm.login', 'm.verify', 'm.usage']);
      final run = flow.run();
      await settle();
      expect(ops.calls.take(2), ['installNode', 'installCli:claude'], reason: '자동 단계가 먼저 끝난다');
      expect(ops.calls, contains('openLogin:claude'), reason: '로그인 창은 앱이 열어 준다');
      expect(flow.current?.id, 'm.login');
      expect(flow.current?.state, FlowState.action);
      expect(flow.steps[0].state, FlowState.done);
      expect(flow.steps[1].state, FlowState.done);

      // 로그인 안 하고 완료를 누르면 넘어가지 않고 다시 안내한다.
      flow.userDone();
      await settle();
      expect(flow.current?.id, 'm.login');
      expect(flow.current?.state, FlowState.action);

      ops.loggedIn = true;
      flow.userDone();
      await run;
      expect(flow.done, true);
      expect(ops.finished, true);
      expect(ops.calls, contains('statusHook'));
    });

    test('이미 다 돼 있으면 한 번도 멈추지 않고 끝난다', () async {
      final ops = FakeOps()
        ..installed.addAll(['npm', 'gemini'])
        ..loggedIn = true;
      final flow = ConnectFlow('gemini', ops);
      await flow.run();
      expect(flow.done, true);
      expect(flow.steps.where((s) => s.state == FlowState.skipped).map((s) => s.id), ['m.node', 'm.cli', 'm.login']);
      expect(ops.calls, isNot(contains('installNode')));
      expect(ops.calls, isNot(contains('openLogin:gemini')));
    });

    test('자동 설치가 실패하면 그 단계에서 멈추고, 다시 시도하면 이어서 간다', () async {
      final ops = FakeOps()
        ..nodeFails = true
        ..loggedIn = true;
      final flow = ConnectFlow('openai', ops);
      await flow.run();
      expect(flow.failed, true);
      expect(flow.current?.id, 'm.node');
      expect(flow.current?.detail, contains('winget 실패'));
      expect(ops.finished, false);

      ops.nodeFails = false;
      await flow.run();
      expect(flow.done, true);
      expect(ops.calls, contains('installCli:codex'));
    });

    test('FreeLLMapi: 설치·실행은 자동, 통합 키만 받는다 (틀린 키·빈 값은 다시)', () async {
      final ops = FakeOps();
      final flow = ConnectFlow('freellmapi', ops);
      final run = flow.run();
      await settle();
      expect(ops.calls, containsAllInOrder(['launch:freellmapi', 'install:freellmapi', 'launch:freellmapi']));
      expect(flow.current?.id, 'f.key');
      expect(flow.current?.wantsInput, true);

      flow.userDone('');
      await settle();
      expect(flow.current?.id, 'f.key', reason: '빈 값이면 그대로');
      flow.userDone('freellmapi-wrong');
      await settle();
      expect(flow.current?.id, 'f.key');
      expect(flow.current?.detail, '키가 틀림');

      flow.userDone('  freellmapi-goodkey123 ');
      await settle();
      expect(flow.current?.id, 'f.providers', reason: '모델이 하나뿐이면 무료 업체 키 안내(선택)');
      flow.userDone();
      await run;
      expect(flow.done, true);
    });

    test('Ollama: 사람 손이 하나도 필요 없다 (설치 → 실행 → 기본 모델 → 확인)', () async {
      final ops = FakeOps();
      final flow = ConnectFlow('ollama', ops);
      await flow.run();
      expect(flow.done, true);
      expect(flow.steps.any((s) => s.manual), false);
      expect(ops.calls, containsAllInOrder(['install:ollama', 'launch:ollama', 'pull']));
    });

    test('Free AI: FreeLLMapi와 Ollama를 함께 연결한다 (Ollama를 꺼 둔 사람은 건너뜀)', () async {
      expect(ConnectFlow('free', FakeOps()).steps.map((s) => s.id),
          ['f.install', 'f.launch', 'f.key', 'f.providers', 'f.verify', 'o.install', 'o.launch', 'o.model', 'o.verify']);
      expect(ConnectFlow('free', FakeOps(), includeOllama: false).steps.any((s) => s.id.startsWith('o.')), false);
    });

    test('취소하면 더 진행하지 않는다', () async {
      final ops = FakeOps();
      final flow = ConnectFlow('claude', ops);
      final run = flow.run();
      await settle();
      flow.cancel();
      await run;
      expect(flow.done, false);
      expect(ops.finished, false);
    });
  });

  group('Free AI 찾기 (FreeHub)', () {
    tearDown(() async => KeyStore.put('freellmapi', ''));

    test('FreeLLMapi: 꺼져 있으면 off, 켜져 있고 키가 없으면 키 필요, 키가 맞으면 연결됨', () async {
      final s = await freshSettings();
      var up = false;
      final hub = FreeHub(s, client: MockClient((req) async {
        if (!up || req.url.port != 3001) throw Exception('connection refused');
        if (req.url.path != '/v1/models') return http.Response('', 404);
        final auth = req.headers['authorization'] ?? '';
        if (auth.isEmpty) return http.Response('{"data":[]}', 200);
        if (auth != 'Bearer freellmapi-realkey123') return http.Response('{}', 401);
        return http.Response('{"data":[{"id":"auto"},{"id":"groq/llama"}]}', 200);
      }));
      expect((await hub.probeFreeLlmApi()).state, FreeState.off);

      up = true;
      expect((await hub.probeFreeLlmApi()).state, FreeState.needsKey);
      expect(s.freeLlmApiUrl, 'http://127.0.0.1:3001', reason: '찾은 포트를 기억한다(데스크톱 31415 · 서버 3001)');

      await KeyStore.put('freellmapi', 'freellmapi-wrongkey1');
      expect((await hub.probeFreeLlmApi()).state, FreeState.needsKey);

      await KeyStore.put('freellmapi', 'freellmapi-realkey123');
      final st = await hub.probeFreeLlmApi();
      expect(st.ok, true);
      expect(st.models, ['auto', 'groq/llama']);
    });

    test('Ollama: 모델 목록을 읽는다, 없으면 off', () async {
      final s = await freshSettings();
      final on = FreeHub(s, client: MockClient((req) async => http.Response('{"models":[{"name":"qwen3:4b"},{"name":"llama3"}]}', 200)));
      final st = await on.probeOllama();
      expect(st.ok, true);
      expect(st.models, ['qwen3:4b', 'llama3']);
      final off = FreeHub(s, client: MockClient((req) async => throw Exception('refused')));
      expect((await off.probeOllama()).state, FreeState.off);
    });

    test('자기 자신(ROYALBOSS 허브)을 FreeLLMapi로 착각하지 않는다', () async {
      final s = await freshSettings();
      final asked = <int>[];
      // 31500 = 내 허브(포트로 거름), 31415 = 예전 버전 ROYALBOSS(응답 문구로 거름), 3001 = 표식 헤더가 있는 다른 ROYALBOSS
      final hub = FreeHub(s, selfPort: () => 31500, client: MockClient((req) async {
        asked.add(req.url.port);
        if (req.url.port == 31415) return http.Response.bytes(utf8.encode('{"error":{"message":"ROYALBOSS 통합 키가 필요합니다"}}'), 401);
        return http.Response('{"data":[]}', 200, headers: {'x-royalboss': 'hub'});
      }));
      s.freeLlmApiUrl = 'http://127.0.0.1:31500';
      expect((await hub.probeFreeLlmApi()).state, FreeState.off);
      expect(asked, isNot(contains(31500)), reason: '내 허브 포트에는 묻지도 않는다');
    });

    test('FreeLLMapi가 포트를 옮겨 떠도(31415가 잡혀 있을 때) 그 앱 설정 파일의 포트로 찾아간다', () async {
      final dir = Directory.systemTemp.createTempSync('rb_fl');
      addTearDown(() => dir.deleteSync(recursive: true));
      expect(FreeHub.readDesktopPort(dir.path), isNull, reason: '파일 없음');
      File('${dir.path}/config.json').writeAsStringSync('{"theme":"dark","port":40123}');
      expect(FreeHub.readDesktopPort(dir.path), 40123);
      File('${dir.path}/config.json').writeAsStringSync('깨진 파일');
      expect(FreeHub.readDesktopPort(dir.path), isNull);
      expect(FreeHub.desktopDataDirs({'APPDATA': r'C:\Users\me\AppData\Roaming'}).first, contains('FreeLLMAPI'));

      final s = await freshSettings();
      await KeyStore.put('freellmapi', 'freellmapi-realkey123');
      final hub = FreeHub(s, client: MockClient((req) async {
        if (req.url.port != 40123) throw Exception('refused');
        return http.Response('{"data":[{"id":"auto"}]}', 200);
      }))
        ..desktopPorts = () => [40123];
      final st = await hub.probeFreeLlmApi();
      expect(st.ok, true);
      expect(s.freeLlmApiUrl, 'http://127.0.0.1:40123');
    });

    test('허브 기본 포트는 FreeLLMapi 데스크톱 포트 범위와 겹치지 않는다', () {
      expect(FreeHub.freeLlmApiPorts, isNot(contains(Gateway.defaultPort)));
    });

    test('허브 포트가 다른 프로그램에 잡혀 있으면 다음 포트로 옮겨 열고, 응답에 ROYALBOSS 표식을 단다', () async {
      HttpOverrides.global = null;
      HttpServer? squatter;
      try {
        squatter = await HttpServer.bind(InternetAddress.loopbackIPv4, Gateway.defaultPort);
        squatter.listen((r) => r.response
          ..statusCode = 404
          ..close());
      } catch (_) {
        // 다른 테스트가 이미 그 포트를 쓰고 있어도 "잡혀 있는" 상황은 같다.
      }
      final a = await fresh();
      await a.startGateway();
      addTearDown(() async {
        await a.gateway?.stop();
        await squatter?.close(force: true);
      });
      expect(a.gateway!.running, true, reason: '포트가 잡혀 있어도 허브는 떠야 한다(휴대폰 연결 유지)');
      expect(a.gateway!.port, isNot(Gateway.defaultPort));
      final r = await http.get(Uri.parse('http://127.0.0.1:${a.gateway!.port}/v1/models'));
      expect(r.statusCode, 401);
      expect(r.headers[Gateway.marker], 'hub');
      // 실제 허브를 상대로: 내 허브는 FreeLLMapi가 아니다.
      a.settings.freeLlmApiUrl = 'http://127.0.0.1:${a.gateway!.port}';
      expect((await a.freeHub.probeFreeLlmApi()).state, FreeState.off);
    });

    test('통합 키 모양(freellmapi-…)을 알아본다', () {
      expect(KeyStore.detectProvider('freellmapi-abcdefgh12345'), 'freellmapi');
    });
  });

  group('문제 자동 수집 (IncidentLog · HangWatch)', () {
    test('같은 문제는 숫자·경로·id가 달라도 하나로 묶어 횟수만 올린다', () async {
      final s = await freshSettings();
      IncidentLog.init(s, appVersion: '1.4.0', appBuild: 19);
      IncidentLog.record('error', "Timeout after 30s at C:\\Users\\kim\\proj\\main.dart:120 id 9f8e7d6c5b4a");
      IncidentLog.record('error', "Timeout after 45s at C:\\Users\\lee\\other\\main.dart:7 id 1a2b3c4d5e6f");
      IncidentLog.record('crash', '시작 직후 종료');
      expect(IncidentLog.pending.length, 2);
      final e = IncidentLog.pending.first;
      expect(e['count'], 2);
      expect(e['build'], 19);
      expect('${e['message']}', isNot(contains('kim')), reason: '경로(사용자 이름)를 남기지 않는다');
      expect('${e['message']}', isNot(contains('9f8e7d6c5b4a')));
    });

    test('못 보낸 기록은 기기에 남고, 보낸 것만 지운다', () async {
      final s = await freshSettings();
      IncidentLog.init(s, appVersion: '1.4.0', appBuild: 19);
      IncidentLog.record('hang', '화면이 7초 멈춤');
      final batch = IncidentLog.snapshot();
      IncidentLog.record('error', '보내는 사이 새로 난 문제');
      // 다시 켠 것처럼 저장소에서 읽는다.
      IncidentLog.init(s, appVersion: '1.4.0', appBuild: 19);
      expect(IncidentLog.pending.length, 2, reason: '저장돼 있다');
      IncidentLog.sent(batch);
      expect(IncidentLog.pending.single['kind'], 'error');
    });

    test('쌓이는 양에 상한이 있다', () async {
      final s = await freshSettings();
      IncidentLog.init(s, appVersion: '1.4.0', appBuild: 19);
      for (var i = 0; i < 80; i++) {
        IncidentLog.record('error', '문제 ${String.fromCharCode(0xAC00 + i)}');
      }
      expect(IncidentLog.pending.length, IncidentLog.maxPending);
      IncidentLog.init(s, appVersion: '1.4.0', appBuild: 19);
      IncidentLog.sent(IncidentLog.snapshot());
    });

    test('화면 멈춤 감시: 5초 넘게 늦으면 멈춤, 절전에서 깨어난 것은 멈춤이 아니다', () {
      final t0 = DateTime(2026, 12, 22, 10);
      final w = HangWatch()..tick(t0);
      expect(w.tick(t0.add(const Duration(seconds: 2))), isNull);
      expect(w.tick(t0.add(const Duration(seconds: 4, milliseconds: 500))), isNull);
      expect(w.tick(t0.add(const Duration(seconds: 14))), 7, reason: '9.5초 만에 돌았다 → 7초 멈춤');
      expect(w.tick(t0.add(const Duration(hours: 3))), isNull, reason: '절전');
    });
  });

  group('메이저 사용량 (남은 양 · 예상 시간)', () {
    test('Claude Code 상태줄: 5시간·7일 구간', () {
      final reset = DateTime(2026, 12, 22, 15).millisecondsSinceEpoch ~/ 1000;
      final w = MajorUsage.parseClaude(jsonEncode({
        'rate_limits': {
          'five_hour': {'used_percentage': 40, 'resets_at': reset},
          'seven_day': {'used_percentage': 12.5, 'resets_at': reset + 86400},
        }
      }));
      expect(w.map((x) => x.minutes), [300, 10080]);
      expect(w.first.remainingPercent, 60);
      expect(w.first.resetsAt, DateTime(2026, 12, 22, 15));
      expect(w.last.remainingPercent, 87.5);
    });

    test('Codex 세션 기록: 깊이 들어 있어도 찾고, 남은 초로 리셋 시각을 구한다', () {
      final at = DateTime(2026, 12, 22, 10);
      final w = MajorUsage.parseCodex(
          jsonEncode({
            'type': 'event_msg',
            'payload': {
              'rate_limits': {
                'primary': {'used_percent': 25, 'window_minutes': 300, 'resets_in_seconds': 3600},
                'secondary': {'used_percent': 80, 'window_minutes': 10080},
              }
            }
          }),
          at: at);
      expect(w.length, 2);
      expect(w.first.resetsAt, at.add(const Duration(hours: 1)));
      expect(w.last.remainingPercent, 20);
      expect(w.last.resetsAt, isNull);
    });

    test('깨진 값·한도 정보 없음은 빈 목록', () {
      expect(MajorUsage.parseClaude('not json'), isEmpty);
      expect(MajorUsage.parseClaude('{"model":"x"}'), isEmpty);
      expect(MajorUsage.parseCodex('{"a":[1,2,{"b":3}]}'), isEmpty);
    });

    test('예상 사용 가능 시간: 지금 속도로 리셋 전에 바닥나면 그 시간, 아니면 충분', () {
      final now = DateTime(2026, 12, 22, 12);
      // 5시간 구간이 2시간 지났고(리셋까지 3시간) 80% 썼다 → 0.5시간 뒤 바닥.
      final fast = UsageWindow(300, 80, now.add(const Duration(hours: 3)));
      expect(fast.exhaustsIn(now), const Duration(minutes: 30));
      // 같은 시점에 20%만 썼다 → 리셋까지 충분.
      expect(UsageWindow(300, 20, now.add(const Duration(hours: 3))).exhaustsIn(now), isNull);
      expect(UsageWindow(300, 100, now.add(const Duration(hours: 3))).exhaustsIn(now), Duration.zero);
      expect(UsageWindow(300, 0, now.add(const Duration(hours: 3))).exhaustsIn(now), isNull);
      expect(UsageWindow(300, 50, null).exhaustsIn(now), isNull, reason: '리셋 시각을 모르면 추정하지 않는다');
      expect(UsageWindow(300, 130, null).remainingPercent, 0);
    });
  });
}
