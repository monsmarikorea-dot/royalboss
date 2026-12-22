import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../core/guard.dart';
import 'limits.dart';
import '../core/i18n.dart';

/// 연동하는 코딩 AI CLI 3종.
class CliTool {
  const CliTool(this.id, this.name, this.exe, this.npmPackage, this.loginArgs, this.aliases);
  final String id, name, exe, npmPackage;
  final List<String> loginArgs;
  final List<String> aliases;
}

const cliTools = <CliTool>[
  CliTool('claude', 'Claude Code', 'claude', '@anthropic-ai/claude-code', [], ['claude', '클로드', '클로우드', '클라우드', '크로드', '클롣', 'claude code', '클로드코드', '클로드 코드']),
  CliTool('gemini', 'Gemini CLI', 'gemini', '@google/gemini-cli', [], ['gemini', '제미나이', '제미니', 'gemini cli']),
  CliTool('codex', 'Codex CLI', 'codex', '@openai/codex', ['login'], ['codex', '코덱스', 'chatgpt', '챗gpt', '쳇gpt', 'gpt', 'openai']),
];

CliTool? cliByText(String text) {
  final t = text.toLowerCase();
  for (final c in cliTools) {
    if (c.aliases.any(t.contains)) return c;
  }
  return null;
}

class Project {
  Project(this.name, this.path, {List<String>? order, Map<String, String>? sessions})
      : order = order ?? ['claude', 'codex', 'gemini'],
        sessions = sessions ?? {};
  final String name, path;
  List<String> order; // 이 프로젝트에서 AI를 쓰는 순서
  Map<String, String> sessions; // CLI id → 마지막 세션 id
  String? activeCli;

  Map<String, dynamic> toJson() => {'name': name, 'path': path, 'order': order, 'sessions': sessions};
  static Project fromJson(Map<String, dynamic> j) => Project(j['name'] as String, j['path'] as String,
      order: (j['order'] as List?)?.cast<String>(), sessions: (j['sessions'] as Map?)?.cast<String, String>());
}

class JobEvent {
  JobEvent(this.text, {this.kind = 'out'});
  final String text;
  final String kind; // out | info | switch | done | error
}

/// CLI 설치·로그인·실행을 대신 해 준다. 사용자는 채팅으로 말만 하면 된다.
class CliManager {
  final Map<String, bool> installed = {};
  final Map<String, Map<String, dynamic>> claudeStatus = {};
  int running = 0;
  final Set<Process> _procs = {};
  bool _stopRequested = false;

  /// 실행 중인 프로젝트 작업을 모두 멈춘다 (원격 명령 stop_jobs, 채팅 "멈춰").
  int stopAll() {
    _stopRequested = true;
    final n = _procs.length;
    for (final p in _procs.toList()) {
      if (Platform.isWindows) {
        Process.run('taskkill', ['/PID', '${p.pid}', '/T', '/F']);
      } else {
        p.kill();
      }
    }
    return n;
  }

  Future<ProcessResult> _sh(String cmd) => Process.run(
      Platform.isWindows ? 'cmd' : 'bash', Platform.isWindows ? ['/c', cmd] : ['-lc', cmd],
      runInShell: false, stdoutEncoding: utf8, stderrEncoding: utf8);

  Future<bool> which(String exe) async {
    final r = await _sh(Platform.isWindows ? 'where $exe' : 'command -v $exe');
    return r.exitCode == 0;
  }

  Future<void> detect() async {
    for (final c in cliTools) {
      installed[c.id] = await which(c.exe);
    }
  }

  /// "XXX 연동해줘" 처리: Node.js → CLI 설치 → 로그인 창 → 상태 연결.
  Stream<String> connect(CliTool tool) async* {
    if (await which(tool.exe)) {
      yield T.s('{0}가 이미 설치되어 있습니다.', [tool.name]);
    } else {
      if (!await which('npm')) {
        yield T.s('Node.js를 설치합니다 (winget)…');
        final r = await _sh('winget install -e --id OpenJS.NodeJS.LTS --silent --accept-source-agreements --accept-package-agreements');
        if (r.exitCode != 0 && !await which('npm')) {
          yield T.s('Node.js 설치에 실패했습니다: {0}', [_tail(r.stderr)]);
          return;
        }
        yield T.s('Node.js 설치 완료. 새 경로를 적용합니다.');
      }
      yield T.s('{0} 설치 중… (npm {1})', [tool.name, tool.npmPackage]);
      final r = await _sh('npm install -g ${tool.npmPackage}');
      if (r.exitCode != 0) {
        yield T.s('설치 실패: {0}', [_tail(r.stderr)]);
        return;
      }
      yield T.s('{0} 설치 완료.', [tool.name]);
    }
    installed[tool.id] = true;
    yield T.s('로그인 창을 엽니다. 브라우저에서 본인 계정 승인만 눌러 주세요.');
    await openLogin(tool);
    if (tool.id == 'claude') {
      final ok = await installClaudeStatusHook();
      if (ok) yield T.s('Claude 사용량(5시간·7일) 감시를 켰습니다.');
    }
    yield T.s('{0} 연동 완료.', [tool.name]);
  }

