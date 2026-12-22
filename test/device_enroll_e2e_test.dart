import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/group_auth.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 구글 로그인 없이 운영(이번 버전 기본): 그룹 이름으로 신청 → 관리자가 기기 이름·IP를 보고 허용.
/// 실제 서버 + 실제 클라이언트 인증 코드. 구글 대역 없음(스텁은 항상 실패 → 호출되면 테스트가 깨진다).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Directory tmp;
  late AdminServer s;
  late String base;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_dev');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    await s.start(port: 0);
    base = 'http://127.0.0.1:${s.port}';
    await s.createGroup('영업팀');
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  Future<(Settings, GroupAuth)> client() async {
    SharedPreferences.setMockInitialValues({});
    final st = await Settings.load();
    return (st, GroupAuth(st, candidates: () async => [base]));
  }

  test('그룹 이름만으로 신청 → 허용 → 열림 → 허용 끄면 즉시 잠김', () async {
    final (st, a) = await client();
    expect(await a.signInAndEnroll('영업팀', device: '김대리-PC'), 'pending');
    expect(st.googleRequired, isFalse);
    expect(a.chatUnlocked, isFalse);
    final m = s.members.cast<Map>().single;
    expect('${m['email']}', startsWith('김대리-pc#'), reason: '관리자 목록에 기기 이름으로 보임');
    expect(m['device'], '김대리-PC');
    expect(m['ip'], isNotEmpty);

    await s.setMemberAllowed('${m['email']}', true);
    expect(await a.refreshStatus(), 'allowed');
    expect(a.chatUnlocked, isTrue);
    final tok = st.accountToken;
    expect((await http.get(Uri.parse('$base/api/me'), headers: {'authorization': 'Bearer $tok'})).statusCode, 200);

    await s.setMemberAllowed('${m['email']}', false);
    expect((await http.get(Uri.parse('$base/api/me'), headers: {'authorization': 'Bearer $tok'})).statusCode, 401);
    expect(await a.refreshStatus(), 'pending');
    expect(a.chatUnlocked, isFalse);
  });

  test('같은 기기가 다시 신청해도 한 줄(허용 유지), 다른 기기는 같은 이름이어도 다른 줄', () async {
    final (st, a) = await client();
    await a.signInAndEnroll('영업팀', device: 'PC');
    final id = '${s.members.cast<Map>().single['email']}';
    await s.setMemberAllowed(id, true);
    expect(await a.signInAndEnroll('영업팀', device: 'PC'), 'allowed');
    expect(s.members.length, 1);
    final (_, b) = await client();
    await b.signInAndEnroll('영업팀', device: 'PC');
    expect(s.members.length, 2);
    expect(s.members.cast<Map>().where((m) => m['status'] == 'allowed').length, 1, reason: '이름을 흉내 내도 허용이 넘어가지 않음');
    expect(st.deviceId, isNotEmpty);
  });

  test('남의 기기 ID 앞자리(목록에 보이는 부분)만으로는 그 기기 행세를 할 수 없다', () async {
    final (_, a) = await client();
    await a.signInAndEnroll('영업팀', device: 'PC');
    final m = s.members.cast<Map>().single;
    await s.setMemberAllowed('${m['email']}', true);
    final shown = '${m['email']}'.split('#').last; // 관리자 화면에 보이는 8자
    final r = await http.post(Uri.parse('$base/api/enroll'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({'deviceId': '${shown}00000000aaaaaaaa', 'device': 'PC', 'groupName': '영업팀'}));
    final j = jsonDecode(r.body) as Map;
    expect(j['allowed'], isFalse);
    expect(j['session'], isNull);
  });

  test('없는 그룹·기기 정보 없는 신청은 목록에 쌓이지 않는다', () async {
    Future<int> post(Map b) async =>
        (await http.post(Uri.parse('$base/api/enroll'), headers: {'content-type': 'application/json'}, body: jsonEncode(b))).statusCode;
    expect(await post({'deviceId': 'a' * 32, 'device': 'x', 'groupName': '아무거나'}), 404);
    expect(await post({'deviceId': 'short', 'device': 'x', 'groupName': '영업팀'}), 400);
    expect(await post({'device': 'x', 'groupName': '영업팀'}), 400);
    expect(s.members, isEmpty);
  });

  test('한 주소에서 대기 신청은 5건까지만(목록 채우기 방지), 처리되면 다시 가능', () async {
    Future<int> post(int i) async => (await http.post(Uri.parse('$base/api/enroll'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({'deviceId': '${'$i'.padLeft(4, '0')}${'b' * 28}', 'device': 'pc$i', 'groupName': '영업팀'})))
        .statusCode;
    for (var i = 0; i < 5; i++) {
      expect(await post(i), 200);
    }
    expect(await post(5), 429);
    expect(await post(2), 200, reason: '이미 신청한 기기의 재확인은 막지 않음');
    expect(s.members.length, 5);
    await s.setMemberAllowed('${s.members.cast<Map>().first['email']}', true);
    expect(await post(5), 200);
  });

  test('차단·삭제도 구글 없는 방식에서 똑같이 동작', () async {
    final (_, a) = await client();
    await a.signInAndEnroll('영업팀', device: 'PC');
    final id = '${s.members.cast<Map>().single['email']}';
    await s.blockAccount(id, true);
    expect(await a.signInAndEnroll('영업팀', device: 'PC'), 'blocked', reason: '다시 신청해도 차단 유지');
    await s.deleteMember(id);
    expect(await a.refreshStatus(), 'none');
  });

  test('관리자가 나중에 구글 로그인을 켜면, 그때부터 새 신청은 구글이 필요하다', () async {
    final (st, a) = await client();
    await s.setGoogleOAuth('x.apps.googleusercontent.com', 'sec');
    await expectLater(a.signInAndEnroll('영업팀', device: 'PC'), throwsA(isA<String>()));
    expect(st.googleRequired, isTrue);
    expect(s.members, isEmpty);
  });
}
