import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/app/verify.dart';
import 'package:royalboss/core/keys.dart';
import 'package:royalboss/hub/cli.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// v1.5.2 검사 4단·무료 재시도 2번·유료 승격·작업 폴더(worktree)·진행 저장.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  late String repo;
  Future<void> git(List<String> a, [String? cwd]) async {
    final r = await Process.run('git', ['-c', 'user.name=t', '-c', 'user.email=t@t', ...a], workingDirectory: cwd ?? repo);
    expect(r.exitCode, 0, reason: '${r.stderr}');
  }

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_verify');
    repo = '${tmp.path}/repo';
    Directory(repo).createSync();
    await git(['init', '-q', '-b', 'main']);
    File('$repo/a.txt').writeAsStringSync('one\n');
    await git(['add', '-A']);
    await git(['commit', '-qm', 'init']);
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  group('검사 4단', () {
    test('처음 실패에서 멈추고, 없는 단계는 건너뛴다', () async {
      final ran = <String>[];
      final r = await Checks.run(repo, {'analyze': ['a'], 'test': ['t'], 'run': ['r']}, cmd: (argv, cwd) async {
        ran.add(argv.first);
        return CmdResult(argv.first == 't' ? 1 : 0, 'boom');
      });
      expect(ran, ['a', 't']);
      expect(r.map((x) => x.stage), ['analyze', 'test']);
      expect(r.last.ok, isFalse);
      expect(r.last.detail, contains('boom'));
    });

    test('판정 AI가 FAIL이면 실패, 판정할 AI가 없으면 건너뜀', () async {
      ok(argv, cwd) async => const CmdResult(0, '');
      expect((await Checks.run(repo, {}, cmd: ok, judge: () async => false)).last.stage, 'judge');
      final skip = await Checks.run(repo, {}, cmd: ok, judge: () async => null);
      expect(skip.every((x) => x.ok && x.skipped), isTrue);
    });

    test('프로젝트 종류로 검사 명령을 찾고, checks.json이 우선한다', () {
      File('$repo/pubspec.yaml').writeAsStringSync('name: x');
      Directory('$repo/test').createSync();
      expect(Checks.detect(repo)['test'], ['flutter', 'test']);
      Directory('$repo/.royalboss').createSync();
      File('$repo/.royalboss/checks.json').writeAsStringSync('{"test":"make check","analyze":false}');
      final c = Checks.detect(repo);
      expect(c['test']!.last, 'make check');
      expect(c.containsKey('analyze'), isFalse);
    });
  });

  group('승격 규칙', () {
    test('무료는 2번까지, 처음부터 어렵거나 무료 길이 없으면 바로 유료', () {
      expect([for (var i = 0; i < 4; i++) Escalation.useFree(attempt: i, hasFree: true, hardFromStart: false)], [true, true, false, false]);
      expect(Escalation.useFree(attempt: 0, hasFree: true, hardFromStart: true), isFalse);
      expect(Escalation.useFree(attempt: 0, hasFree: false, hardFromStart: false), isFalse);
    });

    test('지시서는 짧게: 요청·바뀐 파일·오류 끝부분·합격 기준만', () {
      final b = Escalation.brief(task: '가' * 5000, changed: 'a.txt | 2 +-', error: '${'x' * 9000}LAST');
      expect(b.length, lessThan(4800));
      expect(b, contains('[작업 지시서]'));
      expect(b, contains('a.txt'));
      expect(b, contains('LAST'));
      expect(b, contains('합격 기준'));
    });
  });

  group('작업 폴더(worktree)', () {
    test('합격하면 원래 폴더에 합치고 작업 폴더·가지를 치운다', () async {
      final wt = (await Worktree.create(repo, 't1'))!;
      File('${wt.path}/b.txt').writeAsStringSync('new\n');
      final (stat, _) = await wt.changes();
      expect(stat, contains('b.txt'));
      expect(File('$repo/b.txt').existsSync(), isFalse, reason: '합치기 전엔 원래 폴더 그대로');
      expect(await wt.mergeBack('done'), isTrue);
      expect(File('$repo/b.txt').readAsStringSync(), 'new\n');
      expect(Directory(wt.path).existsSync(), isFalse);
      final br = await Process.run('git', ['branch', '--list', 'royalboss/*'], workingDirectory: repo);
      expect('${br.stdout}'.trim(), isEmpty);
      final st = await Process.run('git', ['status', '--porcelain'], workingDirectory: repo);
      expect('${st.stdout}'.trim(), isEmpty, reason: '.royalboss 작업 폴더가 변경 목록에 뜨지 않음');
    });

    test('버리면 원래 폴더는 처음 그대로', () async {
      final wt = (await Worktree.create(repo, 't2'))!;
      File('${wt.path}/a.txt').writeAsStringSync('broken\n');
      await wt.discard();
      expect(File('$repo/a.txt').readAsStringSync(), 'one\n');
      expect(Directory(wt.path).existsSync(), isFalse);
    });

    test('git 저장소가 아니면 작업 폴더를 만들지 않는다', () async {
      expect(await Worktree.create(tmp.path, 't3'), isNull);
    });

    test('진행 저장·읽기·지우기', () {
      Checkpoint.save(repo, 'j1', {'stage': 'test', 'attempt': 1});
      expect(Checkpoint.load(repo, 'j1')!['stage'], 'test');
      Checkpoint.clear(repo, 'j1');
      expect(Checkpoint.load(repo, 'j1'), isNull);
    });
  });

  group('프로젝트 작업 전체 흐름', () {
    late AppState a;
    late List<String> prompts;
    var testFailsUntil = 0;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      a = await AppState.create();
      await KeyStore.put('freellmapi', 'freellmapi-abcdefgh12');
      a.router.cliReady = (id) => id == 'claude';
      a.frame
        ..selectMain('claude')
        ..selectCompanion('freellmapi');
      File('$repo/pubspec.yaml').writeAsStringSync('name: x');
      File('$repo/test/a_test.dart')
        ..parent.createSync()
        ..writeAsStringSync('');
      await git(['add', '-A']);
      await git(['commit', '-qm', 'flutter']);
      prompts = [];
      var runs = 0;
      a.projectRunner = (p, prompt) async* {
        prompts.add(prompt);
        runs++;
        File('${p.path}/out$runs.txt').writeAsStringSync('work $runs\n');
        yield JobEvent('did $runs');
        yield JobEvent('done', kind: 'done');
      };
      // git은 진짜로, flutter 검사는 가짜로(테스트는 testFailsUntil번째 실행까지 실패)
      var testRuns = 0;
      a.verifyCmd = (argv, cwd) async {
        if (argv.first == 'git') return runCmd(argv, cwd);
        if (argv.contains('test')) {
          testRuns++;
          return CmdResult(testRuns <= testFailsUntil ? 1 : 0, 'Expected: 1 Actual: 2');
        }
        return const CmdResult(0, '');
      };
    });
    tearDown(() async => KeyStore.put('freellmapi', ''));

    test('무료로 2번 막히면 유료로 승격(짧은 지시서), 통과하면 원래 폴더에 합친다', () async {
      testFailsUntil = 2;
      final ev = <JobEvent>[];
      await a.runProject(Project('x', repo), '로그인 화면 문구 바꿔줘', sink: ev.add);
      expect(a.runOrders.length, 3);
      expect(a.runOrders[0], ['claude@free']);
      expect(a.runOrders[1], ['claude@free']);
      expect(a.runOrders[2], isNot(contains('claude@free')));
      expect(prompts[1], isNot(prompts[0]), reason: '같은 지시를 되풀이하지 않음');
      expect(prompts[2], startsWith('[작업 지시서]'));
      expect(File('$repo/out3.txt').existsSync(), isTrue, reason: '합격한 결과가 원래 폴더로');
      expect(ev.map((e) => e.text).join('\n'), contains('Expected: 1'));
    });

    test('끝까지 통과하지 못하면 바뀐 내용을 버리고 원래 폴더는 그대로', () async {
      testFailsUntil = 99;
      await a.runProject(Project('x', repo), '로그인 화면 문구 바꿔줘', sink: (_) {});
      expect(Directory(repo).listSync().where((f) => f.path.contains('out')), isEmpty);
      final br = await Process.run('git', ['branch', '--list', 'royalboss/*'], workingDirectory: repo);
      expect('${br.stdout}'.trim(), isEmpty);
    });

    test('위험한 일은 처음부터 유료 코딩 AI', () async {
      testFailsUntil = 0;
      await a.runProject(Project('x', repo), '운영 서버 DB 마이그레이션 해줘', sink: (_) {});
      expect(a.runOrders.first, isNot(contains('claude@free')));
    });

    test('유료 승격 하루 상한을 넘으면 승인 없이는 멈춘다', () async {
      testFailsUntil = 99;
      a.settings.paidEscalationsPerDay = 1;
      final day = DateTime.now().toIso8601String().substring(0, 10);
      await a.settings.setString('paidEscalations', '$day:1');
      a.policy.perms.clear();
      final ev = <JobEvent>[];
      // 관리 서버가 없으면 승인 요청은 곧바로 거절된다
      await a.runProject(Project('x', repo), '로그인 화면 문구 바꿔줘', sink: ev.add);
      expect(a.runOrders.length, 2, reason: '무료 2번 뒤 유료로 넘어가지 않음');
    });
  });
}
