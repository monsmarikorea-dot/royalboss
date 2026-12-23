import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/group_auth.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeGoogle implements GoogleSignInProvider {
  FakeGoogle(this.email);
  int signIns = 0;
  @override
  String lastError = '';
  @override
  String email;
  @override
  Future<String?> signIn() async {
    signIns++;
    return email;
  }

  @override
  Future<void> signOut() async {}
}

/// 실제 관리 서버 + 실제 클라이언트 인증 코드로 처음부터 끝까지:
/// 그룹 이름으로 서버 찾기 → 신청 → 관리자 허용 → 토큰으로 접속 → 취소/차단/삭제 즉시 반영.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Directory tmp;
  late AdminServer s;
  late String base;
  late Settings st;
  late FakeGoogle g;
  late GroupAuth auth;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_e2e');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    s.googleVerify = (t) async => t.contains('@') ? t.toLowerCase() : null;
    await s.start(port: 0);
    base = 'http://127.0.0.1:${s.port}';
    SharedPreferences.setMockInitialValues({});
    st = await Settings.load();
    g = FakeGoogle('kim@gmail.com');
    // 서버 주소를 모르는 새 클라이언트: 후보(없는 주소 + 진짜)에서 그룹으로 찾는다.
    auth = GroupAuth(st, google: g, candidates: () async => ['http://127.0.0.1:1', base]);
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  Future<int> me() async =>
      (await http.get(Uri.parse('$base/api/me'), headers: {'authorization': 'Bearer ${st.accountToken}'})).statusCode;

  test('그룹 이름만으로 서버를 찾아 신청 → 허용 전에는 잠김·토큰 없음', () async {
    await s.createGroup('영업팀');
    expect(st.adminUrl, isEmpty);
    expect(await auth.signInAndEnroll('영업팀', device: 'PC-1'), 'pending');
    expect(st.adminUrl, base, reason: '주소 입력 없이 그룹으로 서버를 찾음');
    expect(auth.chatUnlocked, isFalse);
    expect(st.accountToken, isEmpty);
    expect(st.memberKey, isNotEmpty);
    final m = s.memberByEmail('kim@gmail.com')!;
    expect(m['ip'], isNotEmpty, reason: '관리자 목록에 IP가 찍힘');
    expect(m['device'], 'PC-1');
  });

  test('없는 그룹 이름이면 서버를 못 찾고 안내', () async {
    await s.createGroup('영업팀');
    await expectLater(auth.signInAndEnroll('없는팀'), throwsA(contains('찾지 못했습니다')));
    expect(g.signIns, 0, reason: '서버를 못 찾으면 구글 로그인 창을 띄우지 않음');
  });

  test('관리자 허용 → 재로그인 없이 열리고, 받은 토큰으로 서버 접속', () async {
    await s.createGroup('영업팀');
    await auth.signInAndEnroll('영업팀');
    await s.setMemberAllowed('kim@gmail.com', true);
    expect(await auth.refreshStatus(), 'allowed');
    expect(g.signIns, 1, reason: '상태 확인은 구글 재로그인 없이');
    expect(auth.chatUnlocked, isTrue);
    expect(st.accountToken, isNotEmpty);
    expect(st.groupId, isNotEmpty);
    expect(await me(), 200);
  });

  test('허용 취소·차단·삭제는 서버에서 즉시 막히고 클라이언트도 잠김', () async {
    await s.createGroup('영업팀');
    await auth.signInAndEnroll('영업팀');
    await s.setMemberAllowed('kim@gmail.com', true);
    await auth.refreshStatus();
    final old = st.accountToken;

    await s.setMemberAllowed('kim@gmail.com', false);
    expect(await me(), 401, reason: '클라이언트가 모르는 사이에도 서버가 거절');
    expect(await auth.refreshStatus(), 'pending');
    expect(auth.chatUnlocked, isFalse);
    expect(st.accountToken, isEmpty);

    await s.setMemberAllowed('kim@gmail.com', true);
    await auth.refreshStatus();
    expect(st.accountToken, isNot(old), reason: '다시 허용하면 새 토큰(옛 토큰은 죽음)');
    expect(await me(), 200);

    await s.blockAccount('kim@gmail.com', true);
    expect(await me(), 401);
    expect(await auth.refreshStatus(), 'blocked');
    expect(auth.lockReason, contains('차단'));

    await s.deleteMember('kim@gmail.com');
    expect(await auth.refreshStatus(), 'none');
    expect(auth.chatUnlocked, isFalse);
  });

  test('그룹이 있는 서버는 로그인 전에도 잠금을 알린다 / 그룹이 없으면 열림', () async {
    st.adminUrl = base;
    // 구글 확인이 켜진 서버는 그룹이 없어도 모든 클라이언트를 잠근다(12/23 요구: 설치 때 구글 계정 확인).
    expect(await auth.refreshGate(), isTrue);
    expect(auth.chatUnlocked, isFalse);
    // 구글 확인이 꺼져 있고 그룹도 없으면 기존대로 열림.
    s.googleVerify = null;
    expect(await auth.refreshGate(), isFalse);
    expect(auth.chatUnlocked, isTrue, reason: '그룹도 구글 확인도 안 쓰는 서버는 기존대로');
    await s.createGroup('영업팀');
    expect(await auth.refreshGate(), isTrue);
    expect(auth.chatUnlocked, isFalse, reason: '신청조차 안 한 클라이언트도 잠김');
  });

  test('그룹 업데이트 시작 → 그 그룹의 허용된 클라이언트만 신호를 받음', () async {
    final a = await s.createGroup('영업팀');
    final b = await s.createGroup('개발팀');
    await auth.signInAndEnroll('영업팀');
    await s.startGroupUpdate('${b['id']}');
    await auth.refreshStatus(build: 5);
    expect(auth.updateReady, isFalse, reason: '대기 중 + 다른 그룹');
    await s.startGroupUpdate('${a['id']}');
    await auth.refreshStatus(build: 5);
    expect(auth.updateReady, isFalse, reason: '내 그룹이어도 허용 전에는 받지 않음');
    await s.setMemberAllowed('kim@gmail.com', true);
    await auth.refreshStatus(build: 5);
    expect(auth.updateReady, isTrue);
  });

  test('구글 멤버 계정은 비밀번호 로그인으로 들어올 수 없다', () async {
    await s.createGroup('영업팀');
    await auth.signInAndEnroll('영업팀');
    await s.setMemberAllowed('kim@gmail.com', true);
    await auth.refreshStatus();
    for (final pw in ['', 'kim@gmail.com', 'password']) {
      final r = await http.post(Uri.parse('$base/api/login'),
          headers: {'content-type': 'application/json'}, body: jsonEncode({'account': 'g:kim@gmail.com', 'password': pw}));
      expect(r.statusCode, isNot(200));
    }
  });
}
