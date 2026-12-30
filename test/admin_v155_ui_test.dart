import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/admin/company_card.dart';
import 'package:royalboss/admin/rules_page.dart';
import 'package:royalboss/admin/source_mode_card.dart';
import 'package:royalboss/core/i18n.dart';

/// v1.5.5 관리자 화면(규칙·소스 공개·회사 저장 위치)을 5개 언어·좁은 화면에서 그려 보고 눌러 본다.
void main() {
  late Directory tmp;
  late AdminServer s;
  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_v155');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<void> show(WidgetTester t, Widget w, double width) async {
    t.view.physicalSize = Size(width, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: w)));
  }

  Future<void> act(WidgetTester t, Finder f) async {
    await t.runAsync(() async {
      await t.tap(f);
      await Future<void>.delayed(const Duration(milliseconds: 600)); // 느린 CI 디스크 I/O 여유
    });
    await t.pumpAndSettle();
  }

  for (final lang in ['ko', 'en', 'ja', 'zh', 'de']) {
    for (final width in [1200.0, 400.0]) {
      testWidgets('$lang ${width.toInt()}px: 규칙 추가 → 자동 정리 → 목록·버전', (t) async {
        T.lang = lang;
        addTearDown(() => T.lang = 'ko');
        await show(t, RulesPage(s), width);
        await t.enterText(find.byKey(const Key('rules.input')), '- 토큰을 아낀다\n- 토큰을 아낀다.\n- 백업은 매일 한다');
        await act(t, find.byKey(const Key('rules.add')));
        expect(s.rulesOf('upper'), ['토큰을 아낀다', '백업은 매일 한다']);
        expect(find.byKey(const Key('rules.msg')), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('$lang ${width.toInt()}px: 소스 공개 카드·회사 저장 위치 카드', (t) async {
        T.lang = lang;
        addTearDown(() => T.lang = 'ko');
        await t.runAsync(() => s.createGroup('Dev'));
        await show(t, ListView(children: [SourceModeCard(s), CompanyCard(s)]), width);
        expect(s.sourceMode, 'private');
        await t.tap(find.text(T.s('공개')).first);
        await t.pumpAndSettle();
        await act(t, find.byKey(const Key('src.confirm')));
        for (var i = 0; i < 50 && s.sourceMode != 'public'; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
          await t.pump();
        }
        expect(s.sourceMode, 'public');
        await t.enterText(find.byKey(const Key('company.name')), 'ACME');
        await t.tap(find.text(T.s('NAS 공유 폴더')));
        await t.pumpAndSettle();
        await t.enterText(find.byKey(const Key('company.nas')), tmp.path);
        await t.tap(find.text('Dev'));
        await t.pumpAndSettle();
        await t.ensureVisible(find.byKey(const Key('company.nasTest')));
        await act(t, find.byKey(const Key('company.nasTest')));
        // 쓰기 확인은 디스크 작업이라 느린 CI에서 150ms를 넘길 수 있다 → 끝날 때까지 기다린다(최대 5초).
        for (var i = 0; i < 50 && !s.companyReady; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
          await t.pump();
        }
        expect(s.companyReady, true);
        expect(t.takeException(), isNull);
      });
    }
  }
}
