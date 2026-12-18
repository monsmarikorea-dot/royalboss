import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';

/// 클라이언트 보호 (리버싱·위변조·역추적을 최대한 어렵게).
/// 리버싱을 100% 막을 수는 없으므로, 아래를 겹겹이 두어 난이도를 올린다.
///  1) 릴리스 빌드에서 Dart 난독화 (빌드 스크립트의 --obfuscate --split-debug-info)
///  2) 디버거가 붙어 있으면 민감한 동작(키 복호화·CLI 실행)을 멈춤 (안티 디버깅)
///  3) 실행 파일 무결성 해시를 기억해 두고, 바뀌면(패치·주입) 경고
///  4) 릴리스에서 로그·오류 상세를 남기지 않음
class Guard {
  Guard._();
  static final Guard I = Guard._();

  bool get isRelease => kReleaseMode;

  /// 디버거가 붙어 있는가 (윈도우). 민감 동작 전에 확인한다.
  bool get debuggerPresent {
    if (!Platform.isWindows || !isRelease) return false;
    try {
      final k = DynamicLibrary.open('kernel32.dll');
      final f = k.lookupFunction<Int32 Function(), int Function()>('IsDebuggerPresent');
      if (f() != 0) return true;
      // 원격 디버거도 확인
      final cur = k.lookupFunction<IntPtr Function(), int Function()>('GetCurrentProcess')();
      final out = calloc<Int32>();
      final chk = k.lookupFunction<Int32 Function(IntPtr, Pointer<Int32>), int Function(int, Pointer<Int32>)>('CheckRemoteDebuggerPresent');
      chk(cur, out);
      final remote = out.value != 0;
      calloc.free(out);
      return remote;
    } catch (_) {
      return false;
    }
  }

  /// 민감한 동작을 해도 되는지. 디버거가 붙어 있으면 막는다(키 탈취·동작 추적 방지).
  bool get safeToRunSensitive => !debuggerPresent;

  String _selfHash = '';

  /// 실행 파일의 현재 해시를 기억한다 (시작 직후 1회).
  Future<void> rememberSelf() async {
    try {
      final f = File(Platform.resolvedExecutable);
      if (await f.exists()) _selfHash = '${(await f.length())}:${(await f.stat()).modified.millisecondsSinceEpoch}';
    } catch (_) {}
  }

  /// 실행 파일이 그 사이 바뀌었는가 (패치·대체 감지).
  Future<bool> selfChanged() async {
    if (_selfHash.isEmpty) return false;
    try {
      final f = File(Platform.resolvedExecutable);
      return _selfHash != '${(await f.length())}:${(await f.stat()).modified.millisecondsSinceEpoch}';
    } catch (_) {
      return false;
    }
  }
}
