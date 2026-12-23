import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import '../core/i18n.dart';

/// 관리자 PC 시스템 안정화 (참고: Process Lasso ProBalance, Sysinternals RAMMap "Empty Working Sets", Mem Reduct).
///
/// 하는 일 (모두 관리자 권한 없이, 지금 로그인한 사용자의 프로그램에만):
///  - 감시: 전체 CPU %, 메모리 사용률 %, CPU·메모리를 많이 쓰는 프로그램 순위
///  - CPU 균형(ProBalance 방식): 전체 CPU가 높게 이어지면, 지금 보고 있지 않은(백그라운드) 프로그램 중
///    CPU를 많이 쓰는 것의 우선순위를 잠시 낮췄다가, 진정되면 원래대로 되돌림
///  - 메모리 정리: 프로그램들의 작업 집합(Working Set)을 비워 실제 메모리를 확보 (EmptyWorkingSet)
///    메모리 사용률이 기준을 넘으면 자동, 너무 자주 하지 않도록 최소 간격 유지
///
/// 하지 않는 일 (윈도우 보안·안정성과 충돌 방지):
///  - 시스템·보안 프로그램(Defender, csrss, dwm 등)은 건드리지 않음, 다른 사용자 프로그램 손대지 않음
///  - 대기 목록(Standby List) 비우기·드라이버·레지스트리·서비스 변경 없음 (관리자 권한 필요 + 성능 저하 위험)
///  - 프로그램을 강제로 끄지 않음
class SystemCare {
  SystemCare({this.onLog});
  final void Function(String)? onLog;

  // 설정 (관리자 화면에서 조정)
  bool balanceEnabled = true;
  int cpuHighPercent = 85; // 전체 CPU가 이 이상이면 균형 시작
  int cpuCalmPercent = 50; // 이 아래로 30초 유지되면 되돌림
  int procCpuPercent = 25; // 이 이상 쓰는 백그라운드 프로그램만 낮춤
  bool autoClean = true;
  int memHighPercent = 85; // 메모리 사용률이 이 이상이면 자동 정리
  int cleanMinMinutes = 10; // 자동 정리 최소 간격
  Set<String> exclude = {...protectedNames};

  static const protectedNames = {
    'system', 'idle', 'csrss', 'wininit', 'winlogon', 'services', 'lsass', 'smss', 'dwm', 'explorer', 'msmpeng', 'mssense',
    'nissrv', 'securityhealthservice', 'securityhealthsystray', 'svchost', 'audiodg', 'fontdrvhost', 'sihost', 'ctfmon',
    'searchhost', 'startmenuexperiencehost', 'shellexperiencehost', 'runtimebroker', 'royalboss', 'cloudflared', 'taskmgr',
  };

  // 상태
  double cpu = 0, mem = 0;
  double totalGb = 0, freeGb = 0;
  List<ProcInfo> top = [];
  final Map<int, String> lowered = {}; // pid → 이름 (우선순위를 낮춘 프로그램)
  final List<String> log = [];
  DateTime? lastClean;
  int _highCount = 0;
  DateTime? _calmSince;
  Timer? _t;

  bool get supported => Platform.isWindows;

  void _say(String s) {
    log.insert(0, '${DateTime.now().toIso8601String().substring(11, 19)} $s');
    if (log.length > 200) log.removeLast();
    onLog?.call(s);
  }

  void start({Duration every = const Duration(seconds: 10)}) {
    if (!supported) return;
    _t?.cancel();
    _t = Timer.periodic(every, (_) => tick());
    tick();
  }

  void stop() {
    _t?.cancel();
    restoreAll();
  }

  Future<void> tick() async {
    try {
      _readMemory();
      cpu = _readCpu();
      top = await _readProcesses();
      if (balanceEnabled) _balance();
      if (autoClean && mem >= memHighPercent && (lastClean == null || DateTime.now().difference(lastClean!).inMinutes >= cleanMinMinutes)) {
        final r = cleanMemory(auto: true);
        _say(r);
      }
    } catch (e) {
      _say(T.s('점검 오류: {0}', [e]));
    }
  }

