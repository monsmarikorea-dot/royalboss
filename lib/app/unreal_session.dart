import 'dart:async';
import 'dart:io';

import '../core/i18n.dart';
import '../core/unreal.dart';

/// 한 종목(사용자가 적은 테스트 목적)의 누적 결과.
class UnrealItemResult {
  UnrealItemResult(this.item);
  final String item;
  int runs = 0;
  final Map<String, bool> tests = {}; // 테스트 이름 → 마지막 결과
  final Map<String, int> failCount = {};
  final List<String> notes = [];
  bool smokeOnly = false;
  int get passed => tests.values.where((v) => v).length;
  int get failed => tests.length - passed;

  /// 통과와 실패를 오간 테스트(불안정).
  List<String> get flaky => [
        for (final e in failCount.entries)
          if (e.value > 0 && e.value < runs) e.key
      ];
}

/// 언리얼 엔진 게임 테스트 한 번의 진행 상태(입력 → 테스트 중 → 결과).
///
/// 역할 나눔(사용자 지시): **무료 AI = 관련 리서치**, **메이저(Claude) = 판단·정리·보안 검토**.
/// 무료 AI로 가는 글은 라우터가 개인정보를 가린다.
class UnrealSession {
  UnrealSession({
    required this.runProc,
    required this.askMajor,
    required this.askFree,
    required this.askSecurity,
    this.onChange,
    DateTime Function()? now,
    Future<void> Function(Duration)? sleep,
    this.reportRoot,
  })  : now = now ?? DateTime.now,
        sleep = sleep ?? Future<void>.delayed;

  final ProcRunner runProc;
  final Future<String> Function(String prompt) askMajor;
  final Future<String> Function(String prompt) askFree;
  final Future<String> Function(String prompt) askSecurity;
  final void Function()? onChange;
  final DateTime Function() now;
  final Future<void> Function(Duration) sleep;
  final String? reportRoot;

  // 입력
  UnrealProject? project;
  final List<String> items = [];
  DateTime? endAt;
  bool crossCheck = false;
  bool securityCheck = false;

  // 진행
  String state = 'idle'; // idle | running | done
  String phase = '';
  int cycles = 0;
  DateTime? startedAt;
  final List<String> log = [];
  final Map<String, UnrealItemResult> results = {};
  final List<String> errors = []; // 테스트 도중 나온 오류
  int warnings = 0;
  bool crashed = false;
  bool _stop = false;
  List<String>? _allTests;

  // 결과
  String report = '';
  String risks = '';
  String research = '';
  String security = '';

  bool get running => state == 'running';
  Duration get remaining => endAt == null ? Duration.zero : endAt!.difference(now());

  void _say(String s) {
    log.add(s);
    if (log.length > 400) log.removeAt(0);
    onChange?.call();
  }

  /// "날짜 시간" 입력을 끝나는 시각으로 바꾼다. 날짜가 없으면 오늘, 이미 지난 시각이면 내일.
  /// 받는 모양: `18:30`, `1830`, `오후 6시 30분`, `2026-12-24 09:00`, `12/24 9시`, `30분`·`2시간`(지금부터).
  static DateTime? parseEnd(String input, DateTime now) {
    final t = input.trim();
    if (t.isEmpty) return null;
    final rel = RegExp(r'^(?:(\d+)\s*(?:시간|h|hours?))?\s*(?:(\d+)\s*(?:분|m|min(?:utes?)?))?$', caseSensitive: false).firstMatch(t);
    if (rel != null && (rel.group(1) != null || rel.group(2) != null)) {
      return now.add(Duration(hours: int.parse(rel.group(1) ?? '0'), minutes: int.parse(rel.group(2) ?? '0')));
    }
    int? y, mo, d;
    var rest = t;
    final full = RegExp(r'(\d{4})[-./년]\s*(\d{1,2})[-./월]\s*(\d{1,2})일?').firstMatch(t);
    final md = RegExp(r'(\d{1,2})[/월]\s*(\d{1,2})일?').firstMatch(t);
    if (full != null) {
      y = int.parse(full.group(1)!);
      mo = int.parse(full.group(2)!);
      d = int.parse(full.group(3)!);
      rest = t.replaceFirst(full.group(0)!, ' ');
    } else if (md != null) {
      y = now.year;
      mo = int.parse(md.group(1)!);
      d = int.parse(md.group(2)!);
      rest = t.replaceFirst(md.group(0)!, ' ');
    }
    final pm = RegExp(r'오후|pm', caseSensitive: false).hasMatch(rest);
    final am = RegExp(r'오전|am', caseSensitive: false).hasMatch(rest);
    int? h, mi;
    final hm = RegExp(r'(\d{1,2})\s*[:시]\s*(\d{1,2})?').firstMatch(rest);
    final compact = RegExp(r'(?<!\d)(\d{2})(\d{2})(?!\d)').firstMatch(rest);
    if (hm != null) {
      h = int.parse(hm.group(1)!);
      mi = int.parse(hm.group(2) ?? '0');
    } else if (compact != null) {
      h = int.parse(compact.group(1)!);
      mi = int.parse(compact.group(2)!);
    }
    if (h == null) return null;
    if (pm && h < 12) h += 12;
    if (am && h == 12) h = 0;
    if (h > 23 || mi! > 59) return null;
    if (mo != null && (mo < 1 || mo > 12 || d! < 1 || d > 31)) return null;
    var end = DateTime(y ?? now.year, mo ?? now.month, d ?? now.day, h, mi);
    if (y == null && !end.isAfter(now)) end = end.add(const Duration(days: 1)); // 날짜를 안 적었고 이미 지난 시각 → 내일
    return end;
  }

