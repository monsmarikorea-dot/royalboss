import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// 하드웨어 고유 코드: 관리자 툴에서 "같은 PC인가"를 알아보기 위한 짧은 코드.
///
/// 운영체제가 기기마다 하나씩 갖고 있는 식별값을 **읽기만** 해서(설정 변경·관리자 권한 없음)
/// 해시의 앞부분만 보낸다 — 원래 값은 기기 밖으로 나가지 않는다.
/// 값을 못 읽는 기기(휴대폰 등)는 앱이 만든 기기 ID로 대신하고 코드 앞에 SW-를 붙여 구분한다.
class HardwareId {
  static String? _cached;

  /// 테스트 주입점: 운영체제 식별값을 읽는 함수.
  static Future<String> Function()? reader;

  static String format(String raw, {bool hardware = true}) {
    final h = sha256.convert(utf8.encode('royalboss-hw:$raw')).toString().toUpperCase();
    return '${hardware ? 'HW' : 'SW'}-${h.substring(0, 4)}-${h.substring(4, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}';
  }

  static Future<String> _read() async {
    try {
      if (Platform.isWindows) {
        final r = await Process.run('reg', ['query', r'HKLM\SOFTWARE\Microsoft\Cryptography', '/v', 'MachineGuid'])
            .timeout(const Duration(seconds: 5));
        final m = RegExp(r'MachineGuid\s+REG_SZ\s+(\S+)').firstMatch('${r.stdout}');
        return m?.group(1) ?? '';
      }
      if (Platform.isLinux) {
        for (final p in ['/etc/machine-id', '/var/lib/dbus/machine-id']) {
          final f = File(p);
          if (f.existsSync()) return f.readAsStringSync().trim();
        }
      }
      if (Platform.isMacOS) {
        final r = await Process.run('ioreg', ['-rd1', '-c', 'IOPlatformExpertDevice']).timeout(const Duration(seconds: 5));
        return RegExp(r'"IOPlatformUUID"\s*=\s*"([^"]+)"').firstMatch('${r.stdout}')?.group(1) ?? '';
      }
    } catch (_) {}
    return '';
  }

  /// 이 기기의 코드. [fallbackId]는 운영체제 값을 못 읽을 때 쓸 앱 기기 ID.
  static Future<String> get({String fallbackId = ''}) async {
    if (_cached != null) return _cached!;
    final raw = (await (reader ?? _read)()).trim();
    if (raw.isNotEmpty) return _cached = format(raw);
    return fallbackId.isEmpty ? '' : format(fallbackId, hardware: false); // 대체 값은 기억하지 않는다(다음에 다시 시도)
  }

  static void resetForTest() => _cached = null;
}
