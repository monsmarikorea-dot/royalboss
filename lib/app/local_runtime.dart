/// v1.5.3 로컬 AI 센터 실행부: 사양 읽기, Ollama 켜기·끄기·설치·모델 받기, 메모리 배분 적용, 메모리 감시.
///
/// - 사양 읽기·판단은 프로그램이 한다(토큰 0).
/// - ROYALBOSS를 켜면 로컬 AI 서버를 켜고(우선순위대로 모델을 올림), 끄면 모델을 내리고 서버도 끈다.
///   직접 켠 서버는 전용 JobObject에 묶어, ROYALBOSS가 갑자기 죽어도 윈도우가 함께 끝낸다.
/// - 메모리 배분은 Ollama 파생 모델(rb-<모델>)의 num_ctx·num_gpu로 걸어, 어떤 경로로 불러도 같은 배분이 된다.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:http/http.dart' as http;

import '../core/chat_memory.dart';
import '../core/errors.dart';
import '../core/i18n.dart';
import '../core/local_center.dart';
import '../core/settings.dart';
import '../hub/cli.dart' show procText;
import '../hub/limits.dart';

typedef RunCmd = Future<ProcessResult> Function(String exe, List<String> args);

class LocalRuntime {
  LocalRuntime(this.settings, {http.Client? client, this.host = '127.0.0.1', this.port = 11434, RunCmd? run, this.memProbe})
      : _client = client ?? http.Client(),
        _run = run ?? ((e, a) => Process.run(e, a, stdoutEncoding: procText, stderrEncoding: procText));

  final Settings settings;
  final http.Client _client;
  final RunCmd _run;
  final String host;
  final int port;

  /// 테스트 주입점: (전체GB, 남은GB)
  final (double, double) Function()? memProbe;

  PcSpec? spec;
  List<Allocation> plan = const [];
  Process? _server; // 우리가 켠 Ollama
  Timer? _guardTimer;
  final _guard = PressureGuard();
  int _restarts = 0;
  DateTime _restartWindow = DateTime.now();
  bool _closed = false;

  /// 사용자에게 보일 알림(메모리 때문에 내렸다 등)
  void Function(String msg)? onNotice;

  String get _base => 'http://$host:$port';
  static String rbName(String model) => 'rb-${model.replaceAll('/', '-')}';
  static bool supported() => Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  // ───── 사양 ─────
  Future<PcSpec> readSpec() async {
    final (total, free) = memory();
    var vram = 0.0, vfree = -1.0;
    var gpu = '';
    try {
      final r = await _run('nvidia-smi', ['--query-gpu=name,memory.total,memory.free', '--format=csv,noheader,nounits']);
      if (r.exitCode == 0) {
        final p = '${r.stdout}'.trim().split('\n').first.split(',').map((e) => e.trim()).toList();
        if (p.length >= 3) {
          gpu = p[0];
          vram = (double.tryParse(p[1]) ?? 0) / 1024;
          vfree = (double.tryParse(p[2]) ?? 0) / 1024;
        }
      }
    } catch (_) {}
    if (vram == 0 && Platform.isWindows) {
      try {
        final r = await _run('powershell', [
          '-NoProfile', '-Command',
          r"Get-ItemProperty 'HKLM:\SYSTEM\ControlSet001\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*' -ErrorAction SilentlyContinue | "
              r"Where-Object { $_.'HardwareInformation.qwMemorySize' } | Select-Object -First 1 DriverDesc,'HardwareInformation.qwMemorySize' | ConvertTo-Json -Compress"
        ]);
        final j = jsonDecode('${r.stdout}'.trim()) as Map;
        gpu = '${j['DriverDesc'] ?? ''}';
        vram = ((j['HardwareInformation.qwMemorySize'] as num?) ?? 0) / (1024 * 1024 * 1024);
      } catch (_) {}
    }
    if (vram < 1) vram = 0; // 내장 그래픽의 작은 전용 메모리는 없음으로 본다
    spec = PcSpec(ramGb: _r(total), vramGb: _r(vram), freeRamGb: _r(free), freeVramGb: vfree < 0 ? -1 : _r(vfree), gpu: gpu);
    return spec!;
  }

