import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/main.dart';
import 'package:royalboss/ui/chat_screen.dart';
import 'package:royalboss/ui/free_ai_screen.dart';
import 'package:royalboss/ui/projects_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 이번 사이클이 바꾼 "좌측 사이드바 구조 개편"을 전용 패턴으로 집중 검증한다.
// (상단 새 세션 / 만들기 하위메뉴 라우팅 / 고정됨 프로젝트 목록 / 폴더 / 하단 5대상)
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  const pc = Size(1280, 800);

  Future<AppState> pumpPc(WidgetTester t, {AppState? state}) async {
    SharedPreferences.setMockInitialValues({});
    late AppState a;
    if (state != null) {
      a = state;
    } else {
      await t.runAsync(() async => a = await AppState.create());
    }
    t.view.physicalSize = pc;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(RoyalBossApp(a));
    await t.pump(const Duration(milliseconds: 100));
    return a;
  }

  // 클라우드 빌드(실제 인터넷)에서 긴 업체·모델 이름이 답변 아래 출처 줄을 넘치게 한 일이 있었다.
  for (final size in [pc, const Size(1024, 700), const Size(390, 780)]) {
    testWidgets('답변 출처 줄: 업체·모델 이름이 아주 길어도 ${size.width.toInt()}px 화면에서 넘치지 않는다', (t) async {
      SharedPreferences.setMockInitialValues({});
      late AppState a;
      await t.runAsync(() async => a = await AppState.create());
      a.chat.add(ChatMessage('assistant', '짧은 답',
          via: 'OpenRouter 무료 모델 모음 · meta-llama/llama-3.3-70b-instruct-turbo-free-preview-2026-12-experimental-long-name · 12.3초'));
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(RoyalBossApp(a));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('OpenRouter 무료 모델 모음'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('PC에서 사이드바가 보이고 핵심 섹션 문구가 그려진다', (t) async {
    await pumpPc(t);
    expect(find.byKey(const Key('royalSidebar')), findsOneWidget);
    for (final s in ['새 세션', '만들기', '고정됨', '폴더']) {
      await reveal(t, find.text(T.s(s)));
      expect(find.text(T.s(s)), findsWidgets, reason: '"$s" 섹션이 사이드바에 있어야 함');
    }
    // 하단 5개 대상이 모두 라벨로 존재
    for (final key in ['chat', 'projects', 'freeai', 'usage', 'feedback', 'settings']) {
      expect(find.byKey(Key('nav.$key')), findsOneWidget, reason: '하단 대상 "$key"');
    }
  });

  testWidgets('"새 세션"을 누르면 채팅이 비워지고 채팅 화면으로 돌아온다', (t) async {
    final a = await pumpPc(t);
    await t.runAsync(() async => a.send('안녕'));
    await t.pump(const Duration(milliseconds: 100));
    expect(a.chat.isNotEmpty, true, reason: '메시지를 보내면 기록이 쌓인다');
    await t.tap(find.text(T.s('새 세션')).last);
    await t.pump(const Duration(milliseconds: 100));
    expect(a.chat.isEmpty, true, reason: '새 세션은 채팅을 초기화한다');
    expect(find.byType(ChatScreen), findsOneWidget, reason: '새 세션 후 채팅 탭');
  });

  testWidgets('"만들기" 하위메뉴가 각 탭으로 라우팅된다 (프로젝트 연결→프로젝트, AI 연동→Free AI)', (t) async {
    await pumpPc(t);
    // ExpansionTile을 펼쳐 자식이 생성되게 한다 (펼침 애니메이션이 끝날 때까지 대기)
    await t.tap(find.text(T.s('만들기')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text(T.s('프로젝트 연결')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(ProjectsScreen), findsOneWidget, reason: '프로젝트 연결 → 프로젝트 화면');
    // 만들기가 접혔을 수 있으니 다시 펼친 뒤 AI 연동
    if (find.text(T.s('AI 연동')).evaluate().isEmpty) {
      await t.tap(find.text(T.s('만들기')));
      await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    }
    await t.tap(find.text(T.s('AI 연동')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(FreeAiScreen), findsOneWidget, reason: 'AI 연동 → Free AI 화면');
  });

  testWidgets('고정됨: 프로젝트가 없으면 안내, 가져오면 이름이 뜬다', (t) async {
    late AppState a;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      a = await AppState.create();
    });
    await pumpPc(t, state: a);
    await reveal(t, find.text(T.s('고정된 프로젝트가 없습니다')));
    expect(find.text(T.s('고정된 프로젝트가 없습니다')), findsOneWidget);

    a.importProject('/tmp/MarikoApp');
    await t.pump(const Duration(milliseconds: 100));
    await reveal(t, find.text('MarikoApp'));
    expect(find.text('MarikoApp'), findsWidgets, reason: '가져온 프로젝트가 고정됨 목록에 뜬다');
    expect(find.text(T.s('고정된 프로젝트가 없습니다')), findsNothing, reason: '이제 안내는 사라진다');
  });

  testWidgets('"최근 항목"을 누르면 프로젝트 화면으로 간다', (t) async {
    await pumpPc(t);
    await reveal(t, find.text(T.s('최근 항목')));
    await t.tap(find.text(T.s('최근 항목')));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(ProjectsScreen), findsOneWidget);
  });
}

/// 사이드바 목록은 맨 위에 "쓰던 프로젝트·세션"이 있어 아래 항목은 스크롤해야 보일 수 있다.
Future<void> reveal(WidgetTester t, Finder f) async {
  if (f.evaluate().isNotEmpty) return;
  final list = find.descendant(of: find.byKey(const Key('royalSidebar')), matching: find.byType(Scrollable)).first;
  await t.dragUntilVisible(f, list, const Offset(0, -60), maxIteration: 30);
  await t.pump();
}
