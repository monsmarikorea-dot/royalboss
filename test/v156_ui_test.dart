import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/session_import.dart';
import 'package:royalboss/main.dart';
import 'package:royalboss/ui/first_run.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/net.dart';

/// v1.5.6 화면: 상단 AI 지휘판(로컬 AI 맨 위, 접으면 한 줄+아낀 토큰), 왼쪽 가져온 세션, 채팅 위 세션 바, 첫 실행.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  Future<void> settle(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
  }

  Future<AppState> pump(WidgetTester t, {Size size = const Size(1440, 900)}) async {
    SharedPreferences.setMockInitialValues({});
    late AppState a;
    await t.runAsync(() async => a = await AppState.create());
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(RoyalBossApp(a));
    await t.pump(const Duration(milliseconds: 100));
    return a;
  }

  testWidgets('상단: 최상위 줄(로컬 AI) 아래에 유료·무료 프레임 바, 지휘판을 열면 연결 그림과 카드', (t) async {
    await pump(t);
    final top = t.getRect(find.byKey(const Key('cmd.top')));
    final bar = t.getRect(find.byKey(const Key('frameBar')));
    expect(top.bottom <= bar.top + 0.5, isTrue, reason: '로컬 AI 줄이 맨 위');
    expect(find.byKey(const Key('cmd.node.local')), findsOneWidget);
    expect(find.byKey(const Key('cmd.rules')), findsOneWidget);
    await t.tap(find.byKey(const Key('cmd.board')));
    await t.pump();
    expect(find.byKey(const Key('cmd.boardPanel')), findsOneWidget);
    for (final id in ['local', 'claude', 'codex', 'gemini', 'freellmapi']) {
      expect(find.byKey(Key('cmd.card.$id')), findsOneWidget, reason: id);
    }
    await t.tap(find.byKey(const Key('cmd.card.claude')));
    await settle(t);
    expect(find.byKey(const Key('cmd.act.main.claude')), findsOneWidget, reason: '그 자리에서 바꾸기');
    await t.tap(find.byKey(const Key('cmd.act.main.claude')));
    await settle(t);
    expect(t.takeException(), isNull);
  });

  testWidgets('상단 접기: 첫 설정 전에는 못 접고, 끝나면 한 줄로 접혀 아낀 토큰이 보이고 다시 펼친다', (t) async {
    final a = await pump(t);
    final fold = t.widget<IconButton>(find.byKey(const Key('cmd.fold')));
    expect(fold.onPressed, isNull);
    await t.runAsync(a.finishSetup);
    await t.pump();
    await t.tap(find.byKey(const Key('cmd.fold')));
    await t.pump();
    expect(find.byKey(const Key('cmd.folded')), findsOneWidget);
    expect(find.byKey(const Key('cmd.foldedSavings')), findsOneWidget);
    expect(find.byKey(const Key('frameBar')), findsNothing);
    await t.tap(find.byKey(const Key('cmd.menu5')));
    await settle(t);
    expect(find.text('토큰 절약 표시'), findsOneWidget);
    await t.tapAt(const Offset(5, 600));
    await settle(t);
    await t.tap(find.byKey(const Key('cmd.unfold')));
    await t.pump();
    expect(find.byKey(const Key('frameBar')), findsOneWidget);
  });

  testWidgets('왼쪽: 가져온 Claude 프로젝트·세션이 구성 그대로 보이고, 누르면 채팅 위 세션 바에 이름', (t) async {
    final a = await pump(t);
    a.imported = [
      ImportedProject(source: 'claude', name: 'royalboss', sessions: [
        ImportedSession(id: 's1', title: '화면 맞추기', updated: DateTime(2026, 12, 30)),
        ImportedSession(id: 's2', title: '설치 프로그램', updated: DateTime(2026, 12, 29)),
      ]),
      ImportedProject(source: 'codex', name: 'review', sessions: [ImportedSession(id: 'x', title: '검수', updated: DateTime(2026))]),
    ];
    a.refresh();
    await t.pump();
    expect(find.byKey(const Key('import.src.claude')), findsOneWidget);
    expect(find.text('화면 맞추기'), findsOneWidget, reason: '첫 Claude 프로젝트는 펼쳐져 있다');
    await t.tap(find.text('화면 맞추기'));
    await t.pump();
    expect(a.sessionKey, 'claude:s1');
    expect(find.descendant(of: find.byKey(const Key('chat.sessionBar')), matching: find.text('화면 맞추기')), findsOneWidget);
    expect(find.byKey(const Key('chat.sessionSaved')), findsOneWidget);
  });

  testWidgets('세션 AI 배정 창: 수동으로 바꾸면 이 세션에만 저장', (t) async {
    final a = await pump(t);
    await t.tap(find.byKey(const Key('chat.assign')));
    await settle(t);
    await t.tap(find.byKey(const Key('assign.auto')));
    await settle(t);
    expect(find.byKey(const Key('assign.codeEasy')), findsOneWidget);
    await t.tap(find.byKey(const Key('assign.save')));
    await settle(t);
    expect(a.assignFor().auto, isFalse);
    expect(a.assignFor('claude:other').auto, isTrue);
  });

  testWidgets('첫 실행: 켜면 4단계가 보이고 "나중에"로 넘어가면 다시 나오지 않는다', (t) async {
    FirstRun.enabled = true;
    FirstRun.autoRun = false;
    addTearDown(() {
      FirstRun.enabled = false;
      FirstRun.autoRun = true;
    });
    final a = await pump(t);
    expect(find.byKey(const Key('firstRun')), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      expect(find.byKey(Key('firstRun.step$i')), findsOneWidget);
    }
    await t.runAsync(a.finishSetup);
    await t.pump();
    expect(find.byKey(const Key('firstRun')), findsNothing);
  });
}
