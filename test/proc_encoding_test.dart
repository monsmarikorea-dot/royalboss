// 한국어 윈도우(CP949) 명령 출력으로도 CLI 확인이 예외 없이 끝나야 한다.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/hub/cli.dart';

void main() {
  test('CP949 바이트를 읽어도 예외가 나지 않는다', () {
    // "정보:" 의 CP949 바이트.
    final cp949 = [0xC1, 0xA4, 0xBA, 0xB8, 0x3A, 0x20, 0x6E, 0x6F, 0x74, 0x20, 0x66, 0x6F, 0x75, 0x6E, 0x64];
    expect(procText.decode(cp949), contains('not found'));
  });

  test('프로그램 출력을 엄격한 UTF-8로 읽는 곳이 없다', () {
    for (final f in ['lib/hub/cli.dart', 'lib/admin/system_care.dart', 'lib/admin/tunnel.dart', 'lib/core/unreal.dart', 'lib/core/hardware_id.dart']) {
      final s = File(f).readAsStringSync();
      expect(s.contains('Encoding: utf8'), false, reason: f);
      expect(s.contains('transform(utf8.decoder)'), false, reason: f);
    }
  });

  test('실제 명령이 깨진 바이트를 내도 which가 답한다', () async {
    final r = await Process.run('bash', ['-c', r"printf '\xc1\xa4\xba\xb8' >&2; exit 1"], stdoutEncoding: procText, stderrEncoding: procText);
    expect(r.exitCode, 1);
    expect(r.stderr, isA<String>());
  }, skip: Platform.isWindows);
}
