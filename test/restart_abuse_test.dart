// 5회차: 껐다 켜기·서버 끊김·악의적 입력.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/app/app_state.dart';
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

  late Directory tmp;
  late AdminServer s;
  late String base;
  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_ra');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    s.googleVerify = (t) async => t.contains('@') ? t.toLowerCase() : null;
    await s.start(port: 0);
    base = 'http://127.0.0.1:${s.port}';
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  test('앱을 껐다 켜도 잠금·메뉴 제한이 그대로이고, 서버가 꺼져 있어도 풀리지 않는다', () async {
    var st = await Settings.load();
    final auth = GroupAuth(st, google: FakeGoogle('kim@gmail.com'), candidates: () async => [base]);
    await auth.findVerifyServer();
    await auth.signInAndEnroll('', device: 'PC-1');
    await s.setMemberAllowed('kim@gmail.com', true);
    await auth.refreshStatus();
    await s.setFrameMenus('g:kim@gmail.com', 'claude', ['usage']);
    await Policy(st).sync();
    await st.save();
    expect(st.frameMenus, {'claude': ['usage']});

    // 서버가 꺼진 상태에서 앱을 다시 켠다(저장된 값만으로 시작).
    await s.stop();
    final a = await AppState.create();
    expect(a.settings.frameMenus, {'claude': ['usage']}, reason: '메뉴 제한은 저장돼 있어야 함');
    a.settings.frameMain = 'claude';
    expect(a.menuOpen('projects'), false);
    expect(a.menuOpen('usage'), true);
    expect(a.chatUnlocked, true, reason: '이미 허용된 사람은 서버가 잠깐 꺼져도 계속 쓴다');
    await Policy(a.settings).sync(); // 연결 실패
    expect(a.settings.frameMenus, {'claude': ['usage']}, reason: '연결 실패로 제한이 풀리면 안 됨');

    // 아직 허용받지 못한 사람은 서버가 꺼져도 잠긴 채다.
    SharedPreferences.setMockInitialValues({});
    st = await Settings.load()
      ..adminUrl = base
      ..groupGateEnabled = true
      ..googleRequired = true
      ..memberStatus = 'pending';
    await st.save();
    final b = await AppState.create();
    expect(b.chatUnlocked, false);
    await b.groupRefresh().catchError((_) => '');
    expect(b.chatUnlocked, false);
    await s.start(port: 0);
  });

  test('악의적 입력: 가짜 토큰·거대한 값·이상한 모양을 보내도 서버가 죽지 않고 목록이 더럽혀지지 않는다', () async {
    Future<http.Response> post(String path, Object body) =>
        http.post(Uri.parse('$base$path'), headers: {'content-type': 'application/json'}, body: body is String ? body : jsonEncode(body));
    final big = 'A' * 200000;
    final attacks = <(String, Object)>[
      ('/api/enroll', {'idToken': 'not-an-email', 'groupName': ''}),
      ('/api/enroll', {'idToken': '', 'device': big, 'hw': big}),
      ('/api/enroll', {'deviceId': 'abc', 'groupName': '기본', 'device': 'PC'}), // 구글이 켜져 있는데 구글 없이 신청
      ('/api/enroll', '{"idToken": ['),
      ('/api/enroll', '[]'),
      ('/api/member_status', {'memberKey': big}),
      ('/api/member_status', {'memberKey': {'a': 1}, 'hw': ['x']}),
      ('/api/member_status', {'idToken': null, 'device': 12345}),
      ('/admin/api/frame_menus', {'account': 'g:kim@gmail.com', 'frame': 'free', 'menus': []}),
      ('/api/me', {}),
    ];
    for (final (path, body) in attacks) {
      final r = await post(path, body);
      expect(r.statusCode, lessThan(500), reason: '$path ${'$body'.substring(0, '$body'.length.clamp(0, 60))} → ${r.statusCode}');
    }
    expect(s.members, isEmpty, reason: '확인되지 않은 신청은 하나도 등록되지 않는다');
    expect(s.accounts, isEmpty);

    // 정상 신청 뒤: 남의 memberKey 없이 다른 사람의 기기 정보를 바꿀 수 없다.
    final ok = jsonDecode((await post('/api/enroll', {'idToken': 'kim@gmail.com', 'groupName': '', 'device': 'PC-1', 'hw': 'HW-AAAA-BBBB-CCCC-DDDD'})).body) as Map;
    await post('/api/member_status', {'memberKey': 'guess', 'device': 'HACKED', 'hw': 'HW-0000-0000-0000-0000'});
    expect(s.memberByEmail('kim@gmail.com')!['device'], 'PC-1');
    // 아주 긴 PC 이름은 잘라서 저장한다.
    await post('/api/member_status', {'memberKey': ok['memberKey'], 'device': 'N' * 5000});
    expect('${s.memberByEmail('kim@gmail.com')!['device']}'.length, lessThanOrEqualTo(80));
    // 서버는 계속 정상.
    expect((await http.get(Uri.parse('$base/healthz'))).statusCode, 200);
    expect(FrameMenus.clean(null), isEmpty);
  });
}
