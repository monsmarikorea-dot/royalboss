import 'dart:convert';
import 'dart:io';

/// v1.5.2 검사 단계와 승격 규칙.
/// - 검사 4단: 문법·타입 검사 → 테스트 → 다른 계열 모델 판정(지시서와 맞는지) → 실제 실행. 처음 실패에서 멈춘다.
/// - 무료 AI 재시도는 최대 [Escalation.freeTries]번(같은 지시 반복 금지), 그래도 안 되면 유료 코딩 AI로 승격.
///   승격 때는 긴 대화 대신 짧은 지시서(바뀐 파일, 오류 기록, 합격 기준)만 보낸다.
/// - 작업마다 따로 떼어 둔 폴더(git worktree)에서 일하고, 합격하면 원래 폴더에 차례로 합친다. 실패하면 버린다(원래 폴더는 그대로).
/// - 단계마다 진행을 저장해 끊겨도 어디까지 했는지 안다.

class CmdResult {
  const CmdResult(this.code, this.out);
  final int code;
  final String out;
  bool get ok => code == 0;
}

typedef CmdRunner = Future<CmdResult> Function(List<String> argv, String cwd);

/// 기본 실행기: 명령을 그 폴더에서 실행(윈도우는 셸을 거쳐 npm.cmd 같은 것도 찾는다). 15분 넘으면 실패.
Future<CmdResult> runCmd(List<String> argv, String cwd) async {
  try {
    final r = await Process.run(argv.first, argv.sublist(1), workingDirectory: cwd, runInShell: Platform.isWindows)
        .timeout(const Duration(minutes: 15));
    return CmdResult(r.exitCode, '${r.stdout}\n${r.stderr}'.trim());
  } catch (e) {
    return CmdResult(-1, '$e');
  }
}

class StageResult {
  const StageResult(this.stage, this.ok, {this.skipped = false, this.detail = ''});
  final String stage; // analyze | test | judge | run
  final bool ok;
  final bool skipped;
  final String detail;
}

class Checks {
  static const stages = ['analyze', 'test', 'judge', 'run'];

  /// 프로젝트에서 쓸 검사 명령을 찾는다. `.royalboss/checks.json`({"analyze":"…","test":"…","run":"…"})이 있으면 그것이 우선.
  /// 없으면 프로젝트 종류를 보고 흔한 명령을 고른다. 모르는 종류면 빈 표(판정 단계만 돈다).
  static Map<String, List<String>> detect(String dir) {
    final sep = Platform.pathSeparator;
    bool has(String f) => FileSystemEntity.typeSync('$dir$sep$f') != FileSystemEntityType.notFound;
    final out = <String, List<String>>{};
    if (has('pubspec.yaml')) {
      out['analyze'] = ['flutter', 'analyze', '--no-fatal-infos'];
      if (has('test')) out['test'] = ['flutter', 'test'];
    } else if (has('package.json')) {
      out['analyze'] = ['npm', 'run', 'lint', '--if-present'];
      out['test'] = ['npm', 'test', '--if-present'];
    } else if (has('Cargo.toml')) {
      out['analyze'] = ['cargo', 'check'];
      out['test'] = ['cargo', 'test'];
    } else if (has('go.mod')) {
      out['analyze'] = ['go', 'vet', './...'];
      out['test'] = ['go', 'test', './...'];
    } else if (has('pyproject.toml') || has('setup.py')) {
      if (has('tests')) out['test'] = ['python', '-m', 'pytest', '-q'];
    }
    try {
      final f = File('$dir$sep.royalboss${sep}checks.json');
      if (f.existsSync()) {
        final j = (jsonDecode(f.readAsStringSync()) as Map).cast<String, dynamic>();
        for (final k in ['analyze', 'test', 'run']) {
          final v = j[k];
          if (v is String && v.trim().isNotEmpty) out[k] = Platform.isWindows ? ['cmd', '/c', v] : ['sh', '-c', v];
          if (v == false || v == '') out.remove(k);
        }
      }
    } catch (_) {}
    return out;
  }

  /// 4단 검사. 처음 실패에서 멈춘다. [judge]가 null을 돌려주면(판정할 AI 없음·코드 보호) 그 단계는 건너뜀.
  static Future<List<StageResult>> run(String dir, Map<String, List<String>> checks,
      {CmdRunner cmd = runCmd, Future<bool?> Function()? judge, void Function(String stage)? onStage}) async {
    final out = <StageResult>[];
    for (final s in stages) {
      onStage?.call(s);
      if (s == 'judge') {
        final v = judge == null ? null : await judge();
        out.add(v == null ? const StageResult('judge', true, skipped: true) : StageResult('judge', v, detail: v ? '' : 'judge: FAIL'));
      } else if (checks[s] == null) {
        out.add(StageResult(s, true, skipped: true));
      } else {
        final r = await cmd(checks[s]!, dir);
        out.add(StageResult(s, r.ok, detail: r.ok ? '' : tail(r.out, 1500)));
      }
      if (!out.last.ok) break;
    }
    return out;
  }

  static String tail(String s, int max) => s.length <= max ? s : '…${s.substring(s.length - max)}';
}

/// 무료 먼저, 막히면 유료로 승격.
class Escalation {
  static const freeTries = 2;

