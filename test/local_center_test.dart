import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/app/local_commands.dart';
import 'package:royalboss/app/local_runtime.dart';
import 'package:royalboss/core/chat_memory.dart';
import 'package:royalboss/core/local_center.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Settings> freshSettings() async {
  SharedPreferences.setMockInitialValues({});
  return Settings.load();
}

/// 가짜 Ollama: 설치 모델·올라간 모델·만든 파생 모델·내린 모델을 기록한다.
class FakeOllama {
  final installed = <String>['gemma4:12b', 'qwen3.5:4b', 'nomic-embed-text:latest'];
  final loaded = <String>{};
  final created = <String, Map>{};
  final unloaded = <String>[];
  final chats = <Map>[];
  bool alive = true;
  int promptTokens = 500;

  http.Client client() => MockClient((req) async {
        if (!alive) throw const SocketException('down');
        final p = req.url.path;
        Map body() => req.body.isEmpty ? {} : jsonDecode(req.body) as Map;
        switch (p) {
          case '/api/version':
            return http.Response('{"version":"0.20.0"}', 200);
          case '/api/tags':
            return http.Response(jsonEncode({'models': [for (final m in [...installed, ...created.keys]) {'name': m}]}), 200);
          case '/api/ps':
            return http.Response(jsonEncode({'models': [for (final m in loaded) {'name': m}]}), 200);
          case '/api/show':
            return http.Response(jsonEncode({'model_info': {'gemma4.block_count': 48}}), 200);
          case '/api/create':
            final b = body();
            created['${b['model']}'] = b;
            return http.Response('{"status":"success"}', 200);
          case '/api/generate':
            final b = body();
            if (b['keep_alive'] == 0) {
              loaded.remove('${b['model']}');
              unloaded.add('${b['model']}');
            } else {
              loaded.add('${b['model']}');
            }
            return http.Response('{}', 200);
          case '/api/chat':
            final b = body();
            chats.add(b);
            final prompt = '${(b['messages'] as List).first['content']}';
            final text = prompt.contains('[요약]') ? 'OK' : '요약: ${prompt.length}자 대화. 결정: 테마 3';
            return http.Response.bytes(utf8.encode(jsonEncode({'message': {'content': text}, 'prompt_eval_count': promptTokens})), 200);
          case '/api/pull':
            final name = '${body()['model']}';
            installed.add(name);
            return http.Response(
                [
                  jsonEncode({'status': 'pulling', 'total': 100, 'completed': 50}),
                  jsonEncode({'status': 'pulling', 'total': 100, 'completed': 100}),
                  jsonEncode({'status': 'success'}),
                ].join('\n'),
                200);
        }
        return http.Response('nf', 404);
      });
}

