// 언리얼 엔진 게임 테스트: 가짜 엔진(가짜 실행 결과)으로 코드 흐름을 확인한다.
// 실제 언리얼 엔진으로 돌려 보는 검증은 하지 않았다(사용자 지시로 건너뜀).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/app/unreal_session.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:royalboss/core/unreal.dart';
import 'package:royalboss/main.dart';
import 'package:royalboss/ui/unreal_test_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/net.dart';

const listLog = '''
[2026.12.23-01.00.00:000][  0]LogAutomationCommandLine: Display: Found 5 automation tests based on 'All'
[2026.12.23-01.00.00:001][  0]LogAutomationCommandLine: Display: \tProject.Functional Tests.Combat.Balance
[2026.12.23-01.00.00:002][  0]LogAutomationCommandLine: Display: \tProject.Functional Tests.Combat.Damage
[2026.12.23-01.00.00:003][  0]LogAutomationCommandLine: Display: \tProject.Functional Tests.Save.LoadGame
[2026.12.23-01.00.00:004][  0]LogAutomationCommandLine: Display: \tProject.Maps.Travel
[2026.12.23-01.00.00:005][  0]LogAutomationCommandLine: Display: \tSystem.Core.Math
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());
  tearDown(() => T.lang = 'ko');

  group('읽기', () {
    test('켜져 있는 에디터의 실행 정보에서 프로젝트와 엔진 실행 파일을 찾는다', () {
      const out = r'''
C:\Program Files\Epic Games\UE_5.4\Engine\Binaries\Win64\UnrealEditor.exe|"C:\Program Files\Epic Games\UE_5.4\Engine\Binaries\Win64\UnrealEditor.exe" "D:\Games\My Game\MyGame.uproject" -skipcompile
C:\UE\Engine\Binaries\Win64\UnrealEditor.exe|C:\UE\Engine\Binaries\Win64\UnrealEditor.exe D:/Proj/Shooter.uproject
C:\UE\Engine\Binaries\Win64\UnrealEditor.exe|C:\UE\Engine\Binaries\Win64\UnrealEditor.exe
|
''';
      final p = Unreal.parseRunning(out);
      expect(p.map((x) => x.name), ['MyGame', 'Shooter']);
      expect(p[0].uproject, r'D:\Games\My Game\MyGame.uproject');
      expect(p[0].editorCmd, r'C:\Program Files\Epic Games\UE_5.4\Engine\Binaries\Win64\UnrealEditor-Cmd.exe');
      expect(p.every((x) => x.running && x.runnable), true);
    });

    test('최근 연 프로젝트·런처 설치 목록·엔진 연결 값', () {
      const ini = '''
