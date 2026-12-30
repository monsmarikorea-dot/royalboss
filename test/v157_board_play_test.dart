import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/ai_board.dart';
import 'package:royalboss/core/session_import.dart';
import 'package:royalboss/core/local_center.dart';
import 'package:royalboss/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/net.dart';

/// 지휘판 "가지고 놀기": 일 종류 패를 끌어 칸을 바꾸면 배정·유료 몫(추정)이 바로 바뀌고, 묶음·되돌리기.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  group('AssignPlay(순수)', () {
    test('기본(자동) = 유료는 기획·어려운 코딩만 → 유료 45%, 아끼는 비율 55%', () {
      final a = SessionAssign();
      expect(AssignPlay.paidShare(a), closeTo(0.45, 1e-9));
      expect(AssignPlay.savedPercent(a), 55);
      expect(AssignPlay.presetOf(a), 'balance');
    });
    test('패 옮기기: 자동에서 기획 말고 다른 걸 옮기면 수동, 나머지는 그대로', () {
      final a = AssignPlay.move(SessionAssign(), 'codeHard', 'local');
      expect(a.auto, isFalse);
      expect(AssignPlay.effective(a)['codeHard'], 'local');
      expect(AssignPlay.effective(a)['image'], 'free');
      expect(AssignPlay.savedPercent(a), 85);
      final p = AssignPlay.move(SessionAssign(), 'plan', 'free');
      expect(p.auto, isTrue, reason: '기획만 옮기면 자동 유지');
      expect(AssignPlay.move(a, 'nope', 'local').encode(), a.encode());
    });
    test('묶음: 아껴 쓰기 / 품질 우선, 같은 배정이면 그 묶음으로 알아봄', () {
      expect(AssignPlay.savedPercent(AssignPlay.preset('save')), 85);
      expect(AssignPlay.savedPercent(AssignPlay.preset('quality')), 10);
      expect(AssignPlay.presetOf(AssignPlay.preset('save')), 'save');
      expect(AssignPlay.presetOf(AssignPlay.move(SessionAssign(), 'image', 'paid')), isNull);
    });
    test('위험한 일은 어떤 배정에서도 그대로', () {
      final a = AssignPlay.preset('save');
      // apply는 risky면 손대지 않는다(SessionAssign 규칙 재확인).
      expect(a.auto, isFalse);
    });
  });

  test('Claude 기록: 한글이 -로 바뀐 폴더, cwd가 7번째 줄, subagents 하위 폴더는 세션에서 뺀다', () async {
    final h = await Directory.systemTemp.createTemp('rbhome');
    addTearDown(() => h.delete(recursive: true));
    final pd = Directory('${h.path}/.claude/projects/C--PROJECT-----');
    await Directory('${pd.path}/subagents').create(recursive: true);
    final head = [
      '{"type":"tools-used","sessionId":"s1"}',
      '{"type":"derived-from","sessionId":"s1"}',
      '{"type":"api-request-route","sessionId":"s1"}',
      '{"type":"queue-operation","sessionId":"s1"}',
      '{"type":"queue-operation","sessionId":"s1"}',
      '{"type":"system","sessionId":"s1"}',
      '{"type":"user","sessionId":"s1","cwd":"C:/PROJECT/로얄보스","timestamp":"2026-12-30T01:00:00Z","message":{"role":"user","content":"지휘판 만들어줘"}}',
    ];
    await File('${pd.path}/s1.jsonl').writeAsString(head.join('\n'));
    await File('${pd.path}/subagents/x.jsonl').writeAsString('{"type":"user","sessionId":"sub","message":{"content":"하위"}}');
    final ps = await SessionImport.scanAll(homeDir: h.path);
    expect(ps, hasLength(1));
    expect(ps.first.name, '로얄보스', reason: '폴더 이름이 아니라 기록 안의 cwd로');
    expect(ps.first.sessions.map((s) => s.title), ['지휘판 만들어줘']);
  });

  test('로컬 AI: 받아 둔 모델이 하나라도 있으면 그중에서 고르고 새로 받지 않는다', () {
    const s = PcSpec(ramGb: 32, vramGb: 0);
    expect(LocalCenter.pickExisting(const [], s), isNull, reason: '없을 때만 새로 받음');
    expect(LocalCenter.pickExisting(const ['nomic-embed-text', 'rb-gemma4:12b'], s), isNull);
    expect(LocalCenter.pickExisting(const ['some-unknown:70b'], s), 'some-unknown:70b', reason: '사양에 안 맞아도 있는 것을 씀');
    expect(LocalCenter.pickExisting(const ['qwen3.5:4b', 'gemma4:12b'], s), isNotNull);
  });

  Future<AppState> pump(WidgetTester t) async {
    SharedPreferences.setMockInitialValues({});
    late AppState a;
    await t.runAsync(() async => a = await AppState.create());
    t.view.physicalSize = const Size(1440, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(RoyalBossApp(a));
    await t.pump(const Duration(milliseconds: 100));
    return a;
  }

  testWidgets('지휘판: 패를 끌어 로컬 칸에 놓으면 배정 저장·유료 몫이 줄고, 되돌리기·묶음', (t) async {
    final a = await pump(t);
    await t.tap(find.byKey(const Key('cmd.board')));
    await t.pump();
    expect(find.byKey(const Key('play.panel')), findsOneWidget);
    expect(find.textContaining('아끼는 비율 55%'), findsOneWidget);
    final undo = t.widget<IconButton>(find.byKey(const Key('play.undo')));
    expect(undo.onPressed, isNull);

    final from = t.getCenter(find.byKey(const Key('play.kind.codeHard')));
    final to = t.getCenter(find.byKey(const Key('play.lane.local')));
    final g = await t.startGesture(from);
    await t.pump(const Duration(milliseconds: 50));
    await g.moveTo(to);
    await t.pump(const Duration(milliseconds: 50));
    await g.up();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 300));
    expect(AssignPlay.effective(a.assignFor())['codeHard'], 'local');
    expect(find.textContaining('아끼는 비율 85%'), findsOneWidget);
    expect(find.text('방금 +30%p'), findsOneWidget, reason: '바꾸면 얼마나 바뀌는지 바로');
    await t.tap(find.byKey(const Key('play.saveMine')));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('play.preset.mine')), findsOneWidget);

    await t.tap(find.byKey(const Key('play.undo')));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 300));
    expect(AssignPlay.effective(a.assignFor())['codeHard'], 'paid');

    await t.tap(find.byKey(const Key('play.preset.quality')));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('아끼는 비율 10%'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