  void addItem(String text) {
    final t = text.trim();
    if (t.isEmpty || items.contains(t)) return;
    items.add(t);
    if (running) _say(T.s('종목 추가: {0}', [t]));
    onChange?.call();
  }

  void removeItem(String t) {
    if (running) return;
    items.remove(t);
    onChange?.call();
  }

  void extend(Duration d) {
    if (endAt == null) return;
    endAt = (endAt!.isBefore(now()) ? now() : endAt!).add(d);
    _say(T.s('시간 연장: {0}분', [d.inMinutes]));
  }

  void stop() {
    if (!running) return;
    _stop = true;
    _say(T.s('멈추는 중… 지금 돌고 있는 테스트가 끝나면 결과를 정리합니다'));
  }

  void reset() {
    if (running) return;
    state = 'idle';
    phase = '';
    cycles = 0;
    log.clear();
    results.clear();
    errors.clear();
    warnings = 0;
    crashed = false;
    report = risks = research = security = '';
    _allTests = null;
    onChange?.call();
  }

  /// 시작할 수 없는 이유(없으면 null).
  String? get blocker {
    if (project == null) return T.s('테스트할 언리얼 프로젝트를 골라 주세요');
    if (!project!.runnable) return T.s('이 프로젝트를 돌릴 언리얼 엔진 실행 파일을 찾지 못했습니다. 에디터를 켠 뒤 "프로젝트 찾기"를 다시 눌러 주세요');
    if (items.isEmpty) return T.s('테스트할 종목을 하나 이상 적어 주세요');
    if (endAt == null || !endAt!.isAfter(now())) return T.s('테스트를 끝낼 시각을 적어 주세요');
    return null;
  }

  Future<String> _safe(Future<String> Function(String) ask, String prompt) async {
    try {
      return (await ask(prompt).timeout(const Duration(minutes: 5))).trim();
    } catch (e) {
      _say(T.s('AI 응답 실패: {0}', ['$e'.split('\n').first]));
      return '';
    }
  }

  Future<UnrealRunResult> _exec(List<String> args, {String? reportDir}) async {
    final p = project!;
    try {
      final left = remaining + const Duration(minutes: 3);
      final r = await runProc(p.editorCmd, args, timeout: left > const Duration(minutes: 30) ? const Duration(minutes: 30) : left);
      var tests = <UnrealTestCase>[];
      if (reportDir != null) {
        final f = File('$reportDir${Platform.pathSeparator}index.json');
        if (f.existsSync()) tests = Unreal.parseReport(f.readAsStringSync());
      }
      return Unreal.parseLog('${r.stdout}\n${r.stderr}', tests: tests, exitCode: r.exitCode);
    } on TimeoutException {
      return UnrealRunResult(errors: [T.s('실행이 제한 시간 안에 끝나지 않았습니다(멈춤 의심)')], exitCode: -1);
    } catch (e) {
      return UnrealRunResult(errors: ['$e'.split('\n').first], exitCode: -1);
    }
  }

  void _absorb(UnrealRunResult r) {
    warnings += r.warnings;
    crashed = crashed || r.crashed;
    for (final e in r.errors) {
      if (!errors.contains(e) && errors.length < 300) errors.add(e);
    }
  }

