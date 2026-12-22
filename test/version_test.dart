import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/updates.dart';

/// 앱이 스스로 보고하는 버전(업데이트 비교·관리자 표시)이 실제 빌드 버전과 어긋나지 않게 강제.
void main() {
  test('코드의 appVersion/appBuild == pubspec.yaml version', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    final v = line.split(':')[1].trim().split('+');
    expect(appVersion, v[0], reason: '버전을 올릴 때 lib/core/updates.dart도 같이 올리세요');
    expect(appBuild, int.parse(v[1]));
  });
}
