import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/frame.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/router.dart';
import 'package:royalboss/main.dart';
import 'package:royalboss/ui/shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 3회차(새 패턴): 프레임을 아무 순서로나 마구 바꿔도 규칙이 깨지지 않는지 본다.
/// 고정 시드라 실패하면 같은 순서로 다시 볼 수 있다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void check(AppState a, String where) {
    final f = a.frame;
    final s = a.settings;
    // 1. 메인은 정해진 값 중 하나(또는 미선택)
    expect(['', ...AiFrame.mains], contains(f.main), reason: where);
    // 2. 동반은 메이저일 때만, 그리고 켜져 있는 것만
    if (f.companion.isNotEmpty) {
      expect(f.isMajor, true, reason: '$where: 동반은 메이저일 때만');
      expect(f.companionAvailable(f.companion), true, reason: where);
    }
    // 3. Free API는 FreeLLMapi가 켜져 있으면 절대 켜진 것으로 치지 않는다
    if (s.freeLlmApiEnabled) expect(f.freeApiActive, false, reason: where);
    // 4. 키·모델 메뉴 = Free API 켜짐
    final ids = navDests(f).map((d) => d.id).toList();
    expect(ids.contains('keys'), f.freeApiActive, reason: where);
    expect(ids.toSet().length, ids.length, reason: '$where: 메뉴 중복 없음');
    // 5. 풀 규칙
    final heavy = f.pool('heavy'), light = f.pool('light');
    if (!f.active) {
      expect(heavy, isEmpty, reason: where);
    } else if (f.isFree) {
      expect(heavy, [if (s.freeLlmApiEnabled) 'freellmapi', if (f.freeApiActive) '@direct'], reason: where);
      expect(heavy.any((id) => id.contains('ollama')), false, reason: where);
      expect(light, heavy, reason: where);
    } else {
      final major = AiFrame.providersOf[f.main]!;
      expect(heavy.take(2), major, reason: '$where: 개발은 메이저 먼저');
      expect(heavy.toSet(), light.toSet(), reason: '$where: 두 역할은 같은 AI들을 순서만 달리 쓴다');
      if (f.companion.isEmpty) {
        expect(light, major, reason: '$where: 동반 없으면 메이저만');
      } else {
        expect(major.contains(light.first), false, reason: '$where: 가벼운 일은 Free AI 먼저');
      }
    }
    // 6. 라우터 순서는 풀 밖의 업체를 쓰지 않는다
    if (f.active) {
      for (final p in a.router.ordered('auto')) {
        final inPool = heavy.contains(p.id) || (heavy.contains('@direct') && p.tier != Tier.premium && !AiFrame.managed(p.id));
        expect(inPool, true, reason: '$where: ${p.id}는 이 프레임의 AI가 아님');
      }
    }
    // 7. 라벨은 미선택일 때만 빈다
    expect(f.label.isEmpty, !f.active, reason: where);
  }

  test('무작위 600회 조작: 프레임 규칙이 한 번도 깨지지 않는다', () async {
    SharedPreferences.setMockInitialValues({});
    final a = await AppState.create();
    a.router.cliReady = (_) => true;
    final r = Random(20261222);
    final log = <String>[];
    for (var i = 0; i < 600; i++) {
      final op = r.nextInt(9);
      switch (op) {
        case 0:
        case 1:
          final id = ['', ...AiFrame.mains, '엉뚱'][r.nextInt(6)];
          log.add('main=$id');
          await a.selectFrameMain(id);
        case 2:
        case 3:
          final id = [...AiFrame.companions, 'ollama', 'x'][r.nextInt(AiFrame.companions.length + 2)];
          log.add('companion=$id');
          await a.selectFrameCompanion(id);
        case 4:
          final on = r.nextBool();
          log.add('freellmapi=$on');
          a.settings.freeLlmApiEnabled = on;
        case 5:
          final on = r.nextBool();
          log.add('legacy-ollama=$on'); // 예전 버전이 남긴 값 — 프레임에 아무 영향이 없어야 한다
          a.settings.enabled['local-ollama'] = on;
        case 6:
          final on = r.nextBool();
          log.add('freeApi=$on');
          final ok = await a.setFreeApi(on);
          if (on && a.settings.freeLlmApiEnabled) expect(ok, false, reason: 'FreeLLMapi가 켜져 있으면 거절');
        case 7:
          log.add('raw');
          a.settings.frameMain = ['', 'claude', 'free', 'zzz'][r.nextInt(4)];
          a.settings.frameCompanion = ['', 'ollama', 'direct', '../x'][r.nextInt(4)];
        case 8:
          log.add('reload');
          await a.settings.save();
          final b = await AppState.create();
          expect(b.frame.label, a.frame.label, reason: '저장했다 다시 읽어도 같은 프레임');
      }
      check(a, '#$i ${log.skip(max(0, log.length - 6)).join(' → ')}');
    }
  });

  test('무작위 조작 중 대화: 어떤 프레임에서도 예외는 "쓸 AI 없음" 하나뿐이고 답은 그 프레임의 AI가 한다', () async {
    SharedPreferences.setMockInitialValues({});
    final a = await AppState.create();
    a.router
      ..cliReady = ((id) => id != 'gemini')
      ..cacheEnabled = false
      ..onCliChat = (id, p) async => id == 'codex' ? throw Exception('usage limit') : 'cli:$id';
    final r = Random(7);
    var answered = 0, none = 0;
    for (var i = 0; i < 120; i++) {
      await a.selectFrameMain(AiFrame.majors[r.nextInt(3)]);
      if (r.nextBool()) await a.selectFrameCompanion(AiFrame.companions[r.nextInt(2)]);
      final text = ['로그인 버그 수정해줘 $i', '요즘 트렌드 리서치 $i', '안녕 $i'][r.nextInt(3)];
      try {
        final res = await a.router.chat([ChatMessage('user', text)]);
        answered++;
        expect(a.frame.pool('heavy'), contains(res.provider.id));
      } on NoProviderError {
        none++;
      }
      // 실패로 걸린 대기를 풀어 다음 회차가 같은 조건에서 시작하게 한다.
      for (final id in ['cli-claude', 'cli-codex']) {
        a.router.usageOf(id)
          ..cooldownUntil = null
          ..circuitUntil = null;
      }
    }
    expect(answered, greaterThan(20));
    expect(answered + none, 120);
  });

  testWidgets('화면에서 마구 누르기: 프레임 칩·메뉴를 200번 눌러도 오류·넘침이 없다', (t) async {
    SharedPreferences.setMockInitialValues({});
    late AppState a;
    await t.runAsync(() async => a = await AppState.create());
    t.view.physicalSize = const Size(1100, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(RoyalBossApp(a));
    await t.pump(const Duration(milliseconds: 100));
    final r = Random(99);
    final keys = [
      for (final id in [...AiFrame.mains, 'freellmapi']) 'frame.$id',
      for (final id in ['chat', 'projects', 'freeai', 'usage', 'feedback', 'settings']) 'nav.$id',
    ];
    for (var i = 0; i < 200; i++) {
      final k = keys[r.nextInt(keys.length)];
      final f = find.byKey(Key(k));
      if (f.evaluate().isEmpty) continue;
      await t.tap(f.first, warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 120));
      expect(t.takeException(), isNull, reason: '#$i $k');
      expect(find.byKey(const Key('frameBar')), findsOneWidget, reason: '프레임 바는 항상 보인다');
      check(a, '#$i $k');
    }
  });
}
