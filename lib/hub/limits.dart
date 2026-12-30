import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

/// 윈도우 Job Object로 CLI 프로세스의 CPU·메모리 상한을 건다.
/// 앱이 꺼지면 묶인 프로세스도 함께 끝난다 (좀비 방지).
class JobLimits {
  JobLimits._();
  static final JobLimits instance = JobLimits._();

  /// v1.5.3 로컬 AI 서버(Ollama 등) 전용: ROYALBOSS가 꺼지면 함께 끝나고, 메모리 하드 상한을 따로 건다.
  static final JobLimits local = JobLimits._();

  DynamicLibrary? _k32;
  int _job = 0;

  late final int Function(Pointer<Void>, Pointer<Utf16>) _createJob;
  late final int Function(int, int, Pointer<Void>, int) _setInfo;
  late final int Function(int, int) _assign;
  late final int Function(int, int, int) _openProcess;
  late final int Function(int) _close;
  late final int Function(Pointer<Utf16>, int) _registerRestart;

  bool get available => Platform.isWindows;

  void _init() {
    if (_k32 != null || !available) return;
    final k = DynamicLibrary.open('kernel32.dll');
    _k32 = k;
    _createJob = k.lookupFunction<IntPtr Function(Pointer<Void>, Pointer<Utf16>), int Function(Pointer<Void>, Pointer<Utf16>)>('CreateJobObjectW');
    _setInfo = k.lookupFunction<Int32 Function(IntPtr, Int32, Pointer<Void>, Uint32), int Function(int, int, Pointer<Void>, int)>('SetInformationJobObject');
    _assign = k.lookupFunction<Int32 Function(IntPtr, IntPtr), int Function(int, int)>('AssignProcessToJobObject');
    _openProcess = k.lookupFunction<IntPtr Function(Uint32, Int32, Uint32), int Function(int, int, int)>('OpenProcess');
    _close = k.lookupFunction<Int32 Function(IntPtr), int Function(int)>('CloseHandle');
    _registerRestart = k.lookupFunction<Int32 Function(Pointer<Utf16>, Uint32), int Function(Pointer<Utf16>, int)>('RegisterApplicationRestart');
  }

  /// 멈추거나 업데이트로 꺼지면 윈도우가 다시 실행해 준다.
  void registerRestart() {
    if (!available) return;
    try {
      _init();
      final arg = '--restarted'.toNativeUtf16();
      _registerRestart(arg, 0);
      calloc.free(arg);
    } catch (_) {}
  }

  /// [cpuPercent] 0이면 끄기, [memGb] 0이면 끄기.
  void configure({required int cpuPercent, required int memGb}) {
    if (!available) return;
    _init();
    if (_job == 0) _job = _createJob(nullptr, nullptr);
    if (_job == 0) return;
    // 확장 제한: 메모리 상한 + 핸들이 닫히면(앱 종료) 모두 종료
    const extSize = 144;
    final ext = calloc<Uint8>(extSize);
    var flags = 0x2000; // JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE
    if (memGb > 0) {
      flags |= 0x200; // JOB_OBJECT_LIMIT_JOB_MEMORY
      (ext.cast<Uint64>() + 120 ~/ 8).value = memGb * 1024 * 1024 * 1024;
    }
    (ext.cast<Uint32>() + 16 ~/ 4).value = flags;
    _setInfo(_job, 9, ext.cast(), extSize); // JobObjectExtendedLimitInformation
    calloc.free(ext);
    // CPU 상한 (하드 캡)
    final cpu = calloc<Uint32>(2);
    if (cpuPercent > 0) {
      cpu[0] = 0x1 | 0x4; // ENABLE | HARD_CAP
      cpu[1] = cpuPercent.clamp(1, 100) * 100;
    } else {
      cpu[0] = 0;
      cpu[1] = 0;
    }
    _setInfo(_job, 15, cpu.cast(), 8); // JobObjectCpuRateControlInformation
    calloc.free(cpu);
  }

  void attach(int pid) {
    if (!available || _job == 0) return;
    final h = _openProcess(0x0100 | 0x0001 | 0x0200, 0, pid); // SET_QUOTA | TERMINATE | SET_INFORMATION
    if (h == 0) return;
    _assign(_job, h);
    _close(h);
  }
}