  /// [attempt]번째(0부터) 시도를 무료로 할지. 무료 길이 없거나 처음부터 어려운·위험한 일이면 유료.
  static bool useFree({required int attempt, required bool hasFree, required bool hardFromStart}) =>
      hasFree && !hardFromStart && attempt < freeTries;

  /// 유료 코딩 AI에 보낼 짧은 지시서. 긴 대화를 다시 보내지 않는다.
  static String brief({required String task, required String changed, required String error, String acceptance = ''}) {
    String cut(String s, int n) => s.length <= n ? s : '${s.substring(0, n)}…';
    final ok = acceptance.isNotEmpty ? acceptance : '문법·타입 검사와 테스트가 모두 통과하고, 요청한 내용과 결과가 맞을 것';
    return '[작업 지시서]\n'
        '요청: ${cut(task, 1500)}\n\n'
        '지금까지 바뀐 파일:\n${changed.trim().isEmpty ? '(없음)' : cut(changed, 1200)}\n\n'
        '막힌 곳(오류 기록 끝부분):\n${Checks.tail(error, 1500)}\n\n'
        '합격 기준: $ok\n'
        '같은 방법을 되풀이하지 말고, 원인을 고친 뒤 검사를 직접 돌려 확인하세요.';
  }
}

/// 작업마다 따로 떼어 둔 폴더(git worktree). git 저장소가 아니면 쓰지 않는다(원래 폴더에서 작업).
class Worktree {
  Worktree(this.repo, this.path, this.branch);
  final String repo, path, branch;

  static List<String> _git(List<String> a) => ['git', '-c', 'user.name=ROYALBOSS', '-c', 'user.email=royalboss@localhost', ...a];

  static Future<Worktree?> create(String repo, String id, {CmdRunner cmd = runCmd}) async {
    final head = await cmd(_git(['rev-parse', '--verify', 'HEAD']), repo);
    if (!head.ok) return null; // git 저장소가 아니거나 커밋이 없음
    final sep = Platform.pathSeparator;
    final path = '$repo$sep.royalboss${sep}work$sep$id';
    final branch = 'royalboss/$id';
    final r = await cmd(_git(['worktree', 'add', '-b', branch, path, 'HEAD']), repo);
    if (!r.ok) return null;
    _ignore(repo);
    return Worktree(repo, path, branch);
  }

  /// .royalboss 폴더가 사용자 저장소의 변경 목록에 뜨지 않게 한다(사용자 .gitignore는 건드리지 않음).
  static void _ignore(String repo) {
    try {
      final f = File('$repo${Platform.pathSeparator}.git${Platform.pathSeparator}info${Platform.pathSeparator}exclude');
      if (!f.existsSync()) return;
      final s = f.readAsStringSync();
      if (!s.contains('.royalboss/work/')) f.writeAsStringSync('${s.endsWith('\n') || s.isEmpty ? s : '$s\n'}.royalboss/work/\n');
    } catch (_) {}
  }

  /// 바뀐 파일 목록(+ 내용 일부). 판정·지시서에 쓴다.
  Future<(String stat, String diff)> changes({CmdRunner cmd = runCmd}) async {
    await cmd(_git(['add', '-A']), path);
    final stat = await cmd(_git(['diff', '--cached', '--stat', 'HEAD']), path);
    final diff = await cmd(_git(['diff', '--cached', 'HEAD']), path);
    return (stat.out, diff.out);
  }

  /// 합격: 작업 폴더의 변경을 커밋하고 원래 폴더에 합친다. 충돌이면 합치기를 취소하고 false(작업 폴더는 남김).
  Future<bool> mergeBack(String message, {CmdRunner cmd = runCmd}) async {
    await cmd(_git(['add', '-A']), path);
    final staged = await cmd(_git(['diff', '--cached', '--quiet']), path);
    if (!staged.ok) {
      final c = await cmd(_git(['commit', '-m', message]), path);
      if (!c.ok) return false;
    }
    final m = await cmd(_git(['merge', '--no-edit', branch]), repo);
    if (!m.ok) {
      await cmd(_git(['merge', '--abort']), repo);
      return false;
    }
    await discard(cmd: cmd);
    return true;
  }

  /// 버리기(되돌리기): 작업 폴더와 가지를 지운다. 원래 폴더는 처음 그대로.
  Future<void> discard({CmdRunner cmd = runCmd}) async {
    await cmd(_git(['worktree', 'remove', '--force', path]), repo);
    await cmd(_git(['branch', '-D', branch]), repo);
  }
}

/// 단계마다 진행 저장(끊겨도 어디까지 했는지 남는다). 파일: <프로젝트>/.royalboss/jobs/<id>.json
class Checkpoint {
  static File _f(String dir, String id) {
    final sep = Platform.pathSeparator;
    return File('$dir$sep.royalboss${sep}jobs$sep$id.json');
  }

  static void save(String dir, String id, Map<String, dynamic> state) {
    try {
      final f = _f(dir, id)..parent.createSync(recursive: true);
      f.writeAsStringSync(jsonEncode({...state, 'at': DateTime.now().toIso8601String()}));
    } catch (_) {}
  }

  static Map<String, dynamic>? load(String dir, String id) {
    try {
      final f = _f(dir, id);
      return f.existsSync() ? (jsonDecode(f.readAsStringSync()) as Map).cast<String, dynamic>() : null;
    } catch (_) {
      return null;
    }
  }

  static void clear(String dir, String id) {
    try {
      final f = _f(dir, id);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }
}
