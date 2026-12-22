import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:royalboss/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 3차 반복 테스트(새 패턴): 5개 언어 × 화면 크기별로 전 화면을 실제로 띄워
/// 글자가 넘치거나(overflow) 그리다 오류가 나지 않는지, 한국어가 남아 있지 않은지 본다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  final hangul = RegExp('[가-힣]');
  // 일부러 한국어로 두는 것: 채팅에 그대로 치는 명령 예시, 언어 이름.
  bool allowedKorean(String s) =>
      s == '한국어' ||
      ['연동해줘', '연결해줘', '시간대', '개선 요청:'].any(s.contains);

  for (final lang in ['ko', 'en', 'ja', 'zh', 'de']) {
    for (final (name, size) in [('휴대폰', const Size(360, 740)), ('PC', const Size(1280, 800))]) {
      testWidgets('$lang · $name: 모든 탭이 오류·넘침 없이 그려지고 번역돼 있다', (t) async {
        SharedPreferences.setMockInitialValues({});
        late AppState a;
        await t.runAsync(() async {
          a = await AppState.create();
          // 키·모델 화면까지 보려면 Free API를 켠다 (기본은 숨김).
          await a.setFreeComponent('freellmapi', false);
          await a.setFreeApi(true);
          await a.selectFrameMain('claude');
        });
        a.settings.lang = lang;
        T.lang = lang;
        addTearDown(() => T.lang = 'ko');
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(RoyalBossApp(a));
        await t.pump(const Duration(milliseconds: 100));
        expect(t.takeException(), isNull, reason: '$lang/$name 첫 화면');

        final leftovers = <String>{};
        void scan(String where) {
          if (lang == 'ko') return;
          for (final w in t.widgetList<Text>(find.byType(Text))) {
            final s = w.data ?? w.textSpan?.toPlainText() ?? '';
            if (hangul.hasMatch(s) && !allowedKorean(s)) leftovers.add('$where: $s');
          }
        }

        scan('chat');
        for (final key in ['projects', 'freeai', 'keys', 'usage', 'feedback', 'settings', 'chat']) {
          await t.tap(find.byKey(Key('nav.$key')).last);
          await t.pump(const Duration(milliseconds: 300));
          expect(t.takeException(), isNull, reason: '$lang/$name/$key');
          scan(key);
        }
        expect(leftovers, isEmpty, reason: '$lang 화면에 한국어가 남음');
      });
    }
  }
}
