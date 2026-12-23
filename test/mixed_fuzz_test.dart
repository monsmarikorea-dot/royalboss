// 3회차(뒤섞기): 관리자 조작(메뉴 열기·허용·취소·차단)과 클라이언트 동작(확인·프레임 전환)을 무작위 순서로
// 300번 섞어도 클라이언트가 보는 것이 서버 상태와 항상 일치하고, 서버가 오류를 내지 않는다.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/frame_menus.dart';
import 'package:royalboss/core/group_auth.dart';
import 'package:royalboss/core/policy.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/net.dart';

class FakeGoogle implements GoogleSignInProvider {
  FakeGoogle(this.email);
  @override
  String email;
  @override
  String get lastError => '';
  @override
  Future<String?> signIn() async => email;
  @override
  Future<void> signOut() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  test('관리자 조작과 클라이언트 동작을 무작위로 300번 섞는다', () async {
    final tmp = Directory.systemTemp.createTempSync('rb_mix');
    final s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    s.googleVerify = (t) async => t.contains('@') ? t.toLowerCase() : null;
    await s.start(port: 0);
    addTearDown(() async {
      await s.stop();
      tmp.deleteSync(recursive: true);
    });
    SharedPreferences.setMockInitialValues({});
    final st = await Settings.load();
    final auth = GroupAuth(st, google: FakeGoogle('kim@gmail.com'), candidates: () async => ['http://127.0.0.1:${s.port}']);
    final pol = Policy(st);
    expect(await auth.findVerifyServer(), true);
    await auth.signInAndEnroll('', device: 'PC-1', hw: 'HW-0000-1111-2222-3333');

    final r = Random(1223);
    const id = 'g:kim@gmail.com';
    for (var i = 0; i < 300; i++) {
      final op = r.nextInt(8);
      switch (op) {
        case 0:
          await s.setMemberAllowed('kim@gmail.com', true);
        case 1:
          await s.setMemberAllowed('kim@gmail.com', false);
        case 2:
          await s.blockAccount('kim@gmail.com', r.nextBool());
        case 3:
        case 4:
          if (s.accounts.containsKey(id)) {
            final f = FrameMenus.frames[r.nextInt(FrameMenus.frames.length)];
            final m = r.nextInt(4) == 0 ? null : [for (final x in FrameMenus.menus) if (r.nextBool()) x];
            await s.setFrameMenus(id, f, m);
          }
        case 5:
          st.frameMain = ['claude', 'gemini', 'openai', 'free', ''][r.nextInt(5)];
        default:
          break;
      }
      // 클라이언트의 1분 주기 확인과 같은 순서.
      await auth.refreshStatus(device: 'PC-1', hw: 'HW-0000-1111-2222-3333');
      if (pol.connected) await pol.sync();

      final m = s.memberByEmail('kim@gmail.com')!;
      final allowed = m['status'] == 'allowed';
      expect(auth.chatUnlocked, allowed, reason: '$i: 허용 상태와 잠금이 어긋남 (${m['status']})');
      expect(st.accountToken.isNotEmpty, allowed, reason: '$i: 허용이 아니면 접속 토큰이 없어야 함');
      if (allowed) {
        final server = FrameMenus.clean(((s.accounts[id] as Map)['perms'] as Map)['frameMenus']);
        expect(st.frameMenus, server, reason: '$i: 메뉴 설정이 서버와 다름');
      }
      for (final f in ['claude', 'gemini', 'openai', 'free', '']) {
        expect(FrameMenus.open(st.frameMenus, f, 'chat'), true);
        expect(FrameMenus.open(st.frameMenus, f, 'settings'), true);
      }
      expect(m['device'], 'PC-1');
      expect(m['hw'], 'HW-0000-1111-2222-3333');
    }
    expect(s.members.length, 1, reason: '같은 계정이 여러 번 생기지 않는다');
  });
}
