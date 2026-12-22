import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';

/// 8차 반복 테스트(새 패턴: 장시간 소크 / 멱등·무한증가 방지).
/// 같은 기기가 반복 신청하고 상태를 오래 폴링해도 (1) 멤버가 중복 생성되지 않고,
/// (2) 감사 로그가 상한(2000) 안에서 유지되며, (3) 서버가 끝까지 응답한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Directory tmp;
  late AdminServer s;
  late String base;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_soak');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    await s.start(port: 0);
    base = 'http://127.0.0.1:${s.port}';
    await s.createGroup('팀');
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  const hdr = {'content-type': 'application/json'};

  test('같은 기기 반복 신청은 멤버를 중복 생성하지 않는다(멱등)', () async {
    for (var i = 0; i < 40; i++) {
      final r = await http.post(Uri.parse('$base/api/enroll'),
          headers: hdr,
          body: jsonEncode({'groupName': '팀', 'deviceId': 'device-aaaaaaaaaaaa', 'device': 'PC-A'}));
      expect(r.statusCode, 200);
    }
    final a = s.members.cast<Map>().where((m) => m['deviceId'] == 'device-aaaaaaaaaaaa').toList();
    expect(a.length, 1, reason: '같은 deviceId는 한 멤버로 유지돼야 함');
  });

  test('오래 폴링·반복 작업에도 감사 로그는 상한(2000) 안에서 유지', () async {
    // 멤버 하나 신청 후 키 확보
    final e = await http.post(Uri.parse('$base/api/enroll'),
        headers: hdr, body: jsonEncode({'groupName': '팀', 'deviceId': 'device-bbbbbbbbbbbb', 'device': 'PC-B'}));
    final key = '${(jsonDecode(e.body) as Map)['memberKey']}';

    // 감사 로그가 쌓이는 관리자 동작을 상한보다 많이 반복
    for (var i = 0; i < 2500; i++) {
      await s.setMemberAllowed('${s.members.cast<Map>().first['email']}', i.isEven);
    }
    expect(s.audit.length, lessThanOrEqualTo(2000), reason: '감사 로그 무한증가 방지');

    // 그 와중에도 멤버 상태 폴링은 계속 200
    for (var i = 0; i < 30; i++) {
      final r = await http.post(Uri.parse('$base/api/member_status'),
          headers: hdr, body: jsonEncode({'memberKey': key}));
      expect(r.statusCode, 200);
    }
    // 서버는 끝까지 건강
    final h = await http.get(Uri.parse('$base/healthz'));
    expect(h.statusCode, 200);
  });
}