  Future<void> start() async {
    final why = blocker;
    if (why != null) throw why;
    state = 'running';
    _stop = false;
    startedAt = now();
    final p = project!;
    _say(T.s('테스트 시작: {0} · 끝나는 시각 {1}', [p.name, _hm(endAt!)]));

    // 1) 이 프로젝트에 있는 자동화 테스트 목록.
    phase = T.s('테스트 목록 읽는 중');
    onChange?.call();
    try {
      final r = await runProc(p.editorCmd, Unreal.listArgs(p.uproject), timeout: const Duration(minutes: 15));
      final out = '${r.stdout}\n${r.stderr}';
      _allTests = Unreal.parseTestList(out);
      _absorb(Unreal.parseLog(out, exitCode: r.exitCode));
    } catch (e) {
      _allTests = const [];
      _say(T.s('테스트 목록을 읽지 못했습니다: {0}', ['$e'.split('\n').first]));
    }
    _say(T.s('자동화 테스트 {0}개를 찾았습니다', [_allTests!.length]));

    // 2) 크로스 체크: 무료 AI가 시장 조사·관련 자료를 함께 리서치한다(테스트와 나란히).
    Future<String>? researching;
    if (crossCheck) {
      researching = _safe(
          askFree,
          '언리얼 엔진 게임 테스트를 준비합니다. 아래 테스트 종목마다 (1) 비슷한 게임·시장에서 이 부분이 어떻게 평가되는지, '
          '(2) 이 종목에서 흔히 나오는 결함과 확인할 점, (3) 참고할 공개 자료를 한국어로 짧게 정리해 주세요.\n종목:\n- ${items.join('\n- ')}');
    }

    // 3) 끝나는 시각까지 종목을 돌아가며 반복한다(중간에 추가된 종목도 다음 바퀴에 들어간다).
    while (!_stop && now().isBefore(endAt!)) {
      cycles++;
      for (final item in List<String>.from(items)) {
        if (_stop || !now().isBefore(endAt!)) break;
        final res = results.putIfAbsent(item, () => UnrealItemResult(item));
        var picks = Unreal.pickTests(_allTests!, item);
        if (picks.isEmpty && _allTests!.isNotEmpty && res.runs == 0) {
          // 낱말로 못 찾으면 메이저 AI가 목록에서 고른다.
          final ans = await _safe(
              askMajor,
              '언리얼 자동화 테스트 목록에서 "$item" 목적에 맞는 테스트 이름만 한 줄에 하나씩 그대로 골라 주세요. 없으면 "없음".\n'
              '${_allTests!.take(400).join('\n')}');
          picks = [
            for (final l in ans.split('\n'))
              if (_allTests!.contains(l.trim())) l.trim()
          ];
          if (picks.isNotEmpty) res.notes.add(T.s('AI가 고른 테스트 {0}개', [picks.length]));
        } else if (picks.isEmpty && res.tests.isNotEmpty) {
          picks = res.tests.keys.toList();
        }
        phase = T.s('{0}바퀴 · {1}', [cycles, item]);
        onChange?.call();
        if (picks.isEmpty) {
          // 맞는 자동화 테스트가 없다 → 창 없이 띄웠다 닫는 기본 점검으로 오류만 본다.
          res.smokeOnly = true;
          final r = await _exec(Unreal.smokeArgs(p.uproject));
          _absorb(r);
          res.runs++;
          res.tests['기본 점검(실행·종료)'] = r.exitCode == 0 && !r.crashed;
          if (!(r.exitCode == 0 && !r.crashed)) res.failCount['기본 점검(실행·종료)'] = (res.failCount['기본 점검(실행·종료)'] ?? 0) + 1;
          _say(T.s('{0}: 맞는 자동화 테스트가 없어 기본 점검만 했습니다 (오류 {1}줄)', [item, r.errors.length]));
        } else {
          final dir = '${reportRoot ?? Directory.systemTemp.path}${Platform.pathSeparator}rb_unreal_${startedAt!.millisecondsSinceEpoch}_${cycles}_${items.indexOf(item)}';
          final r = await _exec(Unreal.runArgs(p.uproject, picks, dir), reportDir: dir);
          _absorb(r);
          res.runs++;
          if (r.tests.isEmpty) {
            res.notes.add(T.s('결과 파일을 읽지 못했습니다(종료 코드 {0})', [r.exitCode]));
          }
          for (final t in r.tests) {
            res.tests[t.name] = t.passed;
            if (!t.passed) {
              res.failCount[t.name] = (res.failCount[t.name] ?? 0) + 1;
              for (final m in t.messages.take(3)) {
                final line = '${t.name}: $m';
                if (!errors.contains(line) && errors.length < 300) errors.add(line);
              }
            }
          }
          _say(T.s('{0}: 통과 {1} · 실패 {2}', [item, r.passed, r.failed]));
          try {
            Directory(dir).deleteSync(recursive: true);
          } catch (_) {}
        }
      }
      if (!_stop && now().isBefore(endAt!)) await sleep(const Duration(seconds: 2));
    }

    // 4) 정리.
    phase = T.s('결과 정리 중');
    onChange?.call();
    if (researching != null) research = await researching;
    if (securityCheck) {
      security = await _safe(
          askSecurity,
          '언리얼 엔진 게임 클라이언트의 보안 위협을 검토해 주세요. 프로젝트: ${p.name}. 테스트 종목: ${items.join(', ')}.\n'
          '클라이언트 변조·메모리 조작·패킷 위조·치트·세이브 변조·결제 우회·서버 권한 검증 누락 관점에서, '
          '이 종목들과 관련해 확인해야 할 위협과 점검 방법을 우선순위대로 한국어로 정리해 주세요.\n'
          '테스트 중 나온 오류(참고):\n${errors.take(30).join('\n')}');
    }
    final facts = factSheet();
    report = await _safe(
        askMajor,
        '아래는 언리얼 엔진 게임 테스트의 실제 결과입니다. 사용자가 적은 종목(목적)마다 "무엇을 확인했고 결과가 어땠는지"를 '
        '읽기 쉽게 한국어로 정리해 주세요. 숫자는 그대로 쓰고, 없는 사실을 지어내지 마세요.\n\n$facts');
    if (report.isEmpty) report = facts; // AI가 없어도 결과는 보여 준다
    risks = await _safe(
        askMajor,
        '아래 테스트 결과를 보고 (1) 테스트 도중 나온 오류 항목, (2) 앞으로 오류가 날 수 있어 검토할 부분을 '
        '짧은 목록으로 한국어로 정리해 주세요. 근거가 된 오류 줄을 함께 적어 주세요.\n\n$facts');
    if (risks.isEmpty) risks = errors.isEmpty ? T.s('테스트 도중 기록된 오류가 없습니다.') : errors.take(50).join('\n');
    state = 'done';
    phase = '';
    _say(T.s('테스트 종료'));
  }