void main() {
  group('사양 등급·추천 (게임보스 기준 12/30)', () {
    test('고·중·저사양', () {
      expect(const PcSpec(ramGb: 64, vramGb: 8).tier, SpecTier.high);
      expect(const PcSpec(ramGb: 63.8, vramGb: 12).tier, SpecTier.high);
      expect(const PcSpec(ramGb: 32, vramGb: 8).tier, SpecTier.mid);
      expect(const PcSpec(ramGb: 32, vramGb: 6).tier, SpecTier.mid);
      expect(const PcSpec(ramGb: 32).tier, SpecTier.low);
      expect(const PcSpec(ramGb: 64).tier, SpecTier.low, reason: '그래픽 메모리 없으면 저사양');
    });

    test('추천은 상업 사용 가능 모델만(EXAONE·gemma3 없음), 32GB 미만은 작은 모델', () {
      for (final l in LocalCenter.recommended.values) {
        for (final m in l) {
          expect(m.tag, isNot(contains('exaone')));
          expect(m.tag, isNot(startsWith('gemma3')));
        }
      }
      expect(LocalCenter.recommend(const PcSpec(ramGb: 32)).first.tag, 'gemma4:12b');
      expect(LocalCenter.recommend(const PcSpec(ramGb: 64, vramGb: 8)).first.tag, 'gemma4:26b');
      expect(LocalCenter.recommend(const PcSpec(ramGb: 16)).single.tag, 'qwen3.5:4b');
    });

    test('설치된 모델을 먼저 쓴다', () {
      const low = PcSpec(ramGb: 32);
      expect(LocalCenter.pickInstalled(['qwen3.5:4b', 'gemma4:12b'], low), 'gemma4:12b');
      expect(LocalCenter.pickInstalled(['qwen3.5:4b'], low), 'qwen3.5:4b');
      expect(LocalCenter.pickInstalled(['llama3:8b', 'nomic-embed-text'], low), 'llama3:8b', reason: '추천 밖이라도 들어가면 사용');
      expect(LocalCenter.pickInstalled(['nomic-embed-text'], low), isNull, reason: '임베딩 모델은 요약에 못 씀');
      expect(LocalCenter.pickInstalled([], low), isNull);
    });
  });

  group('메모리 배분', () {
    test('1순위가 그래픽 메모리를 먼저 받고, 둘째는 남은 것', () {
      final p = MemoryPlanner.plan(const PcSpec(ramGb: 64, vramGb: 12), const [LocalSlot('qwen3.5:9b', 2), LocalSlot('gemma4:12b', 1)],
          maxRamPercent: 60, maxVramPercent: 100);
      expect(p.first.model, 'gemma4:12b');
      expect(p.first.gpuGb, greaterThan(p.last.gpuGb));
      expect(p.every((a) => a.resident), isTrue);
      expect(p.fold<double>(0, (s, a) => s + a.gpuGb), lessThanOrEqualTo(12.05));
      expect(p.fold<double>(0, (s, a) => s + a.ramGb), lessThanOrEqualTo(64 * 0.6 + 0.05));
    });

    test('그래픽 메모리 없으면 전부 시스템 메모리, 둘이 안 들어가면 둘째는 "쓸 때만 올림"', () {
      final p = MemoryPlanner.plan(const PcSpec(ramGb: 32), const [LocalSlot('gemma4:12b', 1), LocalSlot('qwen3.5:9b', 2)],
          maxRamPercent: 50);
      expect(p.first.gpuFraction, 0);
      expect(p.first.resident, isTrue);
      expect(p.last.resident, isFalse);
      expect(p.last.reason, anyOf(contains('ondemand'), contains('one_at_a_time')));
    });

    test('최대 사용량을 낮추면 문맥을 줄이고, 그래도 안 되면 막는다', () {
      final small = MemoryPlanner.plan(const PcSpec(ramGb: 32), const [LocalSlot('qwen3.5:9b', 1)], maxRamPercent: 25);
      expect(small.single.ctx, lessThan(32768));
      expect(small.single.ramGb, lessThanOrEqualTo(32 * 0.25 + 0.05));
      final blocked = MemoryPlanner.plan(const PcSpec(ramGb: 16), const [LocalSlot('qwen3.5:35b-a3b', 1)], maxRamPercent: 50);
      expect(blocked.single.reason, 'too_big');
    });

    test('num_gpu: 전부·없음·비율', () {
      expect(MemoryPlanner.numGpu(1, 48), 999);
      expect(MemoryPlanner.numGpu(0, 48), 0);
      expect(MemoryPlanner.numGpu(0.5, 48), 24);
      expect(MemoryPlanner.numGpu(0.5, 0), isNull);
      expect(MemoryPlanner.hardCapGb(const PcSpec(ramGb: 32), 50), 20);
    });
  });

  group('메모리 압박 감시', () {
    test('여유 있으면 그대로, 부족하면 뒤 순서부터, 아주 부족하면 1순위만 남김', () {
      final g = PressureGuard();
      final two = {'rb-gemma4:12b': 1, 'rb-qwen3.5:4b': 2};
      expect(g.decide(totalRam: 32, freeRam: 10, loaded: two).action, PressureAction.none);
      final d = g.decide(totalRam: 32, freeRam: 2.2, loaded: two);
      expect(d.action, PressureAction.unloadLowest);
      expect(d.models, ['rb-qwen3.5:4b']);
      expect(g.decide(totalRam: 32, freeRam: 1, loaded: two).action, PressureAction.unloadAllButFirst);
    });

    test('1순위만 남았는데 3번 연속 부족하면 전부 멈춤(PC 멈춤 방지)', () {
      final g = PressureGuard();
      final one = {'rb-gemma4:12b': 1};
      expect(g.decide(totalRam: 32, freeRam: 1, loaded: one).action, PressureAction.none);
      expect(g.decide(totalRam: 32, freeRam: 1, loaded: one).action, PressureAction.none);
      expect(g.decide(totalRam: 32, freeRam: 1, loaded: one).action, PressureAction.stopAll);
    });
  });

  group('대화 요약 보관함', () {
    List<ChatMessage> convo(int n, {DateTime? from}) {
      final t0 = from ?? DateTime(2026, 12, 30, 9);
      return [
        for (var i = 0; i < n; i++)
          ChatMessage(i.isEven ? 'user' : 'assistant', i == 2 ? '규칙: 개인정보는 무료 AI에 절대 보내지 마' : '메시지 $i 경로 D:\\PROJECT\\A 2026-12-30',
              at: t0.add(Duration(minutes: i))),
      ];
    }

    test('원문 고정 구역은 규칙·결정 문장만', () {
      final p = ChatMemory.pinned(convo(10));
      expect(p.single, contains('절대 보내지 마'));
    });

    test('프로그램 대조: 빠진 경로·날짜·숫자를 찾는다', () {
      final miss = ChatMemory.missingFacts('경로 D:\\PROJECT\\A 날짜 2026-12-30 메모리 32GB, v1.5.3', '요약: 경로 D:\\PROJECT\\A');
      expect(miss, containsAll(['2026-12-30', '32GB', 'v1.5.3']));
      expect(miss, isNot(contains('D:\\PROJECT\\A')));
    });

    test('잘림 확인', () {
      expect(ChatMemory.truncated('가' * 1000, 400, 8192), isFalse);
      expect(ChatMemory.truncated('가' * 1000, 100, 8192), isTrue, reason: '보낸 양의 절반도 못 읽음');
      expect(ChatMemory.truncated('가' * 100000, 8190, 8192), isTrue, reason: '문맥 한계에 붙음');
      expect(ChatMemory.truncated('x', -1, 8192), isFalse);
    });

    test('요약 만들기: 최근 12개는 남기고, 모델·범위 기록, 빠진 사실 덧붙임', () async {
      final all = convo(50);
      final s = await ChatMemory.build(
          all: all, previous: null, model: 'local:gemma4:12b', ctx: 16384, run: (p, {required int ctx}) async => const SummarizeResult('요약본'));
      expect(s, isNotNull);
      expect(s!.model, 'local:gemma4:12b');
      expect(s.covered, 50 - ChatMemory.keepRecent);
      expect(s.text, contains('[빠진 항목 원문]'));
      expect(s.checks, containsAll(['length', 'facts', 'pinned']));
    });

    test('잘리면 반으로 나눠 다시 읽는다, 그래도 잘리면 실패(기존 요약 유지)', () async {
      final all = convo(50);
      var calls = 0;
      final s = await ChatMemory.build(
          all: all,
          previous: null,
          model: 'm',
          ctx: 16384,
          run: (p, {required int ctx}) async {
            calls++;
            return SummarizeResult('요약', promptTokens: calls == 1 ? 10 : ChatMemory.estimateTokens(p));
          });
      expect(s!.checks, contains('split'));
      final fail = await ChatMemory.build(
          all: all, previous: null, model: 'm', ctx: 16384, run: (p, {required int ctx}) async => const SummarizeResult('요약', promptTokens: 1));
      expect(fail, isNull);
    });

    test('요약 모델을 바꿔도 기존 요약본·채팅은 그대로, 새 요약은 새 모델로 이어 쓴다', () async {
      final mem = ChatMemory();
      final all = convo(50);
      mem.summaries.add((await ChatMemory.build(
          all: all, previous: null, model: 'local:gemma4:12b', ctx: 16384, run: (p, {required int ctx}) async => const SummarizeResult('A')))!);
      final more = [...all, ...convo(50, from: DateTime(2026, 12, 30, 12))];
      final before = more.length;
      final next = await ChatMemory.build(
          all: more, previous: mem.latest, model: 'local:qwen3.5:9b', ctx: 8192, run: (p, {required int ctx}) async {
        expect(p, contains('[지난 요약]\nA'), reason: '이전 모델의 요약을 이어받음');
        return const SummarizeResult('B');
      });
      mem.summaries.add(next!);
      expect(more.length, before);
      expect(mem.summaries.map((s) => s.model), ['local:gemma4:12b', 'local:qwen3.5:9b']);
      final again = ChatMemory()..decode(mem.encode());
      expect(again.summaries.first.text, contains('A'));
      expect(again.latest!.covered, 88);
    });

    test('보낼 대화 = 요약 + 원문 고정 구역 + 요약 뒤 대화', () async {
      final mem = ChatMemory();
      final all = convo(50);
      mem.summaries.add((await ChatMemory.build(
          all: all, previous: null, model: 'm', ctx: 16384, run: (p, {required int ctx}) async => const SummarizeResult('요약')))!);
      final ctx = mem.context(all);
      expect(ctx.length, ChatMemory.keepRecent + 1);
      expect(ctx.first.role, 'system');
      expect(ctx.first.content, contains('절대 보내지 마'));
      expect(ChatMemory().context(all).length, 50, reason: '요약 없으면 그대로');
      expect(mem.due(all), isFalse);
    });

    test('요약본 50개를 넘으면 오래된 것부터 보관함으로(최신은 남음)', () {
      final mem = ChatMemory();
      for (var i = 0; i < 55; i++) {
        mem.summaries.add(ChatSummary(text: '$i', model: 'm', upTo: DateTime(2026), covered: i));
      }
      final over = mem.archiveOverflow();
      expect(over.length, 5);
      expect(mem.summaries.length, ChatMemory.maxSummaries);
      expect(mem.latest!.text, '54');
    });
  });

  group('채팅 명령 알아듣기', () {
    test('명령 종류', () {
      expect(LocalCommands.match('요약 모델 qwen3.5:9b로 바꿔'), LocalCmd.summaryModel);
      expect(LocalCommands.match('요약 모델 자동'), LocalCmd.summaryModel);
      expect(LocalCommands.match('지금 요약해줘'), LocalCmd.summarizeNow);
      expect(LocalCommands.match('로컬 ai 메모리 50%로 해줘'), LocalCmd.memory);
      expect(LocalCommands.match('그래픽 메모리 80%'), LocalCmd.memory);
      expect(LocalCommands.match('로컬 ai 우선순위 gemma4:12b, qwen3.5:4b'), LocalCmd.priority);
      expect(LocalCommands.match('qwen3.5:9b 먼저'), LocalCmd.priority);
      expect(LocalCommands.match('로컬 ai 설치해줘'), LocalCmd.install);
      expect(LocalCommands.match('내 pc 사양 확인'), LocalCmd.info);
      expect(LocalCommands.match('로컬 ai 추천'), LocalCmd.info);
      expect(LocalCommands.match('클로드 연동해줘'), isNull);
      expect(LocalCommands.match('오늘 메모리 반도체 시장 50% 올랐대'), isNull, reason: '로컬 AI 말이 없으면 일반 대화');
    });
  });

  group('실행부(가짜 Ollama)', () {
    test('배분을 파생 모델(rb-)에 걸고, 1순위를 미리 올린다', () async {
      final s = await freshSettings();
      s.localPriority = ['gemma4:12b', 'qwen3.5:4b'];
      final o = FakeOllama();
      final rt = LocalRuntime(s, client: o.client(), run: (e, a) async => ProcessResult(0, 1, '', ''), memProbe: () => (32, 20));
      await rt.readSpec();
      expect(rt.spec!.tier, SpecTier.low);
      final plan = await rt.applyPlan();
      expect(plan.map((a) => a.model), ['gemma4:12b', 'qwen3.5:4b']);
      expect(o.created.keys, contains('rb-gemma4:12b'));
      expect((o.created['rb-gemma4:12b']!['parameters'] as Map)['num_gpu'], 0, reason: '그래픽 메모리 없음');
      expect(o.loaded, contains('rb-gemma4:12b'));
    });

    test('그래픽 메모리 있으면 층 수로 num_gpu를 계산', () async {
      final s = await freshSettings();
      final o = FakeOllama();
      final rt = LocalRuntime(s, client: o.client(),
          run: (e, a) async => ProcessResult(0, 0, e == 'nvidia-smi' ? 'RTX 4060, 8188, 7000' : '', ''), memProbe: () => (32, 20));
      await rt.readSpec();
      expect(rt.spec!.vramGb, closeTo(8, 0.1));
      s.summaryModel = 'gemma4:12b';
      await rt.applyPlan();
      final ng = (o.created['rb-gemma4:12b']!['parameters'] as Map)['num_gpu'];
      expect(ng == 999 || (ng is int && ng > 0 && ng <= 48), isTrue);
    });

    test('종료하면 올라간 모델을 모두 내린다', () async {
      final s = await freshSettings();
      final o = FakeOllama()..loaded.addAll(['rb-gemma4:12b', 'qwen3.5:4b']);
      final rt = LocalRuntime(s, client: o.client(), run: (e, a) async => ProcessResult(0, 0, '', ''), memProbe: () => (32, 20));
      await rt.close();
      expect(o.loaded, isEmpty);
      expect(o.unloaded, containsAll(['rb-gemma4:12b', 'qwen3.5:4b']));
      await rt.close(); // 두 번 불러도 안전
    });

    test('감시: 메모리가 부족하면 뒤 순서를 내리고 알린다', () async {
      final s = await freshSettings();
      s.localPriority = ['gemma4:12b', 'qwen3.5:4b'];
      final o = FakeOllama()..loaded.addAll(['rb-gemma4:12b', 'rb-qwen3.5:4b']);
      final notes = <String>[];
      final rt = LocalRuntime(s, client: o.client(), run: (e, a) async => ProcessResult(0, 0, '', ''), memProbe: () => (32, 2.2))
        ..onNotice = notes.add;
      final d = await rt.guardTick();
      expect(d.action, PressureAction.unloadLowest);
      expect(o.unloaded, ['rb-qwen3.5:4b']);
      expect(notes.single, startsWith('local_unload:'));
      await rt.close();
    });

    test('모델 받기 진행률, 요약 호출은 think 끄기·문맥 지정', () async {
      final s = await freshSettings();
      final o = FakeOllama();
      final rt = LocalRuntime(s, client: o.client(), run: (e, a) async => ProcessResult(0, 0, '', ''), memProbe: () => (32, 20));
      final pct = <int>[];
      // 하드웨어 보호: 이 사양(그래픽 메모리 없음)은 모델 2개까지. 이미 2개면 셋째는 막는다.
      expect(await rt.pull('qwen3.5:9b', progress: pct.add), isFalse);
      expect(rt.lastBlocked, contains('2'));
      o.installed.remove('qwen3.5:4b');
      expect(await rt.pull('qwen3.5:9b', progress: pct.add), isTrue);
      expect(pct, [50, 100]);
      final r = await rt.summarize('gemma4:12b', '안녕', ctx: 16384);
      expect(r!.promptTokens, 500);
      expect(o.chats.single['think'], false);
      expect((o.chats.single['options'] as Map)['num_ctx'], 16384);
    });

    test('요약 모델: 고른 것이 설치돼 있으면 그것, 아니면 설치된 추천', () async {
      final s = await freshSettings();
      final rt = LocalRuntime(s, client: FakeOllama().client(), memProbe: () => (32, 20), run: (e, a) async => ProcessResult(0, 1, '', ''));
      await rt.readSpec();
      expect(rt.summaryModelFor(['qwen3.5:4b', 'gemma4:12b']), 'gemma4:12b');
      s.summaryModel = 'qwen3.5:4b';
      expect(rt.summaryModelFor(['qwen3.5:4b', 'gemma4:12b']), 'qwen3.5:4b');
      s.summaryModel = 'llama9:70b';
      expect(rt.summaryModelFor(['qwen3.5:4b', 'gemma4:12b']), 'gemma4:12b', reason: '없는 모델이면 자동으로');
    });
  });

  group('앱 연결(요약 모델 명령·보관·누수)', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('채팅으로 요약 모델 보기·자동으로 바꾸기, 기존 요약본 유지', () async {
      SharedPreferences.setMockInitialValues({});
      final a = await AppState.create();
      a.memory.summaries.add(ChatSummary(text: '옛 요약', model: 'local:gemma4:12b', upTo: DateTime(2026, 12, 30), covered: 30));
      a.settings.summaryModel = 'qwen3.5:9b';
      await a.send('요약 모델');
      expect(a.chat.last.content, contains('qwen3.5:9b'));
      expect(a.chat.last.content, contains('local:gemma4:12b'));
      await a.send('요약 모델 자동으로 바꿔');
      expect(a.settings.summaryModel, '');
      expect(a.memory.summaries.single.text, '옛 요약', reason: '모델을 바꿔도 요약본은 그대로');
      final b = await AppState.create(); // 다시 켜도 남아 있다
      expect(b.memory.summaries.single.model, 'local:gemma4:12b');
      await a.shutdown();
      await a.shutdown(); // 두 번 불러도 안전
    });

    test('대화가 600개를 넘으면 오래된 것은 파일 보관함으로 넘기고 앱 메모리를 비운다', () async {
      SharedPreferences.setMockInitialValues({});
      final a = await AppState.create();
      for (var i = 0; i < 700; i++) {
        a.chat.add(ChatMessage('user', '$i'));
      }
      await a.saveLocal();
      expect(a.chat.length, 400);
      expect(a.chat.first.content, '300');
    });
  });
}
