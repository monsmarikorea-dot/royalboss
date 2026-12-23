// 관리자 툴에서 계정별·프레임별로 클라이언트 메뉴를 열어 주는 기능.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/admin/frame_menus_card.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/frame_menus.dart';
import 'package:royalboss/core/policy.dart';
import 'package:royalboss/core/settings.dart';
import 'package:royalboss/core/totp.dart';
import 'package:royalboss/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/net.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  group('규칙', () {
    test('정하지 않으면 전부 열림, 정한 프레임만 제한, 채팅·설정은 항상 열림', () {
      final m = {'claude': ['projects'], 'free': <String>[]};
      expect(FrameMenus.open(null, 'claude', 'keys'), true);
      expect(FrameMenus.open(m, 'claude', 'projects'), true);
      expect(FrameMenus.open(m, 'claude', 'usage'), false);
      expect(FrameMenus.open(m, 'gemini', 'usage'), true);
      for (final f in FrameMenus.frames) {
        expect(FrameMenus.open(m, f, 'chat'), true);
        expect(FrameMenus.open(m, f, 'settings'), true);
      }
      expect(FrameMenus.open(m, 'free', 'feedback'), false);
    });

    test('프레임을 고르지 않은 상태(자동)도 따로 제한할 수 있어 우회가 안 된다', () {
      final m = {'auto': <String>[]};
      expect(FrameMenus.open(m, '', 'projects'), false);
      expect(FrameMenus.open(m, 'something-unknown', 'projects'), false);
      expect(FrameMenus.open(m, 'claude', 'projects'), true);
    });

    test('이상한 값은 버린다', () {
      expect(FrameMenus.clean('x'), isEmpty);
      expect(FrameMenus.clean({'claude': ['usage', 'projects', 'hack', 3], 'nope': ['projects'], 'free': 'all'}), {'claude': ['projects', 'usage']});
    });
  });

  group('서버 ↔ 클라이언트(실제 통신)', () {
    late Directory tmp;
    late AdminServer s;
    late Settings st;
    late String base;
    Future<http.Response> post(String path, Map body, {String? token}) => http.post(Uri.parse('$base$path'),
        headers: {'content-type': 'application/json', if (token != null) 'authorization': 'Bearer $token'}, body: jsonEncode(body));

    setUp(() async {
      tmp = Directory.systemTemp.createTempSync('rb_fm');
      s = AdminServer(File('${tmp.path}/admin.json'));
      await s.load();
      await s.start(port: 0);
      base = 'http://127.0.0.1:${s.port}';
      await s.createAccount('Kim', 'pw1');
      await s.createAccount('Lee', 'pw2');
      SharedPreferences.setMockInitialValues({});
      st = await Settings.load();
    });
    tearDown(() async {
      await s.stop();
      tmp.deleteSync(recursive: true);
    });

    test('관리자가 정한 메뉴가 그 계정에만 내려가고, 바꾸면 다음 확인 때 반영된다', () async {
      final pol = Policy(st);
      await pol.login(base, 'kim', 'pw1');
      expect(pol.connected, true);
      expect(st.frameMenus, isEmpty);
      await s.setFrameMenus('kim', 'gemini', ['usage']);
      await pol.sync();
      expect(st.frameMenus, {'gemini': ['usage']});
      await s.setFrameMenus('kim', 'gemini', null);
      await pol.sync();
      expect(st.frameMenus, isEmpty, reason: '제한을 풀면 다시 전부 열림');
      // 다른 계정은 영향 없음
      expect(((s.accounts['lee'] as Map)['perms'] as Map)['frameMenus'], isNull);
    });

    test('저장된다: 서버를 껐다 켜도 계정별 설정이 남는다', () async {
      await s.setFrameMenus('lee', 'claude', ['projects', 'keys']);
      await s.stop();
      s = AdminServer(File('${tmp.path}/admin.json'));
      await s.load();
      await s.start(port: 0);
      expect(FrameMenus.clean(((s.accounts['lee'] as Map)['perms'] as Map)['frameMenus']), {'claude': ['projects', 'keys']});
    });

    test('잘못된 계정·프레임·메뉴는 거절하고 아무것도 바꾸지 않는다', () async {
      await expectLater(s.setFrameMenus('nobody', 'claude', []), throwsStateError);
      await expectLater(s.setFrameMenus('kim', 'ollama', []), throwsStateError);
      await expectLater(s.setFrameMenus('kim', 'claude', ['chat']), throwsStateError, reason: '채팅은 잠글 수 없는 메뉴라 목록에 없다');
      await expectLater(s.setFrameMenus('kim', 'claude', ['admin']), throwsStateError);
      expect(((s.accounts['kim'] as Map)['perms'] as Map)['frameMenus'], isNull);
    });

    test('원격 관리 API: 관리자 로그인 없이는 못 바꾸고, 사용자는 자기 메뉴를 스스로 못 푼다', () async {
      final secret = await s.setupAdmin('pw1234');
      final ut = jsonDecode((await post('/api/login', {'account': 'kim', 'password': 'pw1'})).body)['token'] as String;
      final body = {'account': 'kim', 'frame': 'free', 'menus': <String>[]};
      expect((await post('/admin/api/frame_menus', body)).statusCode, isNot(200));
      expect((await post('/admin/api/frame_menus', body, token: ut)).statusCode, isNot(200), reason: '사용자 토큰으로는 관리자 API를 못 씀');
      final at = jsonDecode((await post('/admin/api/login', {'password': 'pw1234', 'code': Totp.code(secret)})).body)['token'] as String;
      expect((await post('/admin/api/frame_menus', body, token: at)).statusCode, 200);
      expect(FrameMenus.clean(((s.accounts['kim'] as Map)['perms'] as Map)['frameMenus']), {'free': <String>[]});
      // 사용자가 원격 설정으로 덮어쓰려 해도 서버 권한이 기준이다.
      final me = jsonDecode((await http.get(Uri.parse('$base/api/me'), headers: {'authorization': 'Bearer $ut'})).body) as Map;
      expect(FrameMenus.clean((me['perms'] as Map)['frameMenus']), {'free': <String>[]});
    });
  });

  group('클라이언트 화면', () {
    Future<AppState> pump(WidgetTester t, Size size, Map<String, List<String>> menus, String frame) async {
      SharedPreferences.setMockInitialValues({});
      late AppState a;
      await t.runAsync(() async => a = await AppState.create());
      a.settings
        ..frameMenus = menus
        ..frameMain = frame;
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(RoyalBossApp(a));
      await t.pump(const Duration(milliseconds: 100));
      return a;
    }

    for (final size in [const Size(1280, 800), const Size(390, 780)]) {
      testWidgets('${size.width.toInt()}px: 열어 준 메뉴만 보이고, 프레임을 바꾸면 그 프레임 것으로 바뀐다', (t) async {
        final a = await pump(t, size, {'claude': ['usage'], 'free': ['projects', 'freeai']}, 'claude');
        Set<String> shown() => {
              for (final m in ['chat', 'projects', 'freeai', 'keys', 'usage', 'feedback', 'settings'])
                if (find.byKey(Key('nav.$m')).evaluate().isNotEmpty) m
            };
        expect(shown(), {'chat', 'usage', 'settings'});
        a.settings.frameMain = 'free';
        a.notifyListeners(); // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
        await t.pump(const Duration(milliseconds: 100));
        expect(shown(), {'chat', 'projects', 'freeai', 'settings'});
        a.settings.frameMain = 'gemini'; // 정하지 않은 프레임 = 전부
        a.notifyListeners(); // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
        await t.pump(const Duration(milliseconds: 100));
        expect(shown(), containsAll(['chat', 'projects', 'freeai', 'usage', 'feedback', 'settings']));
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('보고 있던 메뉴가 닫히면 채팅으로 돌아온다(빈 화면·오류 없음)', (t) async {
      final a = await pump(t, const Size(1280, 800), {}, 'claude');
      await t.tap(find.byKey(const Key('nav.projects')));
      await t.pump(const Duration(milliseconds: 100));
      a.settings.frameMenus = {'claude': <String>[]};
      a.notifyListeners(); // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('nav.projects')), findsNothing);
      expect(find.byKey(const Key('nav.chat')), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });

  group('관리자 화면', () {
    testWidgets('계정 카드에서 칩을 눌러 프레임별 메뉴를 닫고 다시 연다', (t) async {
      final tmp = Directory.systemTemp.createTempSync('rb_fmui');
      addTearDown(() => tmp.deleteSync(recursive: true));
      late AdminServer s;
      await t.runAsync(() async {
        s = AdminServer(File('${tmp.path}/admin.json'));
        await s.load();
        await s.createAccount('Kim', 'pw1');
      });
      t.view.physicalSize = const Size(1000, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: FrameMenusCard(s, 'kim')))));
      await t.tap(find.byKey(const Key('fm.kim')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      Map menus() => FrameMenus.clean(((s.accounts['kim'] as Map)['perms'] as Map)['frameMenus']);
      Future<void> tapChip(String f, String m) async {
        await t.runAsync(() async {
          await t.tap(find.byKey(Key('fm.kim.$f.$m')));
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await t.pump();
        await t.pump(const Duration(milliseconds: 200));
      }

      await tapChip('free', 'projects');
      expect(menus(), {'free': ['freeai', 'keys', 'usage', 'feedback']});
      await tapChip('free', 'keys');
      expect(menus()['free'], ['freeai', 'usage', 'feedback']);
      await tapChip('claude', 'feedback');
      expect(menus().keys, containsAll(['free', 'claude']));
      // 다시 다 켜면 그 프레임 제한이 사라진다.
      await tapChip('free', 'projects');
      await tapChip('free', 'keys');
      expect(menus().containsKey('free'), false);
      expect(t.takeException(), isNull);
    });
  });
}
