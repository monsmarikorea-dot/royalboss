import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 빌드 스크립트 인코딩/줄바꿈 회귀 방지 테스트.
///
/// 한글 윈도우 cmd(CP949)에서 .bat 가 UTF-8/LF 면 명령이 깨져 빌드가 실패한다
/// (2026-12-18 사용자 PC에서 실제 발생). 이 테스트가 매 빌드마다 자동으로 막는다:
///  - .bat = ASCII 전용 + CRLF
///  - .ps1 = UTF-8 BOM (Windows PowerShell 5.1 이 한글을 ANSI 로 오독하지 않게)
void main() {
  // 테스트 cwd 가 패키지 루트가 아닐 수 있어 위로 올라가며 찾는다.
  Directory repoRoot() {
    var d = Directory.current;
    for (var i = 0; i < 5; i++) {
      if (File('${d.path}/pubspec.yaml').existsSync()) return d;
      final up = d.parent;
      if (up.path == d.path) break;
      d = up;
    }
    return Directory.current;
  }

  final root = repoRoot();
  List<File> byExt(String ext) => root
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.toLowerCase().endsWith(ext) && !f.path.contains('/build/') && !f.path.contains('/.dart_tool/'))
      .toList();

  group('빌드 스크립트 인코딩 (한글 윈도우 안전)', () {
    test('.bat 는 모두 ASCII 전용 + CRLF', () {
      final bats = byExt('.bat');
      expect(bats, isNotEmpty, reason: '.bat 를 찾지 못함 (경로 문제?)');
      for (final f in bats) {
        final bytes = f.readAsBytesSync();
        // 비-ASCII 바이트 금지 (탭/개행/CR 제외)
        final nonAscii = bytes.where((b) => b > 0x7e || (b < 0x20 && b != 0x09 && b != 0x0a && b != 0x0d));
        expect(nonAscii, isEmpty, reason: '${f.path} 에 비-ASCII 바이트가 있음 (CP949 cmd 에서 깨짐)');
        // 모든 LF 는 CRLF 여야 함 (앞에 CR)
        for (var i = 0; i < bytes.length; i++) {
          if (bytes[i] == 0x0a) {
            expect(i > 0 && bytes[i - 1] == 0x0d, isTrue, reason: '${f.path} 에 LF-only 줄바꿈이 있음 (CRLF 필요)');
          }
        }
      }
    });

    test('.ps1 는 모두 UTF-8 BOM 으로 시작', () {
      final ps = byExt('.ps1');
      expect(ps, isNotEmpty, reason: '.ps1 를 찾지 못함');
      for (final f in ps) {
        final b = f.readAsBytesSync();
        expect(b.length >= 3 && b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF, isTrue,
            reason: '${f.path} 에 UTF-8 BOM 이 없음 (PowerShell 5.1 이 한글을 깨뜨림)');
      }
    });

    test('더블클릭용 빌드 파일이 ASCII 이름으로도 존재 (파일명 깨짐 대비)', () {
      expect(File('${root.path}/BUILD.bat').existsSync(), isTrue);
    });
  });
}