  /// (전체GB, 남은GB). 윈도우는 GlobalMemoryStatusEx(프로세스 띄우지 않음), 리눅스는 /proc/meminfo.
  (double, double) memory() {
    if (memProbe != null) return memProbe!();
    try {
      if (Platform.isWindows) {
        final k = DynamicLibrary.open('kernel32.dll');
        final f = k.lookupFunction<Int32 Function(Pointer<Uint8>), int Function(Pointer<Uint8>)>('GlobalMemoryStatusEx');
        final buf = calloc<Uint8>(64);
        try {
          buf.cast<Uint32>().value = 64;
          if (f(buf) == 0) return (0, 0);
          final total = (buf + 8).cast<Uint64>().value, avail = (buf + 16).cast<Uint64>().value;
          return (total / 1073741824, avail / 1073741824);
        } finally {
          calloc.free(buf);
        }
      }
      if (Platform.isLinux) {
        final m = File('/proc/meminfo').readAsStringSync();
        double kb(String k) => (double.tryParse(RegExp('$k:\\s+(\\d+)').firstMatch(m)?.group(1) ?? '') ?? 0) / 1048576;
        return (kb('MemTotal'), kb('MemAvailable'));
      }
    } catch (_) {}
    return (0, 0);
  }

  // ───── Ollama ─────
  Future<bool> up() async {
    try {
      final r = await _client.get(Uri.parse('$_base/api/version')).timeout(const Duration(seconds: 2));
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<String>> installed() async {
    try {
      final r = await _client.get(Uri.parse('$_base/api/tags')).timeout(const Duration(seconds: 3));
      final j = jsonDecode(r.body) as Map;
      return [for (final m in (j['models'] as List? ?? const [])) '${(m as Map)['name']}'];
    } catch (_) {
      return const [];
    }
  }

  /// 지금 메모리에 올라 있는 모델 → 우선순위(파생 이름 rb-는 원래 이름으로).
  Future<Map<String, int>> loaded() async {
    try {
      final r = await _client.get(Uri.parse('$_base/api/ps')).timeout(const Duration(seconds: 3));
      final j = jsonDecode(r.body) as Map;
      final out = <String, int>{};
      for (final m in (j['models'] as List? ?? const [])) {
        final name = '${(m as Map)['name']}';
        out[name] = priorityOf(name.startsWith('rb-') ? name.substring(3) : name);
      }
      return out;
    } catch (_) {
      return const {};
    }
  }

  int priorityOf(String model) {
    final i = settings.localPriority.indexOf(model);
    return i < 0 ? 99 : i + 1;
  }

  /// 메모리를 받을 로컬 AI 목록: 사용자가 정한 순서 → 요약 모델. 최대 2개(사용자 요구: 하나 또는 둘).
  List<LocalSlot> slots(List<String> inst) {
    final names = <String>[...settings.localPriority];
    final sm = summaryModelFor(inst);
    if (sm != null && !names.contains(sm)) names.add(sm);
    return [
      for (final (i, n) in names.where((n) => inst.contains(n)).take(2).indexed) LocalSlot(n, i + 1),
    ];
  }

  /// 요약에 쓸 모델: 사용자가 고른 것(설치돼 있으면) → 설치된 추천 모델.
  String? summaryModelFor(List<String> inst) {
    final pick = settings.summaryModel;
    if (pick.isNotEmpty && inst.contains(pick)) return pick;
    final s = spec;
    return s == null ? null : LocalCenter.pickInstalled(inst.where((m) => !m.startsWith('rb-')).toList(), s);
  }

  Future<int> _layers(String model) async {
    try {
      final r = await _client
          .post(Uri.parse('$_base/api/show'), body: jsonEncode({'model': model}))
          .timeout(const Duration(seconds: 5));
      final info = (jsonDecode(r.body) as Map)['model_info'] as Map? ?? const {};
      for (final e in info.entries) {
        if ('${e.key}'.endsWith('.block_count')) return (e.value as num).toInt();
      }
    } catch (_) {}
    return 0;
  }

  /// 배분 계획을 세우고 Ollama 파생 모델(rb-…)에 건다. 늘 올려 둘 모델은 우선순위대로 미리 올린다.
  Future<List<Allocation>> applyPlan() async {
    final s = spec ?? await readSpec();
    final inst = await installed();
    plan = MemoryPlanner.plan(s, slots(inst),
        maxRamPercent: settings.localMaxRamPercent, maxVramPercent: settings.localMaxVramPercent);
    for (final a in plan) {
      if (a.reason == 'too_big') continue;
      final ng = MemoryPlanner.numGpu(a.gpuFraction, a.gpuFraction > 0.02 && a.gpuFraction < 0.98 ? await _layers(a.model) : 0);
      final params = <String, dynamic>{'num_ctx': a.ctx, 'num_gpu': ?ng};
      try {
        await _client
            .post(Uri.parse('$_base/api/create'),
                body: jsonEncode({'model': rbName(a.model), 'from': a.model, 'parameters': params, 'stream': false}))
            .timeout(const Duration(seconds: 60));
      } catch (e) {
        ErrorLog.add('로컬 AI 배분 적용 실패 ${a.model}: $e');
      }
    }
    for (final a in plan.where((a) => a.resident)) {
      await _keep(rbName(a.model), -1);
    }
    return plan;
  }

  Future<void> _keep(String model, int keepAlive) async {
    try {
      await _client
          .post(Uri.parse('$_base/api/generate'), body: jsonEncode({'model': model, 'keep_alive': keepAlive}))
          .timeout(Duration(seconds: keepAlive == 0 ? 10 : 120));
    } catch (_) {}
  }

  /// 이미 깔린 Ollama를 먼저 찾는다: 사용자가 지정한 경로 → PATH → 기본 설치 위치 → 드라이브마다 흔한 폴더.
  String? _ollamaExe() {
    final exe = Platform.isWindows ? 'ollama.exe' : 'ollama';
    final sep = Platform.pathSeparator;
    final cands = <String>[
      settings.getString('local.ollamaExe') ?? '',
      for (final d in (Platform.environment['PATH'] ?? '').split(Platform.isWindows ? ';' : ':'))
        if (d.trim().isNotEmpty) '${d.trim()}$sep$exe',
      if (Platform.isWindows) '${Platform.environment['LOCALAPPDATA'] ?? ''}\\Programs\\Ollama\\ollama.exe',
      if (Platform.isWindows) r'C:\Program Files\Ollama\ollama.exe',
      if (Platform.isWindows)
        for (final dr in _drives())
          for (final sub in const [r'Ollama', r'AI-Models\ollama', r'AI-Models\Ollama', r'AI\Ollama', r'Program Files\Ollama', r'Programs\Ollama'])
            '$dr\\$sub\\ollama.exe',
      if (!Platform.isWindows) '/usr/local/bin/ollama',
      if (!Platform.isWindows) '/usr/bin/ollama',
    ];
    for (final c in cands) {
      if (c.isEmpty) continue;
      try {
        if (File(c).existsSync()) return c;
      } catch (_) {}
    }
    return null;
  }

  static List<String> _drives() => [
        for (final l in 'CDEFGH'.split(''))
          if (_exists('$l:\\')) '$l:'
      ];

  static bool _exists(String d) {
    try {
      return Directory(d).existsSync();
    } catch (_) {
      return false;
    }
  }

  /// Ollama 말고 이미 깔린 다른 로컬 AI 프로그램(있으면 새로 깔지 않는다). 이름만 돌려준다.
  List<String> otherRuntimes() {
    if (!Platform.isWindows) return const [];
    final la = Platform.environment['LOCALAPPDATA'] ?? '', home = Platform.environment['USERPROFILE'] ?? '';
    final pf = Platform.environment['ProgramFiles'] ?? r'C:\Program Files';
    bool f(String p) {
      try {
        return File(p).existsSync() || Directory(p).existsSync();
      } catch (_) {
        return false;
      }
    }

    return [
      if (f('$la\\Programs\\LM Studio\\LM Studio.exe') || f('$pf\\LM Studio\\LM Studio.exe') || f('$home\\.lmstudio\\models')) 'LM Studio',
      if (f('$la\\Programs\\Jan\\Jan.exe') || f('$la\\Programs\\jan\\Jan.exe')) 'Jan',
      if (f('$la\\Programs\\GPT4All') || f('$home\\gpt4all')) 'GPT4All',
    ];
  }

  /// 이미 받아 둔 모델 폴더를 찾는다(OLLAMA_MODELS → 지정 경로 → 기본 → 드라이브마다 흔한 폴더).
  /// 모델 수(manifests 아래 파일 수)가 가장 많은 곳을 고른다. 없으면 null(Ollama 기본값 사용).
  String? findModelsDir() {
    final sep = Platform.pathSeparator;
    final home = Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'] ?? '';
    final cands = <String>{
      Platform.environment['OLLAMA_MODELS'] ?? '',
      settings.getString('local.modelsDir') ?? '',
      if (home.isNotEmpty) '$home$sep.ollama${sep}models',
      if (Platform.isWindows)
        for (final dr in _drives())
          for (final sub in const [r'AI-Models\ollama', r'AI-Models\ollama\models', r'AI-Models\Ollama\models', r'Ollama\models', r'ollama\models', r'AI\ollama\models', r'models\ollama'])
            '$dr\\$sub',
    }..remove('');
    String? best;
    var bestN = 0;
    for (final d in cands) {
      final n = _countManifests('$d${sep}manifests');
      if (n > bestN) {
        best = d;
        bestN = n;
      }
    }
    return best;
  }

  static int _countManifests(String dir) {
    try {
      final d = Directory(dir);
      if (!d.existsSync()) return 0;
      return d.listSync(recursive: true, followLinks: false).whereType<File>().length;
    } catch (_) {
      return 0;
    }
  }

  bool get installedOllama => _ollamaExe() != null;

  /// ROYALBOSS 시작 때: 서버 켜기 → 사양 읽기 → 배분 적용 → 감시 시작.
  Future<String> startAll() async {
    if (!supported() || !settings.localWithApp || _closed) return '';
    await readSpec();
    if (!await up()) {
      // 다른 로컬 AI 프로그램이 이미 돌고 있으면 하나 더 켜지 않는다(하드웨어 보호).
      final busy = await otherRunning();
      if (busy.isNotEmpty) {
        lastBlocked = T.s('{0}이(가) 이미 실행 중이라 로컬 AI를 하나 더 켜지 않았어요. 그 프로그램을 끄면 ROYALBOSS가 켭니다', [busy.join(', ')]);
        ErrorLog.add(lastBlocked!);
        return 'other_running';
      }
      final exe = _ollamaExe();
      if (exe == null) return 'no_ollama';
      try {
        // 한 번에 올려 둘 모델 수는 사양으로 제한(고사양만 2, 그 밖 1).
        final residentGuess =
            (settings.localPriority.isEmpty ? 1 : settings.localPriority.length).clamp(1, LocalCenter.maxResident(spec!));
        _server = await Process.start(exe, ['serve'], environment: {
          'OLLAMA_MAX_LOADED_MODELS': '$residentGuess',
          'OLLAMA_NUM_PARALLEL': '1', // 동시 요청마다 문맥 메모리가 늘어나는 것 막기
          'OLLAMA_KEEP_ALIVE': '5m',
          'OLLAMA_HOST': '$host:$port',
          // 이미 받아 둔 모델이 다른 폴더(예: D:\\AI-Models\\ollama)에 있으면 그곳을 쓴다(다시 받지 않게).
          if (Platform.environment['OLLAMA_MODELS'] == null && findModelsDir() != null) 'OLLAMA_MODELS': findModelsDir()!,
        });
        // 출력은 버린다(쌓이면 메모리 누수)
        _server!.stdout.drain<void>();
        _server!.stderr.drain<void>();
        if (Platform.isWindows) {
          JobLimits.local.configure(cpuPercent: 0, memGb: MemoryPlanner.hardCapGb(spec!, settings.localMaxRamPercent));
          JobLimits.local.attach(_server!.pid);
        }
      } catch (e) {
        ErrorLog.add('로컬 AI 서버 시작 실패: $e');
        return 'start_failed';
      }
      for (var i = 0; i < 30 && !await up(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
    await applyPlan();
    startGuard();
    return 'ok';
  }

  /// ROYALBOSS 종료 때: 모든 모델 내리기 → 서버 끄기(직접 켠 것 + 트레이 앱까지).
  Future<void> stopAll({bool killServer = true}) async {
    _guardTimer?.cancel();
    _guardTimer = null;
    for (final m in (await loaded()).keys) {
      await _keep(m, 0);
    }
    if (!killServer) return;
    try {
      _server?.kill();
    } catch (_) {}
    _server = null;
    if (Platform.isWindows) {
      for (final im in ['ollama app.exe', 'ollama.exe']) {
        try {
          await _run('taskkill', ['/F', '/IM', im]);
        } catch (_) {}
      }
    }
  }

  // ───── 메모리 감시 ─────
  void startGuard({Duration every = const Duration(seconds: 30)}) {
    _guardTimer?.cancel();
    _guardTimer = Timer.periodic(every, (_) => unawaited(guardTick()));
  }

  /// 한 번 감시: 메모리 압박이면 뒤 순서부터 내리고, 직접 켠 서버가 죽었으면 다시 켠다(1시간 3번까지).
  Future<PressureDecision> guardTick() async {
    if (_closed) return const PressureDecision(PressureAction.none);
    if (_server != null && !await up()) {
      if (DateTime.now().difference(_restartWindow) > const Duration(hours: 1)) {
        _restarts = 0;
        _restartWindow = DateTime.now();
      }
      if (_restarts < 3) {
        _restarts++;
        _server = null;
        onNotice?.call('local_restart');
        unawaited(startAll());
      }
      return const PressureDecision(PressureAction.none, [], 'restart');
    }
    final (total, free) = memory();
    if (total <= 0) return const PressureDecision(PressureAction.none);
    final d = _guard.decide(totalRam: total, freeRam: free, loaded: await loaded());
    switch (d.action) {
      case PressureAction.none:
        break;
      case PressureAction.unloadLowest:
      case PressureAction.unloadAllButFirst:
        for (final m in d.models) {
          await _keep(m, 0);
        }
        onNotice?.call('local_unload:${d.models.join(', ')}');
      case PressureAction.stopAll:
        await stopAll(killServer: false);
        startGuard();
        onNotice?.call('local_stop');
    }
    return d;
  }

  // ───── 설치 ─────
  /// Ollama 설치(윈도우). winget이 있으면 winget으로 조용히, 없으면(winget 없는 PC가 있음)
  /// 공식 설치 파일(ollama.com)을 임시 폴더에 받아 조용히 실행한다. 모델 파일은 번들하지 않는다.
  Future<bool> installOllama() async {
    if (installedOllama) return true;
    if (!Platform.isWindows) return false;
    try {
      final r = await _run('winget', [
        'install', '-e', '--id', 'Ollama.Ollama', '--silent', '--accept-package-agreements', '--accept-source-agreements'
      ]);
      if (r.exitCode == 0 || installedOllama) return true;
    } catch (e) {
      ErrorLog.add('Ollama winget 설치 안 됨(다른 방법으로): $e');
    }
    return _installOllamaDirect();
  }

  static const ollamaSetupUrl = 'https://ollama.com/download/OllamaSetup.exe';

  Future<bool> _installOllamaDirect() async {
    File? f;
    try {
      final dir = await Directory.systemTemp.createTemp('rb-ollama');
      f = File('${dir.path}${Platform.pathSeparator}OllamaSetup.exe');
      final req = http.Request('GET', Uri.parse(ollamaSetupUrl));
      final res = await _client.send(req).timeout(const Duration(minutes: 2));
      if (res.statusCode != 200) throw 'HTTP ${res.statusCode}';
      final sink = f.openWrite();
      await res.stream.pipe(sink);
      final r = await _run(f.path, ['/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/SP-']);
      return r.exitCode == 0 || installedOllama;
    } catch (e) {
      ErrorLog.add('Ollama 설치 실패: $e');
      return false;
    } finally {
      try {
        await f?.parent.delete(recursive: true);
      } catch (_) {}
    }
  }

  /// 모델 받기. 진행률(0~100)을 5% 단위로 알린다.
  /// 막은 이유(사용자에게 그대로 보여 줌). 막지 않았으면 null.
  String? lastBlocked;

  /// 다른 로컬 AI 서버가 이미 응답하는지(LM Studio 1234, Jan 1337, GPT4All 4891).
  Future<List<String>> otherRunning() async {
    const ports = {'LM Studio': 1234, 'Jan': 1337, 'GPT4All': 4891};
    final out = <String>[];
    for (final e in ports.entries) {
      if (e.value == port) continue;
      try {
        final r = await _client.get(Uri.parse('http://127.0.0.1:${e.value}/v1/models')).timeout(const Duration(milliseconds: 800));
        if (r.statusCode == 200) out.add(e.key);
      } catch (_) {}
    }
    return out;
  }

  /// 새 모델을 받아도 되는지: 사양별 상한(고사양 3, 그 밖 2)을 넘으면 막는다.
  Future<bool> canAddModel(String model) async {
    final s = spec ?? await readSpec();
    final inst = (await installed()).where((m) => !m.startsWith('rb-') && !RegExp('embed|bge|nomic|minilm').hasMatch(m)).toList();
    if (inst.contains(model)) return true;
    final cap = LocalCenter.maxModels(s);
    if (inst.length >= cap) {
      lastBlocked = T.s('이 PC에는 로컬 AI 모델을 {0}개까지만 둬요(지금 {1}: {2}). 여러 개를 함께 돌리면 메모리·그래픽카드에 무리가 가서 막았어요. 쓰지 않는 모델을 지우면 받을 수 있어요', [cap, inst.length, inst.join(', ')]);
      return false;
    }
    return true;
  }

  Future<bool> pull(String model, {void Function(int pct)? progress}) async {
    lastBlocked = null;
    if (!await canAddModel(model)) {
      ErrorLog.add(lastBlocked!);
      return false;
    }
    final req = http.Request('POST', Uri.parse('$_base/api/pull'))..body = jsonEncode({'model': model, 'stream': true});
    try {
      final res = await _client.send(req);
      var last = -5;
      var ok = false;
      await for (final line in res.stream.transform(utf8.decoder).transform(const LineSplitter())) {
        if (line.trim().isEmpty) continue;
        final j = jsonDecode(line) as Map;
        if (j['error'] != null) return false;
        final t = (j['total'] as num?)?.toDouble() ?? 0, c = (j['completed'] as num?)?.toDouble() ?? 0;
        if (t > 0) {
          final pct = (c / t * 100).floor();
          if (pct >= last + 5) {
            last = pct;
            progress?.call(pct);
          }
        }
        if (j['status'] == 'success') ok = true;
      }
      return ok;
    } catch (e) {
      ErrorLog.add('모델 받기 실패 $model: $e');
      return false;
    }
  }

  // ───── 요약 ─────
  /// 요약 모델 호출(Ollama 직접, think 끄기, 읽은 토큰 수로 잘림 확인).
  Future<SummarizeResult?> summarize(String model, String prompt, {required int ctx}) async {
    final inst = await installed();
    final name = inst.contains(rbName(model)) ? rbName(model) : model;
    final info = LocalCenter.info(model);
    try {
      final r = await _client
          .post(Uri.parse('$_base/api/chat'),
              body: jsonEncode({
                'model': name,
                'messages': [
                  {'role': 'user', 'content': prompt}
                ],
                'stream': false,
                if (info.thinkOff) 'think': false,
                'options': {'num_ctx': ctx, 'temperature': 0.2},
              }))
          .timeout(const Duration(minutes: 20));
      if (r.statusCode != 200) return null;
      final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
      return SummarizeResult('${(j['message'] as Map?)?['content'] ?? ''}', promptTokens: (j['prompt_eval_count'] as num?)?.toInt() ?? -1);
    } catch (e) {
      ErrorLog.add('요약 실패 $model: $e');
      return null;
    }
  }

  /// ④ 로컬 AI 대조: 원문에 있는데 요약에 빠진 중요한 것만 짧게. 없으면 OK.
  Future<String?> crossCheck(String model, String source, String summary, {required int ctx}) async {
    final r = await summarize(
        model,
        '아래 [원문]에 있는데 [요약]에 빠진 중요한 결정·요구·숫자만 짧게 목록으로 적어라. 빠진 것이 없으면 OK 한 단어만.\n\n[원문]\n$source\n\n[요약]\n$summary',
        ctx: ctx);
    return r?.text;
  }

  /// 앱 종료 때 한 번: 타이머·연결 정리(메모리 누수 방지).
  Future<void> close() async {
    if (_closed) return;
    if (settings.localWithApp) await stopAll();
    _closed = true;
    _guardTimer?.cancel();
    _client.close();
  }

  static double _r(double v) => (v * 10).roundToDouble() / 10;
}
