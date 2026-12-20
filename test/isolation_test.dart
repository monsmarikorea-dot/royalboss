import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 클라이언트↔관리자 코드 격리 (보안 요구: 클라이언트에는 관리자 메뉴 소스조차
/// 들어가면 안 된다). lib/main.dart(클라이언트 엔트리)에서 import/export 로 전이적으로
/// 닿는 파일 중 lib/admin/* 가 하나도 없어야 한다. 관리자 코드는 admin_main.dart 로만.
///
/// 이 테스트가 깨지면 = 누군가 클라이언트 경로에서 관리자 코드를 가져왔다는 뜻 →
/// 관리자 기능/소스가 클라이언트 바이너리에 섞여 들어갈 위험. 즉시 분리해야 한다.
void main() {
  final lib = Directory('lib');
  final importRe = RegExp('''^\\s*(?:import|export)\\s+['"]([^'"]+)['"]''', multiLine: true);

  String? resolve(String imp, String cur) {
    if (imp.startsWith('dart:')) return null;
    if (imp.startsWith('package:royalboss/')) {
      return 'lib/${imp.substring('package:royalboss/'.length)}';
    }
    if (imp.startsWith('package:')) return null; // 외부 패키지
    // 상대 경로
    final dir = File(cur).parent.path;
    return File('$dir/$imp').uri.normalizePath().toFilePath();
  }

  Set<String> closure(String entry) {
    final seen = <String>{};
    final stack = <String>[entry];
    while (stack.isNotEmpty) {
      final raw = stack.removeLast();
      final f = File(raw);
      final path = f.existsSync() ? f.uri.normalizePath().toFilePath() : raw;
      if (!seen.add(path)) continue;
      if (!File(path).existsSync()) continue;
      final txt = File(path).readAsStringSync();
      for (final m in importRe.allMatches(txt)) {
        final r = resolve(m.group(1)!, path);
        if (r != null && r.contains('${Platform.pathSeparator}lib${Platform.pathSeparator}') || (r != null && r.startsWith('lib/'))) {
          stack.add(r);
        }
      }
    }
    return seen;
  }

  test('클라이언트(main.dart)는 관리자 코드(lib/admin/*)를 전혀 포함하지 않는다', () {
    expect(lib.existsSync(), isTrue, reason: 'lib/ 폴더에서 실행해야 함');
    final reach = closure('lib/main.dart');
    final adminLeaks = reach.where((p) => p.replaceAll('\\', '/').contains('/lib/admin/') || p.startsWith('lib/admin/')).toList();
    expect(adminLeaks, isEmpty,
        reason: '클라이언트 경로에 관리자 소스가 섞임: $adminLeaks — admin_main.dart 로만 관리자 코드를 쓰세요.');
    // 최소한의 sanity: 클라이언트는 여러 코어 파일에 닿는다(스캐너가 빈 결과가 아님 보장).
    expect(reach.length, greaterThan(10));
  });

  test('관리자(admin_main.dart)는 실제로 관리자 코드를 포함한다(격리 테스트가 반대로 통과하지 않게)', () {
    final reach = closure('lib/admin_main.dart').map((p) => p.replaceAll('\\', '/')).toList();
    expect(reach.any((p) => p.contains('/lib/admin/') || p.startsWith('lib/admin/')), isTrue);
  });

  test('관리자 앱은 클라이언트 기능의 상위집합이다(클라 UI shell·app_state 포함)', () {
    final reach = closure('lib/admin_main.dart').map((p) => p.replaceAll('\\', '/')).toList();
    expect(reach.any((p) => p.endsWith('/lib/ui/shell.dart') || p.endsWith('lib/ui/shell.dart')), isTrue,
        reason: '관리자 앱이 클라이언트 메인 UI(shell)를 포함해야 함');
    expect(reach.any((p) => p.endsWith('/lib/app/app_state.dart') || p.endsWith('lib/app/app_state.dart')), isTrue);
  });
}
