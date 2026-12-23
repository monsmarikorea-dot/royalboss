import 'dart:convert';
import 'dart:io';

/// 언리얼 엔진 게임 테스트의 바탕: 프로젝트 찾기 · 명령줄 만들기 · 결과 읽기.
///
/// 방법(리서치 12/23, 실제 엔진으로는 아직 미검증):
///  1) **프로젝트 찾기** — 켜져 있는 에디터의 실행 명령줄에 `.uproject` 경로가 들어 있다(프로세스 목록에서 읽는다).
///     꺼져 있으면 최근 연 프로젝트(`%LOCALAPPDATA%\UnrealEngine\<버전>\Saved\Config\WindowsEditor\EditorSettings.ini`)와
///     기본 폴더(`문서\Unreal Projects`)에서 찾는다.
///  2) **엔진 찾기** — 켜져 있는 에디터의 실행 파일 옆에 `UnrealEditor-Cmd.exe`가 있다. 꺼져 있으면
///     `C:\ProgramData\Epic\UnrealEngineLauncher\LauncherInstalled.dat`의 설치 위치와 `.uproject`의 EngineAssociation을 맞춘다.
///  3) **테스트 실행** — 에디터를 건드리지 않고 창 없는 별도 실행으로 자동화 테스트를 돌린다:
///     `UnrealEditor-Cmd.exe <프로젝트> -ExecCmds="Automation RunTests <이름>;Quit" -unattended -nopause -nullrhi -ReportExportPath=<폴더>`
///     결과는 `<폴더>\index.json`과 로그로 나온다. 테스트 목록은 `Automation List`.
///  4) (대안) 켜져 있는 에디터 안에서 직접 돌리려면 Remote Control API 플러그인(HTTP)이나 Python 원격 실행을 켜야 한다 —
///     사용자가 플러그인을 켜야 해서 기본 방법으로 쓰지 않는다.
class UnrealProject {
  UnrealProject(this.uproject, {this.running = false, this.editorCmd = '', this.engine = ''});

  /// `.uproject` 파일의 전체 경로.
  final String uproject;

  /// 지금 에디터에 열려 있는가.
  bool running;

  /// 이 프로젝트를 돌릴 `UnrealEditor-Cmd` 실행 파일(못 찾으면 빈 값).
  String editorCmd;

  /// 엔진 표시 이름(예: 5.4).
  String engine;

  String get name => uproject.split(RegExp(r'[\\/]')).last.replaceAll(RegExp(r'\.uproject$', caseSensitive: false), '');
  String get dir {
    final i = uproject.lastIndexOf(RegExp(r'[\\/]'));
    return i < 0 ? '.' : uproject.substring(0, i);
  }

  bool get runnable => editorCmd.isNotEmpty;
}

class UnrealTestCase {
  UnrealTestCase(this.name, this.passed, {this.messages = const [], this.seconds = 0});
  final String name;
  final bool passed;
  final List<String> messages;
  final double seconds;
}

class UnrealRunResult {
  UnrealRunResult({this.tests = const [], this.errors = const [], this.warnings = 0, this.crashed = false, this.exitCode = 0});
  final List<UnrealTestCase> tests;

  /// 로그에서 뽑은 오류 줄(중복 제거).
  final List<String> errors;
  final int warnings;
  final bool crashed;
  final int exitCode;
  int get passed => tests.where((t) => t.passed).length;
  int get failed => tests.length - passed;
}

typedef ProcRunner = Future<ProcessResult> Function(String exe, List<String> args, {Duration? timeout});

class Unreal {
  // ───── 읽기(순수 함수) ─────

  /// 프로세스 목록 출력(`실행파일|명령줄` 줄들)에서 열려 있는 프로젝트와 엔진 실행 파일을 뽑는다.
  static List<UnrealProject> parseRunning(String out) {
    final found = <String, UnrealProject>{};
    for (final line in const LineSplitter().convert(out)) {
      final i = line.indexOf('|');
      if (i <= 0) continue;
      final exe = line.substring(0, i).trim(), cmd = line.substring(i + 1);
      final m = RegExp(r'"([^"]+\.uproject)"|(\S+\.uproject)', caseSensitive: false).firstMatch(cmd);
      if (m == null) continue;
      final path = (m.group(1) ?? m.group(2))!;
      found.putIfAbsent(path.toLowerCase(), () => UnrealProject(path, running: true, editorCmd: cmdExeBeside(exe)));
    }
    return found.values.toList();
  }

  /// 에디터 실행 파일 옆의 명령줄용 실행 파일 경로.
  static String cmdExeBeside(String editorExe) {
    if (editorExe.isEmpty) return '';
    final i = editorExe.lastIndexOf(RegExp(r'[\\/]'));
    final dir = i < 0 ? '' : editorExe.substring(0, i + 1);
    final win = editorExe.toLowerCase().endsWith('.exe');
    final old = editorExe.toLowerCase().contains('ue4editor');
    return '$dir${old ? 'UE4Editor-Cmd' : 'UnrealEditor-Cmd'}${win ? '.exe' : ''}';
  }

