import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/group_auth.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/net.dart';

class _G implements GoogleSignInProvider {
  _G(this.email);
  @override
  String lastError = '';
  @override
  String email;
  @override
  Future<String?> signIn() async => email;
  @override
  Future<void> signOut() async {}
}

/// 설치 PC 대수 제한(구글 계정 기준): 기본 1대, 넘으면 잠김, "이 PC로 옮기기", 관리자가 대수를 늘림.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Directory tmp;
  late AdminServer s;
  late String base;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_pc');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    s.googleVerify = (t) async => t.contains('@') ? t.toLowerCase() : null;
    await s.start(port: 0);
    base = 'http://127.0.0.1:${s.port}';
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  Future<(Settings, GroupAuth)> pc() async {
    SharedPreferences.setMockInitialValues({});
    final st = await Settings.load();
    st
      ..adminUrl = base
      ..googleRequired = true;
    return (st, GroupAuth(st, google: _G('kim@gmail.com')));
  }

  test('기본 1대: 둘째 PC는 잠기고 토큰이 없다 → 이 PC로 옮기기 → 첫째 PC는 잠김', () async {
    final (st1, a1) = await pc();
    expect(await a1.signInAndEnroll('', device: 'PC-1', hw: 'HW-AAAA-0000-0000-0001'), 'pending');
    await s.setMemberAllowed('kim@gmail.com', true);
    expect(await a1.refreshStatus(device: 'PC-1', hw: 'HW-AAAA-0000-0000-0001'), 'allowed');
    expect(st1.accountToken, isNotEmpty);

    final (st2, a2) = await pc();
    expect(await a2.signInAndEnroll('', device: 'PC-2', hw: 'HW-AAAA-0000-0000-0002'), 'pc_limit');
    expect(st2.accountToken, isEmpty);
    expect(a2.chatUnlocked, isFalse);
    expect(a2.lockReason, contains('이 PC로 옮기기'));

    expect(await a2.signInAndEnroll('', device: 'PC-2', hw: 'HW-AAAA-0000-0000-0002', moveHere: true), 'allowed');
    expect(st2.accountToken, isNotEmpty);
    final m = s.memberByEmail('kim@gmail.com')!;
    expect(s.pcsOf(m).map((p) => p['name']), ['PC-2']);
    // 첫째 PC는 다음 확인 때 잠긴다.
    expect(await a1.refreshStatus(device: 'PC-1', hw: 'HW-AAAA-0000-0000-0001'), 'pc_limit');
    expect(st1.accountToken, isEmpty);
  });

  test('관리자가 대수를 늘리면 둘째 PC도 쓴다, 같은 PC 재설치는 그대로', () async {
    final (_, a1) = await pc();
    await a1.signInAndEnroll('', device: 'PC-1', hw: 'HW-AAAA-0000-0000-0001');
    await s.setMemberAllowed('kim@gmail.com', true);
    await s.setMemberMaxDevices('kim@gmail.com', 2);
    final (_, a2) = await pc();
    expect(await a2.signInAndEnroll('', device: 'PC-2', hw: 'HW-AAAA-0000-0000-0002'), 'allowed');
    // 같은 하드웨어 코드로 다시 설치(새 설정) → 같은 PC로 본다.
    final (_, a3) = await pc();
    expect(await a3.signInAndEnroll('', device: 'PC-1', hw: 'HW-AAAA-0000-0000-0001'), 'allowed');
    expect(s.pcsOf(s.memberByEmail('kim@gmail.com')!).length, 2);
    // 관리자가 해제하면 그 PC는 자리가 없어 잠긴다.
    await s.setMemberMaxDevices('kim@gmail.com', 1);
    await s.releasePc('kim@gmail.com', 'HW-AAAA-0000-0000-0002');
    expect(await a2.refreshStatus(device: 'PC-2', hw: 'HW-AAAA-0000-0000-0002'), 'pc_limit');
  });

  test('기본 대수 설정과 범위', () async {
    expect(s.defaultMaxDevices, 1);
    await s.setDefaultMaxDevices(0);
    expect(s.defaultMaxDevices, 1);
    await s.setDefaultMaxDevices(3);
    expect(s.defaultMaxDevices, 3);
    expect(AdminServer.pcIdOf({'hw': 'bad'}), '');
    expect(AdminServer.pcIdOf({'deviceId': 'abcdef0123456789'}), 'ID-abcdef0123456789');
  });
}