  // ───── CPU 균형 (ProBalance 방식) ─────
  void _balance() {
    final d = BalanceDecision.decide(
      cpu: cpu, procs: top, lowered: lowered.keys.toSet(), foregroundPid: _foregroundPid(), exclude: exclude,
      high: cpuHighPercent, calm: cpuCalmPercent, procMin: procCpuPercent, highCount: _highCount, calmSince: _calmSince,
    );
    _highCount = d.highCount;
    _calmSince = d.calmSince;
    for (final p in d.lower) {
      if (_setPriority(p.pid, _belowNormal)) {
        lowered[p.pid] = p.name;
        _say(T.s('CPU 균형: {0}({1}%) 우선순위 잠시 낮춤', [p.name, p.cpu.round()]));
      }
    }
    if (d.restore) restoreAll(reason: T.s('CPU가 진정되어'));
  }

  void restoreAll({String reason = ''}) {
    if (lowered.isEmpty) return;
    for (final e in lowered.entries.toList()) {
      _setPriority(e.key, _normal);
    }
    _say(T.s('{0}낮췄던 프로그램 {1}개 원래대로', [reason.isEmpty ? '' : '$reason ', lowered.length]));
    lowered.clear();
  }

  // ───── 메모리 정리 ─────
  /// 내 프로그램들의 작업 집합을 비운다. 돌려주는 값: 결과 안내.
  String cleanMemory({bool auto = false}) {
    if (!supported) return T.s('윈도우에서만 지원합니다');
    final before = freeGb;
    var n = 0;
    for (final p in top.isEmpty ? <ProcInfo>[] : top) {
      if (exclude.contains(p.name.toLowerCase())) continue;
      if (_emptyWorkingSet(p.pid)) n++;
    }
    // 이 앱 자신도
    _emptyWorkingSet(pid);
    lastClean = DateTime.now();
    _readMemory();
    final gain = (freeGb - before).clamp(0, 1e9);
    return T.s('{0}메모리 정리: 프로그램 {1}개 · 약 {2}GB 확보 (사용률 {3}%)', [auto ? T.s('자동 ') : '', n, gain.toStringAsFixed(2), mem.round()]);
  }

  // ───── 윈도우 API (FFI) ─────
  static const _belowNormal = 0x4000, _normal = 0x20;
  DynamicLibrary? _k32, _u32, _psapi;

  DynamicLibrary get k32 => _k32 ??= DynamicLibrary.open('kernel32.dll');
  DynamicLibrary get u32 => _u32 ??= DynamicLibrary.open('user32.dll');
  DynamicLibrary get psapi => _psapi ??= DynamicLibrary.open('psapi.dll');

  int _open(int pid, int access) =>
      k32.lookupFunction<IntPtr Function(Uint32, Int32, Uint32), int Function(int, int, int)>('OpenProcess')(access, 0, pid);
  void _close(int h) => k32.lookupFunction<Int32 Function(IntPtr), int Function(int)>('CloseHandle')(h);

  bool _setPriority(int pid, int cls) {
    final h = _open(pid, 0x0200 | 0x1000); // SET_INFORMATION | QUERY_LIMITED_INFORMATION
    if (h == 0) return false;
    try {
      return k32.lookupFunction<Int32 Function(IntPtr, Uint32), int Function(int, int)>('SetPriorityClass')(h, cls) != 0;
    } finally {
      _close(h);
    }
  }

  bool _emptyWorkingSet(int pid) {
    final h = _open(pid, 0x0100 | 0x0400); // SET_QUOTA | QUERY_INFORMATION
    if (h == 0) return false;
    try {
      return psapi.lookupFunction<Int32 Function(IntPtr), int Function(int)>('EmptyWorkingSet')(h) != 0;
    } finally {
      _close(h);
    }
  }

  int _foregroundPid() {
    try {
      final hwnd = u32.lookupFunction<IntPtr Function(), int Function()>('GetForegroundWindow')();
      final out = calloc<Uint32>();
      u32.lookupFunction<Uint32 Function(IntPtr, Pointer<Uint32>), int Function(int, Pointer<Uint32>)>('GetWindowThreadProcessId')(hwnd, out);
      final p = out.value;
      calloc.free(out);
      return p;
    } catch (_) {
      return 0;
    }
  }

