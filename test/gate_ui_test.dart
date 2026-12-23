// 4회차(화면): 구글 확인 잠금 화면과 관리자 "프레임별 메뉴 열기"를 5개 언어 × 여러 화면 크기에서 그려 본다.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/admin/frame_menus_card.dart';
import 'package:royalboss/admin/groups_page.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:royalboss/main.dart';
import 'package:royalboss/ui/group_gate.dart';
import 'package:royalboss/ui/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/net.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());
  tearDown(() => T.lang = 'ko');

  const sizes = [Size(1280, 800), Size(700, 900), Size(360, 640)];
  for (final lang in ['ko', 'en', 'ja', 'zh', 'de']) {
    for (final size in sizes) {
      testWidgets('$lang ${size.width.toInt()}px: 구글 확인 전에는 모든 메뉴가 확인 화면, 설정만 열린다', (t) async {
        SharedPreferences.setMockInitialValues({});
        late AppState a;
        await t.runAsync(() async => a = await AppState.create());
        a.settings
          ..lang = lang
          ..adminUrl = 'http://127.0.0.1:9'
          ..groupGateEnabled = true
          ..googleRequired = true
          ..memberStatus = '';
        T.lang = lang;
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(RoyalBossApp(a));
        await t.pump(const Duration(milliseconds: 100));
        expect(find.byType(GroupGate), findsOneWidget);
        for (final m in ['projects', 'freeai', 'usage', 'feedback']) {
          final nav = find.byKey(Key('nav.$m'));
          if (nav.evaluate().isEmpty) continue;
          await t.tap(nav.first);
          await t.pump(const Duration(milliseconds: 100));
          expect(find.byType(GroupGate), findsOneWidget, reason: '$m 메뉴도 잠겨야 함');
        }
        await t.tap(find.byKey(const Key('nav.settings')).first);
        await t.pump(const Duration(milliseconds: 100));
        expect(find.byType(SettingsScreen), findsOneWidget, reason: '설정(언어·서버 주소)은 열려 있어야 함');
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('$lang: 관리자 그룹 화면에 구글 계정·PC 이름·IP·하드웨어 코드가 보이고, 메뉴 열기 카드가 넘치지 않는다', (t) async {
      final tmp = Directory.systemTemp.createTempSync('rb_gui');
      addTearDown(() => tmp.deleteSync(recursive: true));
      late AdminServer s;
      await t.runAsync(() async {
        s = AdminServer(File('${tmp.path}/admin.json'));
        await s.load();
        s.googleVerify = (x) async => x;
        await s.enroll('very.long.account.name.for.layout.check@example-company.co.kr', '',
            device: 'DESKTOP-LONGNAME-0123456789', ip: '192.168.123.234', hw: 'HW-12AB-34CD-56EF-7890');
        await s.setMemberAllowed('very.long.account.name.for.layout.check@example-company.co.kr', true);
        await s.memberSession('very.long.account.name.for.layout.check@example-company.co.kr');
      });
      T.lang = lang;
      for (final size in [const Size(1100, 800), const Size(620, 900)]) {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(MaterialApp(home: Scaffold(body: GroupsPage(s))));
        await t.pump(const Duration(milliseconds: 100));
        expect(find.textContaining('very.long.account.name'), findsWidgets);
        expect(find.textContaining('DESKTOP-LONGNAME-0123456789'), findsOneWidget);
        expect(find.textContaining('192.168.123.234'), findsOneWidget);
        expect(find.textContaining('HW-12AB-34CD-56EF-7890'), findsOneWidget);
        expect(find.byKey(Key('fm.${AdminServer.memberAccountId('very.long.account.name.for.layout.check@example-company.co.kr')}')), findsOneWidget,
            reason: '허용된 사람 줄에서 바로 메뉴를 정할 수 있어야 함');
        expect(t.takeException(), isNull, reason: '그룹 화면 ${size.width}');
        final id = s.accounts.keys.firstWhere((k) => k.startsWith('g:'));
        await t.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: FrameMenusCard(s, id)))));
        await t.tap(find.byKey(Key('fm.$id')));
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
        expect(find.byKey(Key('fm.$id.free.projects')), findsOneWidget);
        expect(t.takeException(), isNull, reason: '메뉴 열기 카드 ${size.width}');
      }
    });
  }
}