  Future<void> openLogin(CliTool tool) async {
    final cmd = [tool.exe, ...tool.loginArgs].join(' ');
    if (Platform.isWindows) {
      await Process.start('cmd', ['/c', 'start', T.s('ROYALBOSS 로그인 - {0}', [tool.name]), 'cmd', '/k', cmd], mode: ProcessStartMode.detached);
    }
  }

  String get _statusFile {
    final base = Platform.environment['APPDATA'] ?? Directory.systemTemp.path;
    return '$base${Platform.pathSeparator}ROYALBOSS${Platform.pathSeparator}claude_status.json';
  }

  /// Claude Code 상태줄 데이터(5시간·7일 사용률)를 파일로 받는다. 기존 상태줄 설정이 있으면 건드리지 않는다.
  Future<bool> installClaudeStatusHook() async {
    try {
      final home = Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'] ?? '';
      final f = File('$home${Platform.pathSeparator}.claude${Platform.pathSeparator}settings.json');
      final j = f.existsSync() ? (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>) : <String, dynamic>{};
      if (j['statusLine'] != null) return false;
      await File(_statusFile).parent.create(recursive: true);
      final ps = "powershell -NoProfile -Command \"\$i=[Console]::In.ReadToEnd(); Set-Content -Path '$_statusFile' -Value \$i; Write-Output 'ROYALBOSS'\"";
      j['statusLine'] = {'type': 'command', 'command': ps};
      await f.parent.create(recursive: true);
      if (f.existsSync()) await f.copy('${f.path}.royalboss.bak');
      await f.writeAsString(const JsonEncoder.withIndent('  ').convert(j));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Claude Code 5시간·7일 사용률 중 큰 값 (모르면 null).
  double? claudeUsedPercent() {
    try {
      final f = File(_statusFile);
      if (!f.existsSync()) return null;
      final j = jsonDecode(f.readAsStringSync()) as Map;
      final rl = j['rate_limits'] as Map?;
      if (rl == null) return null;
      final a = (rl['five_hour']?['used_percentage'] as num?)?.toDouble() ?? 0;
      final b = (rl['seven_day']?['used_percentage'] as num?)?.toDouble() ?? 0;
      return a > b ? a : b;
    } catch (_) {
      return null;
    }
  }

  List<String> _args(String cli, Project p, String prompt, String permission) {
    final s = p.sessions[cli];
    switch (cli) {
      case 'claude':
        return ['claude', '-p', prompt, '--output-format', 'stream-json', '--verbose', '--permission-mode', permission,
          if (s != null) ...['--resume', s]];
      case 'gemini':
        return ['gemini', '-p', prompt, '-o', 'stream-json', '--approval-mode', permission == 'acceptEdits' ? 'auto_edit' : 'default',
          if (s != null) ...['--resume', 'latest']];
      default:
        return s != null
            ? ['codex', 'exec', 'resume', '--last', '--json', prompt]
            : ['codex', 'exec', '--json', '--sandbox', 'workspace-write', prompt];
    }
  }

  static final _exhausted = RegExp(
      r'usage_limit|rate_limit|rate limit|usage limit|quota|RESOURCE_EXHAUSTED|429|limit reached|out of credits|insufficient_quota|session limit',
      caseSensitive: false);

  /// 프로젝트에 명령을 보내고, 한도가 다가오거나 막히면 다음 CLI로 인계해 이어간다.
  Stream<JobEvent> run(Project p, String prompt, {String permission = 'acceptEdits', int switchAt = 90}) async* {
    if (!Guard.I.safeToRunSensitive) {
      yield JobEvent(T.s('보안: 디버거가 감지되어 실행을 멈췄습니다.'), kind: 'error');
      return;
    }
    running++;
    _stopRequested = false;
    try {
      final transcript = StringBuffer();
      var instruction = prompt;
      final order = p.order.where((c) => installed[c] ?? true).toList();
      for (var i = 0; i < order.length; i++) {
        final cli = order[i];
        if (cli == 'claude') {
          final used = claudeUsedPercent();
          if (used != null && used >= switchAt && i + 1 < order.length) {
            yield JobEvent(T.s('Claude 사용량 {0}% → {1}로 인계', [used.round(), order[i + 1]]), kind: 'switch');
            continue;
          }
        }
        p.activeCli = cli;
        yield JobEvent(T.s('{0} 실행', [cliTools.firstWhere((t) => t.id == cli).name]), kind: 'info');
        final args = _args(cli, p, instruction, permission);
        final proc = await Process.start(args.first, args.sublist(1), workingDirectory: p.path, runInShell: Platform.isWindows);
        JobLimits.instance.attach(proc.pid);
        _procs.add(proc);
        var hitLimit = false;
        final lines = StreamGroupLite.merge([
          proc.stdout.transform(utf8.decoder).transform(const LineSplitter()),
          proc.stderr.transform(utf8.decoder).transform(const LineSplitter()),
        ]);
        await for (final line in lines) {
          final shown = _readable(cli, line, p);
          if (shown != null && shown.isNotEmpty) {
            transcript.writeln(shown);
            yield JobEvent(shown);
          }
          if (_exhausted.hasMatch(line) && (line.contains('error') || line.contains('limit'))) hitLimit = true;
        }
        final code = await proc.exitCode;
        _procs.remove(proc);
        if (_stopRequested) {
          yield JobEvent(T.s('사용자가 작업을 멈췄습니다'), kind: 'error');
          return;
        }
        if (code == 0 && !hitLimit) {
          yield JobEvent(T.s('완료'), kind: 'done');
          return;
        }
        if (i + 1 < order.length) {
          final next = order[i + 1];
          yield JobEvent(T.s('{0} → {1}로 인계해 이어갑니다', [hitLimit ? T.s('한도 도달') : T.s('오류(코드 {0})', [code]), next]), kind: 'switch');
          final tail = transcript.toString();
          instruction = '[ROYALBOSS 인계] 다른 AI($cli)가 이 폴더에서 하던 작업을 이어받습니다.\n'
              '원래 목표: $prompt\n'
              '지금까지의 진행 기록(마지막 부분):\n${tail.length > 6000 ? tail.substring(tail.length - 6000) : tail}\n'
              '이미 끝난 일은 반복하지 말고, git status 등으로 현재 상태를 확인한 뒤 남은 일을 끝내세요.';
        } else {
          yield JobEvent(T.s('모든 AI가 실패했습니다 (코드 {0})', [code]), kind: 'error');
        }
      }
    } finally {
      running--;
    }
  }

  /// stream-json 줄에서 사람이 읽을 부분만 뽑고, 세션 id를 기억한다.
  String? _readable(String cli, String line, Project p) {
    if (!line.startsWith('{')) return line;
    try {
      final j = jsonDecode(line) as Map<String, dynamic>;
      final sid = j['session_id'] ?? j['sessionId'] ?? j['thread_id'];
      if (sid is String && sid.isNotEmpty) p.sessions[cli] = sid;
      final type = j['type'];
      if (type == 'assistant') {
        final content = (j['message']?['content'] as List?) ?? [];
        return content.map((c) {
          if (c['type'] == 'text') return c['text'];
          if (c['type'] == 'tool_use') return '· ${c['name']}';
          return '';
        }).where((s) => '$s'.isNotEmpty).join('\n');
      }
      if (type == 'result') return j['result'] is String ? T.s('결과: {0}', [j['result']]) : null;
      if (type == 'message' && j['role'] == 'assistant') return '${j['content'] ?? ''}';
      if (type == 'item.completed') return '${j['item']?['text'] ?? j['item']?['type'] ?? ''}';
      if (j['error'] != null) return T.s('오류: {0}', [j['error']]);
      return null;
    } catch (_) {
      return line;
    }
  }

  String _tail(Object? s) {
    final t = '$s'.trim();
    return t.length > 300 ? t.substring(t.length - 300) : t;
  }

  /// 흔한 위치에서 프로젝트 폴더를 찾는다 (.git, package.json, CLAUDE.md 등이 있는 폴더).
  Future<List<Directory>> scanProjects(List<String> roots) async {
    final home = Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'] ?? '';
    final all = <String>{
      ...roots,
      if (Platform.isWindows) ...[r'D:\PROJECT', r'C:\PROJECT', '$home\\Documents', '$home\\source\\repos', '$home\\Projects'],
      if (!Platform.isWindows) ...['$home/projects', '$home/work'],
    };
    final out = <Directory>[];
    for (final r in all) {
      final d = Directory(r);
      if (!d.existsSync()) continue;
      try {
        for (final e in d.listSync(followLinks: false).whereType<Directory>()) {
          final marks = ['.git', 'package.json', 'CLAUDE.md', 'GEMINI.md', 'AGENTS.md', '.claude', 'pubspec.yaml', 'pyproject.toml'];
          if (marks.any((m) => FileSystemEntity.typeSync('${e.path}${Platform.pathSeparator}$m') != FileSystemEntityType.notFound)) {
            out.add(e);
          }
        }
      } catch (_) {}
    }
    return out;
  }
}

/// 두 스트림을 하나로 합친다 (외부 패키지 없이).
class StreamGroupLite {
  static Stream<T> merge<T>(List<Stream<T>> streams) {
    final c = StreamController<T>();
    var open = streams.length;
    for (final s in streams) {
      s.listen(c.add, onError: c.addError, onDone: () {
        if (--open == 0) c.close();
      });
    }
    return c.stream;
  }
}