  void _readMemory() {
    // MEMORYSTATUSEX: dwLength(4) dwMemoryLoad(4) ullTotalPhys(8) ullAvailPhys(8) ... 총 64바이트
    final m = calloc<Uint8>(64);
    m.cast<Uint32>().value = 64;
    k32.lookupFunction<Int32 Function(Pointer<Void>), int Function(Pointer<Void>)>('GlobalMemoryStatusEx')(m.cast());
    mem = (m.cast<Uint32>() + 1).value.toDouble();
    totalGb = (m.cast<Uint64>() + 1).value / (1 << 30);
    freeGb = (m.cast<Uint64>() + 2).value / (1 << 30);
    calloc.free(m);
  }

  int _pIdle = 0, _pKernel = 0, _pUser = 0;
  double _readCpu() {
    final f = calloc<Uint64>(3);
    k32.lookupFunction<Int32 Function(Pointer<Uint64>, Pointer<Uint64>, Pointer<Uint64>), int Function(Pointer<Uint64>, Pointer<Uint64>, Pointer<Uint64>)>(
        'GetSystemTimes')(f, f + 1, f + 2);
    final idle = f[0], kernel = f[1], user = f[2];
    calloc.free(f);
    final di = idle - _pIdle, dt = (kernel - _pKernel) + (user - _pUser);
    _pIdle = idle;
    _pKernel = kernel;
    _pUser = user;
    if (dt <= 0) return cpu;
    return ((dt - di) * 100 / dt).clamp(0, 100).toDouble();
  }

  /// 내 사용자 프로그램 목록 (CPU %, 메모리 MB). 성능 카운터는 관리자 권한 없이 읽힘.
  Future<List<ProcInfo>> _readProcesses() async {
    final r = await Process.run('powershell', [
      '-NoProfile', '-Command',
      r"Get-CimInstance Win32_PerfFormattedData_PerfProc_Process | Where-Object { $_.IDProcess -gt 4 } | "
          r"Select-Object Name,IDProcess,PercentProcessorTime,WorkingSetPrivate | ConvertTo-Json -Compress"
    ], stdoutEncoding: const Utf8Codec(allowMalformed: true));
    final j = jsonDecode('${r.stdout}'.trim().isEmpty ? '[]' : '${r.stdout}');
    final cores = Platform.numberOfProcessors;
    final list = <ProcInfo>[
      for (final e in (j is List ? j : [j]).cast<Map>())
        ProcInfo((e['IDProcess'] as num).toInt(), '${e['Name']}'.split('#').first, ((e['PercentProcessorTime'] as num?) ?? 0) / cores,
            ((e['WorkingSetPrivate'] as num?) ?? 0) / (1 << 20)),
    ];
    list.sort((a, b) => b.cpu.compareTo(a.cpu));
    return list.where((p) => p.name != '_Total' && p.name != 'Idle').take(40).toList();
  }
}

class ProcInfo {
  ProcInfo(this.pid, this.name, this.cpu, this.memMb);
  final int pid;
  final String name;
  final double cpu; // 전체 CPU 대비 %
  final double memMb;
}

/// CPU 균형 판단 (순수 로직, 테스트 가능).
class BalanceDecision {
  BalanceDecision(this.lower, this.restore, this.highCount, this.calmSince);
  final List<ProcInfo> lower;
  final bool restore;
  final int highCount;
  final DateTime? calmSince;

  static BalanceDecision decide({
    required double cpu,
    required List<ProcInfo> procs,
    required Set<int> lowered,
    required int foregroundPid,
    required Set<String> exclude,
    required int high,
    required int calm,
    required int procMin,
    required int highCount,
    required DateTime? calmSince,
    DateTime? now,
  }) {
    now ??= DateTime.now();
    if (cpu >= high) {
      final hc = highCount + 1;
      // 3번(약 30초) 연속 높을 때만 개입 → 잠깐 튀는 것에는 반응 안 함
      if (hc < 3) return BalanceDecision([], false, hc, null);
      final pick = procs
          .where((p) => p.cpu >= procMin && p.pid != foregroundPid && !lowered.contains(p.pid) && !exclude.contains(p.name.toLowerCase()))
          .take(3)
          .toList();
      return BalanceDecision(pick, false, hc, null);
    }
    if (cpu < calm && lowered.isNotEmpty) {
      final since = calmSince ?? now;
      return BalanceDecision([], now.difference(since).inSeconds >= 30, 0, since);
    }
    return BalanceDecision([], false, 0, null);
  }
}
