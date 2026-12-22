import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/policy.dart';
import 'package:royalboss/core/settings.dart';
import 'package:royalboss/core/updates.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 업데이트 아이콘 → 자동 패치: 클라이언트와 서버(관리자)툴 빌드가 각자 올바른
/// 아티팩트(windows / admin)를 받는지 검증한다. 구 매니페스트(admin 없음)는 폴백.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Updates u;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final s = await Settings.load();
    u = Updates(s, Policy(s));
  });
  tearDown(() => appIsAdmin = false);

  final manifest = <String, dynamic>{
    'version': '9.9.9',
    'build': 999,
    'windows': {'file': 'ROYALBOSS-windows.zip', 'path': 'C:/app/ROYALBOSS-windows.zip', 'sha256': 'aa'},
    'admin': {'file': 'ROYALBOSS-Admin-windows.zip', 'path': 'C:/app/ROYALBOSS-Admin-windows.zip', 'sha256': 'bb'},
  };

  test('클라이언트 빌드는 windows 아티팩트를 받는다', () {
    appIsAdmin = false;
    expect(u.artifactFor(manifest)!['file'], 'ROYALBOSS-windows.zip');
  });

  test('서버(관리자)툴 빌드는 admin 아티팩트를 받는다', () {
    appIsAdmin = true;
    expect(u.artifactFor(manifest)!['file'], 'ROYALBOSS-Admin-windows.zip');
  });

  test('구 매니페스트(admin 없음)는 서버도 windows 로 폴백 — 기존 동작 유지', () {
    appIsAdmin = true;
    final old = <String, dynamic>{...manifest}..remove('admin');
    expect(u.artifactFor(old)!['file'], 'ROYALBOSS-windows.zip');
  });

  test('infoForHub 가 admin 파일 경로도 매니페스트 폴더 기준으로 만든다', () async {
    final dir = Directory.systemTemp.createTempSync('rb_upd');
    try {
      final vj = File('${dir.path}/version.json');
      await vj.writeAsString('{"version":"9.9.9","build":999,'
          '"windows":{"file":"ROYALBOSS-windows.zip","sha256":"aa"},'
          '"admin":{"file":"ROYALBOSS-Admin-windows.zip","sha256":"bb"}}');
      SharedPreferences.setMockInitialValues({});
      final s = await Settings.load();
      s.updateSource = vj.path;
      final u2 = Updates(s, Policy(s));
      final info = await u2.infoForHub();
      expect(info!['admin']['path'], '${dir.path}${Platform.pathSeparator}ROYALBOSS-Admin-windows.zip');
      expect(info['windows']['path'], '${dir.path}${Platform.pathSeparator}ROYALBOSS-windows.zip');
    } finally {
      dir.deleteSync(recursive: true);
    }
  });
}
