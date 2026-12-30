import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/policy.dart';
import 'package:royalboss/core/settings.dart';
import 'package:royalboss/core/updates.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// v1.5.0: 업데이트 후 자동 롤백, 단계 배포(rollout), 자동 설치 조건.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  late String app;
  void put(String path, String text) => (File(path)..parent.createSync(recursive: true)).writeAsStringSync(text);
  String read(String rel) => File('$app/$rel').readAsStringSync();
  bool has(String rel) => File('$app/$rel').existsSync();
  Future<bool> Function(String, String) unpack(Map<String, String> files) => (zip, dest) async {
        files.forEach((rel, text) => put('$dest/$rel', text));
        return true;
      };

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('rb_rollback');
    app = '${tmp.path}/app';
    put('$app/royalboss.exe', 'old exe');
    put('$app/data/app.so', 'old code');
    put('$app/data/keep.txt', '사용자 파일');
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<void> update() async {
    final added = <String>[];
    final e = await Updates.swapInPlace(app, 'x.zip',
        exeName: 'royalboss.exe', added: added, extract: unpack({'royalboss.exe': 'new exe', 'data/app.so': 'new code', 'data/new.bin': 'added'}));
    expect(e, isNull);
    expect(added.map((p) => p.replaceAll('\\', '/')), ['data/new.bin']);
    Updates.writePending(29, 30, added, app);
  }

  test('새 버전이 정상 표시 전에 3번까지는 그대로 켜 보고, 4번째에 이전 버전으로 되돌린다', () async {
    await update();
    for (var i = 0; i < Updates.maxTries; i++) {
      expect(Updates.startGuard(app), isFalse);
      expect(read('royalboss.exe'), 'new exe');
      expect(has('royalboss.exe.rbold'), isTrue, reason: '정상 확인 전에는 옛 파일을 지우면 안 됨');
    }
    expect(Updates.startGuard(app), isTrue);
    expect(read('royalboss.exe'), 'old exe');
    expect(read('data/app.so'), 'old code');
    expect(read('data/keep.txt'), '사용자 파일');
    expect(has('data/new.bin'), isFalse);
    expect(has('.rbpending'), isFalse);
    expect(Updates.readBad(app), {30});
    // 다음 시작: 치운 새 파일(.rbdrop)과 남은 흔적 정리, 다시 되돌리지 않음
    expect(Updates.startGuard(app), isFalse);
    expect(Directory(app).listSync(recursive: true).where((f) => f.path.endsWith('.rbdrop') || f.path.endsWith('.rbold')), isEmpty);
    expect(read('royalboss.exe'), 'old exe');
  });

  test('정상 표시(markHealthy)되면 롤백 대기를 풀고 옛 파일을 치운다', () async {
    await update();
    expect(Updates.startGuard(app), isFalse);
    Updates.markHealthy(app);
    expect(has('.rbpending'), isFalse);
    expect(has('royalboss.exe.rbold'), isFalse);
    for (var i = 0; i < 6; i++) {
      expect(Updates.startGuard(app), isFalse);
    }
    expect(read('royalboss.exe'), 'new exe');
    expect(Updates.readBad(app), isEmpty);
  });

  test('깨진 표시 파일은 무시하고 정상 시작한다', () {
    put('$app/.rbpending', '{깨짐');
    put('$app/royalboss.exe.rbold', 'old');
    expect(Updates.startGuard(app), isFalse);
    expect(has('.rbpending'), isFalse);
    expect(has('royalboss.exe.rbold'), isFalse);
  });

  group('단계 배포·되돌린 빌드', () {
    late Updates u;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final s = await Settings.load();
      u = Updates(s, Policy(s));
      u.badBuilds = {};
    });

    test('버킷은 0~99이고 같은 기기·버전은 늘 같다', () {
      for (var i = 0; i < 200; i++) {
        final b = Updates.rolloutBucket('dev$i', '1.5.0+30');
        expect(b, inInclusiveRange(0, 99));
        expect(Updates.rolloutBucket('dev$i', '1.5.0+30'), b);
      }
    });

    test('rollout 비율만큼 기기가 들어간다(없으면 100%, 0이면 없음)', () {
      Map<String, dynamic> m(num? r) => {'version': '1.5.0', 'build': 30, if (r != null) 'rollout': r};
      int count(num? r) => [for (var i = 0; i < 2000; i++) Updates.inRollout(m(r), 'dev$i')].where((x) => x).length;
      expect(count(null), 2000);
      expect(count(100), 2000);
      expect(count(0), 0);
      expect(count(20), inInclusiveRange(300, 500));
      // 비율을 늘리면 이미 들어간 기기는 계속 들어간다
      for (var i = 0; i < 300; i++) {
        if (Updates.inRollout(m(10), 'd$i')) expect(Updates.inRollout(m(50), 'd$i'), isTrue);
      }
    });

    test('되돌린 빌드는 다시 받지 않고, 단계 배포 밖이면 available이 아니지만 관리자 설치(newer)는 된다', () {
      u.latest = {'version': '9.9.9', 'build': 999, 'rollout': 0};
      expect(u.newer, isTrue);
      expect(u.available, isFalse);
      u.latest = {'version': '9.9.9', 'build': 999};
      expect(u.available, isTrue);
      u.badBuilds = {999};
      expect(u.newer, isFalse);
      expect(u.available, isFalse);
    });

    test('자동 설치는 관리자 허락이 없거나 작업 중이면 하지 않는다', () async {
      expect(await u.autoInstallIfIdle(runningJobs: 0), isFalse); // 허락 없음
      u.policy.perms['appUpdate'] = true;
      expect(await u.autoInstallIfIdle(runningJobs: 2), isFalse); // 작업 중
      expect(await u.autoInstallIfIdle(runningJobs: 0), isFalse); // 업데이트 출처 없음
    });
  });
}