  static String _hm(DateTime d) =>
      '${d.month}/${d.day} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  /// AI 없이도 읽을 수 있는 사실 요약(리포트의 바탕).
  String factSheet() {
    final b = StringBuffer()
      ..writeln('${T.s('프로젝트')}: ${project?.name ?? '-'}')
      ..writeln('${T.s('진행')}: ${startedAt == null ? '-' : _hm(startedAt!)} ~ ${_hm(now())} · ${T.s('{0}바퀴', [cycles])}')
      ..writeln();
    for (final item in items) {
      final r = results[item];
      b.writeln('■ $item');
      if (r == null) {
        b.writeln('  ${T.s('시간이 끝나 실행하지 못했습니다')}');
        continue;
      }
      b.writeln('  ${T.s('실행 {0}회 · 테스트 {1}개 · 통과 {2} · 실패 {3}', [r.runs, r.tests.length, r.passed, r.failed])}');
      if (r.smokeOnly) b.writeln('  ${T.s('맞는 자동화 테스트가 없어 기본 점검(실행·종료)만 했습니다')}');
      for (final e in r.tests.entries.where((e) => !e.value).take(15)) {
        b.writeln('  ✗ ${e.key} (${T.s('실패 {0}회', [r.failCount[e.key] ?? 1])})');
      }
      if (r.flaky.isNotEmpty) b.writeln('  ${T.s('불안정(통과와 실패를 오감)')}: ${r.flaky.take(10).join(', ')}');
      for (final n in r.notes.toSet()) {
        b.writeln('  · $n');
      }
    }
    b
      ..writeln()
      ..writeln('${T.s('오류 줄')}: ${errors.length} · ${T.s('경고')}: $warnings${crashed ? ' · ${T.s('충돌 발생')}' : ''}');
    for (final e in errors.take(25)) {
      b.writeln('  - $e');
    }
    return b.toString();
  }
}