  /// 에디터 설정 파일에서 최근 연 프로젝트 경로들.
  static List<String> parseRecent(String ini) {
    final out = <String>[];
    for (final m in RegExp(r'RecentlyOpenedProjectFiles=.*?([A-Za-z]:[^",)\r\n]+?\.uproject|/[^",)\r\n]+?\.uproject)', caseSensitive: false).allMatches(ini)) {
      final p = m.group(1)!.trim();
      if (!out.any((x) => x.toLowerCase() == p.toLowerCase())) out.add(p);
    }
    return out;
  }

  /// 런처 설치 목록(LauncherInstalled.dat)에서 엔진 버전 → 설치 위치.
  static Map<String, String> parseLauncherInstalled(String json) {
    final out = <String, String>{};
    try {
      for (final e in ((jsonDecode(json) as Map)['InstallationList'] as List? ?? const [])) {
        final app = '${(e as Map)['AppName'] ?? ''}', loc = '${e['InstallLocation'] ?? ''}';
        if (app.startsWith('UE_') && loc.isNotEmpty) out[app.substring(3)] = loc;
      }
    } catch (_) {}
    return out;
  }

  /// `.uproject` 내용에서 엔진 연결 값(예: "5.4").
  static String engineAssociation(String uprojectJson) {
    try {
      return '${(jsonDecode(uprojectJson) as Map)['EngineAssociation'] ?? ''}';
    } catch (_) {
      return '';
    }
  }

  /// `Automation List` 로그에서 테스트 이름들.
  static List<String> parseTestList(String log) {
    final out = <String>{};
    for (final line in const LineSplitter().convert(log)) {
      final m = RegExp(r'LogAutomationCommandLine:\s*(?:Display:\s*)?\t(.+)$').firstMatch(line);
      if (m != null) out.add(m.group(1)!.trim());
    }
    return out.toList();
  }

  /// 테스트 보고 파일(index.json) 읽기.
  static List<UnrealTestCase> parseReport(String indexJson) {
    final out = <UnrealTestCase>[];
    try {
      for (final t in ((jsonDecode(indexJson) as Map)['tests'] as List? ?? const [])) {
        final m = t as Map;
        final state = '${m['state'] ?? ''}'.toLowerCase();
        final msgs = <String>[
          for (final e in (m['entries'] as List? ?? const []))
            if (e is Map && e['event'] is Map && '${(e['event'] as Map)['type']}'.toLowerCase() != 'info') '${(e['event'] as Map)['message'] ?? ''}'.trim()
        ].where((s) => s.isNotEmpty).toList();
        out.add(UnrealTestCase('${m['fullTestPath'] ?? m['testDisplayName'] ?? '?'}', state == 'success',
            messages: msgs, seconds: (m['duration'] as num?)?.toDouble() ?? 0));
      }
    } catch (_) {}
    return out;
  }

  static final _errLine = RegExp(r'(Error:|Fatal error|Ensure condition failed|Assertion failed|Unhandled Exception|EXCEPTION_ACCESS_VIOLATION|appError called|LogOutputDevice: Error)', caseSensitive: false);
  static final _crash = RegExp(r'(Fatal error|Unhandled Exception|EXCEPTION_ACCESS_VIOLATION|Assertion failed)', caseSensitive: false);

  /// 실행 로그에서 오류·경고·충돌을 뽑는다.
  static UnrealRunResult parseLog(String log, {List<UnrealTestCase> tests = const [], int exitCode = 0}) {
    final errors = <String>[];
    var warnings = 0;
    var crashed = false;
    for (final raw in const LineSplitter().convert(log)) {
      // 줄 앞의 시간표시([2026.12.23-01.00.00:000][  0])를 떼어 같은 오류를 하나로 묶는다.
      final line = raw.replaceFirst(RegExp(r'^(\[[^\]]*\])+'), '').trim();
      if (line.contains('Warning:')) warnings++;
      if (_errLine.hasMatch(line)) {
        if (_crash.hasMatch(line)) crashed = true;
        final short = line.length > 300 ? '${line.substring(0, 300)}…' : line;
        if (!errors.contains(short) && errors.length < 200) errors.add(short);
      }
    }
    return UnrealRunResult(tests: tests, errors: errors, warnings: warnings, crashed: crashed, exitCode: exitCode);
  }