[/Script/UnrealEd.EditorSettings]
RecentlyOpenedProjectFiles=(ProjectName="D:/Proj/Shooter.uproject",LastOpenTime=2026.12.20-10.00.00)
RecentlyOpenedProjectFiles=(ProjectName="D:/Proj/Shooter.uproject",LastOpenTime=2026.12.21-10.00.00)
RecentlyOpenedProjectFiles=C:/Old/Racer.uproject
''';
      expect(Unreal.parseRecent(ini), ['D:/Proj/Shooter.uproject', 'C:/Old/Racer.uproject']);
      final eng = Unreal.parseLauncherInstalled(jsonEncode({
        'InstallationList': [
          {'AppName': 'UE_5.4', 'InstallLocation': r'C:\Epic\UE_5.4'},
          {'AppName': 'Fortnite', 'InstallLocation': r'C:\Epic\Fortnite'},
        ]
      }));
      expect(eng, {'5.4': r'C:\Epic\UE_5.4'});
      expect(Unreal.parseLauncherInstalled('broken'), isEmpty);
      expect(Unreal.engineAssociation('{"EngineAssociation":"5.4","Modules":[]}'), '5.4');
      expect(Unreal.engineAssociation('x'), '');
    });

    test('테스트 목록·결과 파일·로그', () {
      final all = Unreal.parseTestList(listLog);
      expect(all.length, 5);
      expect(Unreal.pickTests(all, '전투 밸런스 combat 테스트'), ['Project.Functional Tests.Combat.Balance', 'Project.Functional Tests.Combat.Damage']);
      expect(Unreal.pickTests(all, '저장 불러오기 save load').first, 'Project.Functional Tests.Save.LoadGame');
      expect(Unreal.pickTests(all, '날씨'), isEmpty);
      final tests = Unreal.parseReport(jsonEncode({
        'succeeded': 1, 'failed': 1,
        'tests': [
          {'fullTestPath': 'A.B', 'state': 'Success', 'duration': 1.5, 'entries': []},
          {'fullTestPath': 'A.C', 'state': 'Fail', 'entries': [{'event': {'type': 'Error', 'message': 'Expected 10 but was 7'}}, {'event': {'type': 'Info', 'message': 'x'}}]},
        ]
      }));
      expect(tests.map((t) => t.passed), [true, false]);
      expect(tests[1].messages, ['Expected 10 but was 7']);
      expect(Unreal.parseReport('nope'), isEmpty);
      final r = Unreal.parseLog('[t][ 1]LogTemp: Warning: slow\n[t][ 2]LogBlueprint: Error: null access\n[t][ 3]LogBlueprint: Error: null access\nFatal error: [File:x.cpp]\n', tests: tests);
      expect(r.warnings, 1);
      expect(r.errors.length, 2, reason: '시간표시만 다른 같은 오류는 하나로');
      expect(r.crashed, true);
      expect(Unreal.runArgs('p.uproject', ['A.B', 'A.C'], 'out').join(' '), allOf(contains('Automation RunTests A.B+A.C;Quit'), contains('-ReportExportPath=out'), contains('-nullrhi')));
    });
  });

  group('끝나는 시각 입력', () {
    final now = DateTime(2026, 12, 23, 10, 0);
    test('날짜를 안 적으면 오늘, 이미 지난 시각이면 내일', () {
      expect(UnrealSession.parseEnd('18:30', now), DateTime(2026, 12, 23, 18, 30));
      expect(UnrealSession.parseEnd('오후 6시 30분', now), DateTime(2026, 12, 23, 18, 30));
      expect(UnrealSession.parseEnd('1830', now), DateTime(2026, 12, 23, 18, 30));
      expect(UnrealSession.parseEnd('09:00', now), DateTime(2026, 12, 24, 9, 0));
      expect(UnrealSession.parseEnd('2026-12-25 09:00', now), DateTime(2026, 12, 25, 9, 0));
      expect(UnrealSession.parseEnd('12/24 9시', now), DateTime(2026, 12, 24, 9, 0));
      expect(UnrealSession.parseEnd('2시간', now), DateTime(2026, 12, 23, 12, 0));
      expect(UnrealSession.parseEnd('30분', now), DateTime(2026, 12, 23, 10, 30));
      expect(UnrealSession.parseEnd('1시간 30분', now), DateTime(2026, 12, 23, 11, 30));
    });
    test('알아볼 수 없는 값은 받지 않는다', () {
      for (final bad in ['', '내일쯤', '25:00', '12:99', '13/45 10:00']) {
        expect(UnrealSession.parseEnd(bad, now), isNull, reason: bad);
      }
    });
  });

  group('테스트 진행(가짜 엔진)', () {
    late DateTime clock;
    late List<List<String>> calls;
    late List<String> majorPrompts, freePrompts, secPrompts;
    late Directory tmp;
    var failDamage = true;

    UnrealSession make() {
      return UnrealSession(
        reportRoot: tmp.path,
        now: () => clock,
        sleep: (d) async => clock = clock.add(d),
        runProc: (exe, args, {timeout}) async {
          calls.add(args);
          clock = clock.add(const Duration(minutes: 4)); // 한 번 실행에 4분 걸린다고 친다
          final cmd = args.firstWhere((a) => a.startsWith('-ExecCmds='));
          if (cmd.contains('Automation List')) return ProcessResult(1, 0, listLog, '');
          if (cmd.contains('RunTests')) {
            final dir = args.firstWhere((a) => a.startsWith('-ReportExportPath=')).substring('-ReportExportPath='.length);
            final names = cmd.substring(cmd.indexOf('RunTests ') + 9, cmd.indexOf(';Quit')).split('+');
            failDamage = !failDamage; // Damage 테스트는 번갈아 실패(불안정)
            Directory(dir).createSync(recursive: true);
            File('$dir/index.json').writeAsStringSync(jsonEncode({
              'tests': [
                for (final n in names)
                  {
                    'fullTestPath': n,
                    'state': n.endsWith('LoadGame') || (n.endsWith('Damage') && failDamage) ? 'Fail' : 'Success',
                    'entries': n.endsWith('LoadGame') ? [{'event': {'type': 'Error', 'message': 'Save slot not found'}}] : [],
                  }
              ]
            }));
            return ProcessResult(1, 0, '[t][0]LogSave: Error: Save slot not found\n[t][1]LogTemp: Warning: w\n', '');
          }
          return ProcessResult(1, 0, 'LogInit: Display: ok\n', ''); // 기본 점검
        },
        askMajor: (p) async {
          majorPrompts.add(p);
          if (p.contains('목록에서')) return '없음';
          return p.contains('오류 항목') ? '검토: 저장 슬롯' : '정리된 결과';
        },
        askFree: (p) async {
          freePrompts.add(p);
          return '시장 조사 결과';
        },
        askSecurity: (p) async {
          secPrompts.add(p);
          return '보안 검토 결과';
        },
      )..project = UnrealProject(r'D:\Proj\Shooter.uproject', running: true, editorCmd: r'C:\UE\UnrealEditor-Cmd.exe');
    }

    setUp(() {
      clock = DateTime(2026, 12, 23, 10, 0);
      calls = [];
      majorPrompts = [];
      freePrompts = [];
      secPrompts = [];
      failDamage = true;
      tmp = Directory.systemTemp.createTempSync('rb_ue');
    });
    tearDown(() => tmp.deleteSync(recursive: true));

    test('정한 시각까지 종목을 돌아가며 반복하고, 목적별 결과와 오류·검토 칸을 만든다', () async {
      final s = make()
        ..addItem('전투 combat')
        ..addItem('저장 save')
        ..addItem('날씨 효과')
        ..crossCheck = true
        ..securityCheck = true
        ..endAt = DateTime(2026, 12, 23, 11, 0);
      await s.start();
      expect(s.state, 'done');
      expect(s.cycles, greaterThan(1), reason: '한 시간 동안 여러 바퀴');
      expect(clock.isBefore(DateTime(2026, 12, 23, 11, 10)), true, reason: '끝나는 시각을 크게 넘기지 않는다');
      final combat = s.results['전투 combat']!;
      expect(combat.tests.keys, containsAll(['Project.Functional Tests.Combat.Balance', 'Project.Functional Tests.Combat.Damage']));
      expect(combat.flaky, ['Project.Functional Tests.Combat.Damage'], reason: '통과와 실패를 오간 테스트를 따로 알려 준다');
      expect(s.results['저장 save']!.failed, 1);
      expect(s.results['날씨 효과']!.smokeOnly, true, reason: '맞는 테스트가 없으면 기본 점검');
      expect(s.errors.any((e) => e.contains('Save slot not found')), true);
      expect(s.warnings, greaterThan(0));
      expect(s.report, '정리된 결과');
      expect(s.risks, '검토: 저장 슬롯');
      expect(s.research, '시장 조사 결과');
      expect(s.security, '보안 검토 결과');
      // 역할: 리서치는 무료 AI, 정리·보안은 메이저.
      expect(freePrompts.single, contains('시장'));
      expect(secPrompts.single, contains('보안 위협'));
      expect(majorPrompts.where((p) => p.contains('실제 결과')).single, contains('통과'));
      final facts = s.factSheet();
      expect(facts, allOf(contains('■ 전투 combat'), contains('■ 저장 save'), contains('불안정'), contains('Save slot not found')));
    });

    test('테스트 중에 종목을 추가하고 시간을 연장할 수 있다', () async {
      final s = make()
        ..addItem('전투 combat')
        ..endAt = DateTime(2026, 12, 23, 10, 20);
      var added = false;
      final real = s.runProc;
      late UnrealSession s2;
      s2 = UnrealSession(
        reportRoot: tmp.path,
        now: s.now,
        sleep: s.sleep,
        askMajor: s.askMajor,
        askFree: s.askFree,
        askSecurity: s.askSecurity,
        runProc: (exe, args, {timeout}) async {
          final r = await real(exe, args, timeout: timeout);
          if (!added && args.any((a) => a.contains('RunTests'))) {
            added = true;
            // 첫 테스트가 도는 동안 사용자가 종목을 넣고 30분 연장한다.
            expect(s2.running, true);
            s2.addItem('맵 이동 travel');
            s2.extend(const Duration(minutes: 30));
            expect(s2.endAt, DateTime(2026, 12, 23, 10, 50));
          }
          return r;
        },
      )
        ..project = s.project
        ..addItem('전투 combat')
        ..endAt = DateTime(2026, 12, 23, 10, 20);
      await s2.start();
      expect(added, true);
      expect(clock.isAfter(DateTime(2026, 12, 23, 10, 40)), true, reason: '연장한 만큼 더 돈다');
      expect(s2.results.keys, containsAll(['전투 combat', '맵 이동 travel']));
      expect(s2.results['맵 이동 travel']!.tests.keys, ['Project.Maps.Travel']);
      expect(s2.crossCheck || s2.securityCheck, false);
      expect(s2.research, '');
      expect(s2.security, '', reason: '체크하지 않으면 보안 검토를 하지 않는다');
    });

    test('AI가 없어도 사실 요약으로 결과를 보여 주고, 엔진이 멈춰도 끝난다', () async {
      final s = UnrealSession(
        reportRoot: tmp.path,
        now: () => clock,
        sleep: (d) async => clock = clock.add(d),
        runProc: (exe, args, {timeout}) async {
          clock = clock.add(const Duration(minutes: 6));
          throw const ProcessException('UnrealEditor-Cmd.exe', [], '파일을 찾을 수 없습니다', 2);
        },
        askMajor: (p) async => throw 'AI 없음',
        askFree: (p) async => throw 'AI 없음',
        askSecurity: (p) async => throw 'AI 없음',
      )
        ..project = UnrealProject('x.uproject', editorCmd: 'missing.exe')
        ..addItem('전투')
        ..endAt = DateTime(2026, 12, 23, 10, 15);
      await s.start();
      expect(s.state, 'done');
      expect(s.report, contains('■ 전투'));
      expect(s.errors, isNotEmpty);
    });

    test('시작 조건: 프로젝트·엔진·종목·시각이 없으면 이유를 알려 준다', () {
      final s = make()..project = null;
      expect(s.blocker, contains('프로젝트'));
      s.project = UnrealProject('x.uproject');
      expect(s.blocker, contains('엔진'));
      s.project = UnrealProject('x.uproject', editorCmd: 'e');
      expect(s.blocker, contains('종목'));
      s.addItem('전투');
      expect(s.blocker, contains('시각'));
      s.endAt = clock.subtract(const Duration(minutes: 1));
      expect(s.blocker, contains('시각'));
      s.endAt = clock.add(const Duration(minutes: 10));
      expect(s.blocker, isNull);
    });
  });

  group('화면', () {
    for (final lang in ['ko', 'en', 'ja', 'zh', 'de']) {
      for (final size in [const Size(1280, 800), const Size(360, 640)]) {
        testWidgets('$lang ${size.width.toInt()}px: 상단 탭으로 들어가 한 페이지에 입력·방법 안내·개선 의견이 다 있다', (t) async {
          SharedPreferences.setMockInitialValues({});
          late AppState a;
          await t.runAsync(() async => a = await AppState.create());
          a.settings.lang = lang;
          T.lang = lang;
          t.view.physicalSize = size;
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          await t.pumpWidget(RoyalBossApp(a));
          await t.pump(const Duration(milliseconds: 100));
          expect(find.byKey(const Key('top.main')), findsOneWidget);
          await t.tap(find.byKey(const Key('top.unreal')));
          await t.pump(const Duration(milliseconds: 200));
          expect(find.byType(UnrealTestScreen), findsOneWidget);
          expect(find.byKey(const Key('ue.item')), findsOneWidget);
          await t.enterText(find.byKey(const Key('ue.item')), '전투 밸런스');
          await t.tap(find.byKey(const Key('ue.addItem')));
          await t.pump(const Duration(milliseconds: 100));
          expect(a.unreal.items, ['전투 밸런스']);
          await t.scrollUntilVisible(find.byKey(const Key('ue.start')), 200, scrollable: find.descendant(of: find.byKey(const Key('ue.page')), matching: find.byType(Scrollable)).first);
          expect(find.byKey(const Key('ue.cross')), findsOneWidget);
          expect(find.byKey(const Key('ue.security')), findsOneWidget);
          await t.tap(find.byKey(const Key('ue.start')));
          await t.pump(const Duration(milliseconds: 100));
          expect(a.unreal.state, 'idle', reason: '시각·프로젝트가 없으면 시작하지 않고 이유를 보여 준다');
          await t.scrollUntilVisible(find.byKey(const Key('ue.idea')), 300, scrollable: find.descendant(of: find.byKey(const Key('ue.page')), matching: find.byType(Scrollable)).first);
          expect(find.byKey(const Key('ue.sendIdea')), findsOneWidget);
          // 원래 화면으로 돌아오기.
          await t.tap(find.byKey(const Key('top.main')));
          await t.pump(const Duration(milliseconds: 100));
          expect(find.byType(UnrealTestScreen), findsNothing);
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('테스트 중 화면과 결과 화면(두 칸)이 넘치지 않는다', (t) async {
      SharedPreferences.setMockInitialValues({});
      late AppState a;
      await t.runAsync(() async => a = await AppState.create());
      for (final size in [const Size(1280, 800), const Size(360, 640)]) {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        a.unreal
          ..project = UnrealProject(r'D:\Proj\VeryLongProjectNameForLayoutChecking.uproject', running: true, editorCmd: 'e')
          ..items.clear()
          ..items.addAll(['전투 밸런스', '아주 긴 종목 이름 ' * 6])
          ..endAt = DateTime.now().add(const Duration(hours: 1, minutes: 5))
          ..state = 'running'
          ..phase = '1바퀴 · 전투 밸런스';
        await t.pumpWidget(MaterialApp(home: Scaffold(body: UnrealTestScreen(a))));
        await t.pump(const Duration(milliseconds: 100));
        expect(find.byKey(const Key('ue.running')), findsOneWidget);
        expect(find.byKey(const Key('ue.extend.30')), findsOneWidget);
        await t.tap(find.byKey(const Key('ue.extend.30')));
        await t.pump(const Duration(milliseconds: 100));
        expect(a.unreal.remaining.inMinutes, greaterThan(90));
        expect(t.takeException(), isNull, reason: '테스트 중 ${size.width}');
        a.unreal
          ..state = 'done'
          ..report = '■ 전투 밸런스\n  통과 3 · 실패 1\n' * 8
          ..risks = 'LogSave: Error: Save slot not found\n' * 10
          ..research = '시장 조사'
          ..security = '보안 검토';
        await t.pumpWidget(MaterialApp(home: Scaffold(body: UnrealTestScreen(a))));
        await t.pump(const Duration(milliseconds: 100));
        expect(find.byKey(const Key('ue.report')), findsOneWidget);
        expect(find.byKey(const Key('ue.risks')), findsOneWidget);
        expect(t.takeException(), isNull, reason: '결과 ${size.width}');
        a.unreal.state = 'idle';
      }
    });
  });
}
