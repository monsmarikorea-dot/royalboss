import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/admin/groups_page.dart';
import 'package:royalboss/core/i18n.dart';

/// 관리자 툴 '그룹' 화면을 실제로 그려서 눌러 본다(버튼 → 서버 상태 변화).
void main() {
  late Directory tmp;
  late AdminServer s;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_groups_ui');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<void> show(WidgetTester t) async {
    t.view.physicalSize = const Size(1400, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: GroupsPage(s))));
  }

  // 서버 호출은 실제 파일 저장(비동기 I/O)을 하므로 runAsync로 끝까지 기다린다.
  Future<void> act(WidgetTester t, Finder f) async {
    await t.runAsync(() async {
      await t.tap(f);
      await Future<void>.delayed(const Duration(milliseconds: 600)); // 느린 CI 디스크 I/O 여유
    });
    await t.pumpAndSettle();
  }

  testWidgets('구글 로그인 설정: 구글 없이 운영 → 입력·저장 → 사용 중 표시', (t) async {
    await show(t);
    expect(find.text('구글 로그인 없이 운영 중'), findsOneWidget);
    await act(t, find.text('설정'));
    await t.enterText(find.widgetWithText(TextField, '클라이언트 ID'), 'abc.apps.googleusercontent.com');
    await t.enterText(find.widgetWithText(TextField, '클라이언트 보안 비밀'), 'sec');
    await act(t, find.descendant(of: find.byType(AlertDialog), matching: find.text('저장')));
    expect(s.googleClientId, 'abc.apps.googleusercontent.com');
    expect(find.text('구글 로그인 사용 중'), findsOneWidget);
  });

  for (final (lang, create, noGoogle) in [('en', 'Create group', 'Running without Google sign-in'), ('ja', 'グループを作成', 'Googleログインなしで運用中'), ('zh', '创建群组', '未启用 Google 登录'), ('de', 'Gruppe erstellen', 'Betrieb ohne Google-Anmeldung')]) {
    testWidgets('$lang: 그룹 화면이 그 언어로 나오고 그룹 만들기·허용이 그대로 동작', (t) async {
      T.lang = lang;
      addTearDown(() => T.lang = 'ko');
      await t.runAsync(() async {
        await s.createGroup('Sales');
        await s.enroll('kim@gmail.com', 'Sales', device: 'PC-1', ip: '192.168.0.7');
      });
      await show(t);
      expect(find.text(noGoogle), findsOneWidget);
      expect(find.text(create), findsOneWidget);
      final hangul = RegExp('[가-힣]');
      final left = t.widgetList<Text>(find.byType(Text)).map((w) => w.data ?? '').where(hangul.hasMatch).toList();
      expect(left, isEmpty, reason: '$lang 화면에 한국어가 남음');
      await act(t, find.byType(Switch));
      expect(s.memberByEmail('kim@gmail.com')?['status'], 'allowed');
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('그룹 만들기 → 목록에 표시', (t) async {
    await show(t);
    await t.enterText(find.widgetWithText(TextField, '새 그룹 이름'), '영업팀');
    await act(t, find.text('그룹 만들기'));
    expect(s.groups.values.any((g) => (g as Map)['name'] == '영업팀'), isTrue);
    expect(find.descendant(of: find.byType(ListTile), matching: find.text('영업팀')), findsOneWidget, reason: '입력칸은 비워지고 목록에만 남는다');
    expect(find.descendant(of: find.byType(TextField), matching: find.text('영업팀')), findsNothing);
  });

  // 클라우드 빌드에서 저장이 늦게 끝나 닫힌 화면에 알림을 띄우다 오류가 난 일이 있었다.
  testWidgets('저장이 끝나기 전에 화면을 닫아도 오류가 나지 않는다', (t) async {
    await show(t);
    await t.enterText(find.widgetWithText(TextField, '새 그룹 이름'), '늦은저장');
    await t.runAsync(() async {
      await t.tap(find.text('그룹 만들기'));
      await t.pumpWidget(const SizedBox()); // 저장 중에 화면을 닫는다
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pump();
    expect(s.groups.values.any((g) => (g as Map)['name'] == '늦은저장'), isTrue, reason: '저장 자체는 끝난다');
    expect(t.takeException(), isNull);
  });

  testWidgets('신청 계정이 IP·위치와 함께 보이고, 스위치로 허용/끄기', (t) async {
    await t.runAsync(() async {
      await s.createGroup('영업팀');
      await s.enroll('kim@gmail.com', '영업팀', device: 'PC-1', ip: '192.168.0.7');
    });
    await show(t);
    expect(find.text('kim@gmail.com'), findsOneWidget);
    expect(find.textContaining('IP 192.168.0.7'), findsOneWidget);
    expect(find.textContaining('위치 내부망'), findsOneWidget);
    expect(find.text('대기'), findsOneWidget);
    await act(t, find.byType(Switch));
    expect(s.isMemberAllowed('kim@gmail.com'), isTrue);
    expect(find.text('허용'), findsOneWidget);
    await act(t, find.byType(Switch));
    expect(s.isMemberAllowed('kim@gmail.com'), isFalse);
  });

  testWidgets('차단하면 허용 스위치가 잠기고, 삭제하면 목록에서 사라짐', (t) async {
    await t.runAsync(() async {
      await s.createGroup('영업팀');
      await s.enroll('bad@gmail.com', '영업팀', ip: '8.8.8.8');
      await s.setMemberAllowed('bad@gmail.com', true);
    });
    await show(t);
    expect(find.textContaining('위치 외부'), findsOneWidget);
    await act(t, find.byTooltip('계정 차단'));
    expect(s.memberStatus('bad@gmail.com'), 'blocked');
    expect(t.widget<Switch>(find.byType(Switch)).onChanged, isNull, reason: '차단 중 허용 불가');
    await act(t, find.byTooltip('계정 삭제'));
    await act(t, find.text('확인'));
    expect(s.memberByEmail('bad@gmail.com'), isNull);
    expect(find.text('bad@gmail.com'), findsNothing);
  });

  testWidgets('없는 그룹을 신청한 계정은 허용 스위치가 잠김', (t) async {
    await t.runAsync(() => s.enroll('x@gmail.com', '없는팀'));
    await show(t);
    expect(find.textContaining('(없는 그룹)'), findsOneWidget);
    expect(t.widget<Switch>(find.byType(Switch)).onChanged, isNull);
  });

  testWidgets('그룹 업데이트 시작 → 정책이 그 그룹으로 켜짐', (t) async {
    late Map g;
    await t.runAsync(() async => g = await s.createGroup('영업팀'));
    await show(t);
    await act(t, find.text('업데이트 시작'));
    await act(t, find.text('확인'));
    expect(s.updatePolicy['enabled'], isTrue);
    expect(s.updatePolicy['groupId'], g['id']);
    expect(find.textContaining('업데이트 배포 중'), findsOneWidget);
  });
}