  /// 사용자가 적은 테스트 종목에 맞는 테스트 이름을 고른다(낱말이 이름에 들어 있는 것). 없으면 빈 목록.
  static List<String> pickTests(List<String> all, String item, {int max = 40}) {
    final words = item
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9가-힣_.]+'))
        .where((w) => w.length >= 2 && !const {'테스트', 'test', 'tests', '검사', '확인', '해줘', '해주세요', 'the', 'and'}.contains(w))
        .toList();
    if (words.isEmpty) return const [];
    final scored = <(int, String)>[];
    for (final t in all) {
      final low = t.toLowerCase();
      final n = words.where(low.contains).length;
      if (n > 0) scored.add((n, t));
    }
    scored.sort((a, b) => b.$1.compareTo(a.$1));
    return scored.take(max).map((e) => e.$2).toList();
  }

  // ───── 명령줄 ─────

  static List<String> listArgs(String uproject) =>
      [uproject, '-ExecCmds=Automation List;Quit', '-unattended', '-nopause', '-nosplash', '-nullrhi', '-stdout', '-FullStdOutLogOutput'];

  static List<String> runArgs(String uproject, List<String> tests, String reportDir) => [
        uproject,
        '-ExecCmds=Automation RunTests ${tests.join('+')};Quit',
        '-TestExit=Automation Test Queue Empty',
        '-ReportExportPath=$reportDir',
        '-unattended', '-nopause', '-nosplash', '-nullrhi', '-stdout', '-FullStdOutLogOutput',
      ];

  /// 테스트가 하나도 없을 때의 기본 점검: 창 없이 프로젝트를 띄웠다 닫으며 로그의 오류를 본다.
  static List<String> smokeArgs(String uproject) =>
      [uproject, '-ExecCmds=Quit', '-unattended', '-nopause', '-nosplash', '-nullrhi', '-stdout', '-FullStdOutLogOutput'];

  // ───── 찾기(기기에서 읽기만 한다) ─────

  static Future<ProcessResult> _run(String exe, List<String> args, {Duration? timeout}) =>
      Process.run(exe, args).timeout(timeout ?? const Duration(seconds: 20));

  /// 이 PC의 언리얼 프로젝트를 찾는다: 켜져 있는 에디터 → 최근 연 프로젝트 → 기본 폴더.
  static Future<List<UnrealProject>> find({ProcRunner? runner, Map<String, String>? env}) async {
    final e = env ?? Platform.environment;
    final run = runner ?? _run;
    final out = <String, UnrealProject>{};
    void add(UnrealProject p) {
      final k = p.uproject.toLowerCase().replaceAll('\\', '/');
      final cur = out[k];
      if (cur == null) {
        out[k] = p;
      } else {
        cur.running = cur.running || p.running;
        if (cur.editorCmd.isEmpty) cur.editorCmd = p.editorCmd;
      }
    }

    if (!Platform.isWindows && runner == null) return const [];
    // 1) 켜져 있는 에디터.
    try {
      final r = await run('powershell', [
        '-NoProfile', '-NonInteractive', '-Command',
        "Get-CimInstance Win32_Process | Where-Object { \$_.Name -like 'UnrealEditor*' -or \$_.Name -like 'UE4Editor*' } | ForEach-Object { \$_.ExecutablePath + '|' + \$_.CommandLine }"
      ]);
      parseRunning('${r.stdout}').forEach(add);
    } catch (_) {}
    // 2) 최근 연 프로젝트.
    try {
      final base = Directory('${e['LOCALAPPDATA'] ?? ''}${Platform.pathSeparator}UnrealEngine');
      if (base.existsSync()) {
        for (final d in base.listSync().whereType<Directory>()) {
          final f = File('${d.path}/Saved/Config/WindowsEditor/EditorSettings.ini');
          if (f.existsSync()) {
            for (final p in parseRecent(f.readAsStringSync())) {
              if (File(p).existsSync()) add(UnrealProject(p));
            }
          }
        }
      }
    } catch (_) {}
    // 3) 기본 폴더.
    try {
      final docs = Directory('${e['USERPROFILE'] ?? ''}${Platform.pathSeparator}Documents${Platform.pathSeparator}Unreal Projects');
      if (docs.existsSync()) {
        for (final d in docs.listSync().whereType<Directory>()) {
          for (final f in d.listSync().whereType<File>().where((f) => f.path.toLowerCase().endsWith('.uproject'))) {
            add(UnrealProject(f.path));
          }
        }
      }
    } catch (_) {}
    // 엔진 연결: 실행 파일을 아직 모르는 프로젝트는 런처 설치 목록에서 찾는다.
    Map<String, String> engines = {};
    try {
      final f = File('${e['PROGRAMDATA'] ?? r'C:\ProgramData'}\\Epic\\UnrealEngineLauncher\\LauncherInstalled.dat');
      if (f.existsSync()) engines = parseLauncherInstalled(f.readAsStringSync());
    } catch (_) {}
    for (final p in out.values) {
      try {
        p.engine = engineAssociation(File(p.uproject).readAsStringSync());
      } catch (_) {}
      if (p.editorCmd.isEmpty && engines.containsKey(p.engine)) {
        final exe = '${engines[p.engine]}\\Engine\\Binaries\\Win64\\UnrealEditor-Cmd.exe';
        if (File(exe).existsSync()) p.editorCmd = exe;
      }
    }
    final list = out.values.toList()..sort((a, b) => (b.running ? 1 : 0) - (a.running ? 1 : 0));
    return list;
  }
}
