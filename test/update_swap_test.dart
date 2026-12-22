import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/updates.dart';

/// 스크립트 없는 제자리 업데이트(윈도우 보안이 서명 없는 스크립트를 막는 PC용).
void main() {
  late Directory tmp;
  late String app;

  void put(String path, String text) => (File(path)..parent.createSync(recursive: true)).writeAsStringSync(text);
  String read(String rel) => File('$app/$rel').readAsStringSync();

  /// 가짜 압축 풀기: 준비해 둔 "새 버전" 폴더를 그대로 복사한다.
  Future<bool> Function(String, String) unpack(Map<String, String> files, {bool ok = true}) => (zip, dest) async {
        if (!ok) return false;
        files.forEach((rel, text) => put('$dest/$rel', text));
        return true;
      };

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('rb_swap');
    app = '${tmp.path}/app';
    put('$app/royalboss.exe', 'old exe');
    put('$app/flutter_windows.dll', 'old dll');
    put('$app/data/app.so', 'old code');
    put('$app/data/keep.txt', '사용자 파일');
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  test('새 파일로 바뀌고, 옛 파일은 .rbold로 비켜 두며, 새 버전에 없는 파일은 그대로 둔다', () async {
    final e = await Updates.swapInPlace(app, 'x.zip',
        exeName: 'royalboss.exe',
        extract: unpack({'royalboss.exe': 'new exe', 'flutter_windows.dll': 'new dll', 'data/app.so': 'new code', 'data/new/asset.bin': 'added'}));
    expect(e, isNull);
    expect(read('royalboss.exe'), 'new exe');
    expect(read('data/app.so'), 'new code');
    expect(read('data/new/asset.bin'), 'added');
    expect(read('data/keep.txt'), '사용자 파일');
    expect(read('royalboss.exe.rbold'), 'old exe');
    expect(Directory('$app/.rbnew').existsSync(), false, reason: '임시 폴더는 남기지 않는다');

    Updates.cleanupOld(app);
    expect(File('$app/royalboss.exe.rbold').existsSync(), false);
    expect(File('$app/data/app.so.rbold').existsSync(), false);
    expect(read('royalboss.exe'), 'new exe', reason: '정리는 옛 파일만 지운다');
  });

  test('압축이 안 풀리면 아무것도 바꾸지 않는다', () async {
    final e = await Updates.swapInPlace(app, 'x.zip', exeName: 'royalboss.exe', extract: unpack({}, ok: false));
    expect(e, isNotNull);
    expect(read('royalboss.exe'), 'old exe');
    expect(Directory('$app/.rbnew').existsSync(), false);
  });

  test('실행 파일이 없는 엉뚱한 묶음은 거절한다', () async {
    final e = await Updates.swapInPlace(app, 'x.zip', exeName: 'royalboss.exe', extract: unpack({'readme.txt': 'hi'}));
    expect(e, contains('executable'));
    expect(read('royalboss.exe'), 'old exe');
    expect(File('$app/readme.txt').existsSync(), false);
  });

  test('도중에 실패하면 전부 되돌린다 (반쯤 바뀐 앱이 남지 않는다)', () async {
    // data/app.so 자리에 폴더가 있어 파일로 바꿀 수 없는 상황을 만든다.
    File('$app/data/app.so').deleteSync();
    put('$app/data/app.so/inner.txt', '막힘');
    final e = await Updates.swapInPlace(app, 'x.zip',
        exeName: 'royalboss.exe', extract: unpack({'flutter_windows.dll': 'new dll', 'royalboss.exe': 'new exe', 'data/app.so': 'new code'}));
    expect(e, isNotNull);
    expect(read('royalboss.exe'), 'old exe');
    expect(read('flutter_windows.dll'), 'old dll');
    expect(read('data/app.so/inner.txt'), '막힘');
    expect(tmp.listSync(recursive: true).where((f) => f.path.endsWith(Updates.oldSuffix)), isEmpty);
    expect(Directory('$app/.rbnew').existsSync(), false);
  });

  test('연속 두 번 업데이트해도 된다 (지난 .rbold가 남아 있어도)', () async {
    for (final v in ['v2', 'v3']) {
      expect(await Updates.swapInPlace(app, 'x.zip', exeName: 'royalboss.exe', extract: unpack({'royalboss.exe': v})), isNull);
    }
    expect(read('royalboss.exe'), 'v3');
    expect(read('royalboss.exe.rbold'), 'v2');
  });
}
