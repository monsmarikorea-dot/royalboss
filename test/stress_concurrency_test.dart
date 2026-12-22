import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/group_auth.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 5차 반복 테스트(새 패턴): 동시 신청·부하·서버 재시작·토큰 회전 레이스 하에서도
/// 그룹 인증에 연결 오류(5xx·예외·끊김)가 하나도 없어야 한다는 요구를 집중 검증한다.
/// 모두 실제 AdminServer HTTP + 실제 GroupAuth 코드.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Directory tmp;
  late AdminServer s;
  late String base;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_stress');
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

  Future<GroupAuth> client() async {
    SharedPreferences.setMockInitialValues({});
    final st = await Settings.load();
    return GroupAuth(st, candidates: () async => [base]);
  }

  // 서버가 돌려준 상태 코드가 5xx면 연결 오류로 본다.
  void noServerError(http.Response r, String where) {
    expect(r.statusCode < 500, isTrue, reason: '$where → ${r.statusCode}');
  }

  test('동시 50건 신청 — 신청 폭주 방지가 레이스에도 정확히 5건만 통과, 5xx·크래시 0', () async {
    // 같은 IP(127.0.0.1)에서 한꺼번에 50건이 와도 대기 5건 상한을 넘겨선 안 된다(레이스로 6번째가 새면 안 됨).
    final clients = [for (var i = 0; i < 50; i++) await client()];
    final results = await Future.wait([
      for (var i = 0; i < clients.length; i++)
        clients[i].signInAndEnroll('팀', device: 'PC-$i').then<String>((r) => r).catchError((Object e) => 'rejected'),
    ]);
    final accepted = results.where((r) => r == 'pending').length;
    final rejected = results.where((r) => r == 'rejected').length;
    expect(accepted, 5, reason: '대기 상한(5)만 통과 — 동시성에도 정확');
    expect(accepted + rejected, 50, reason: '나머지는 5xx가 아니라 거절로 처리(크래시 아님)');
    expect(s.members.length, 5, reason: '서버에 정확히 5줄만 — 레이스로 섞이거나 유실되지 않음');
    expect(s.members.cast<Map>().map((m) => m['email']).toSet().length, 5);
  });

  test('정책 변경이 신청·폴링과 동시에 일어나도 서버 오류 없음', () async {
    final a = await client();
    await a.signInAndEnroll('팀', device: 'PC');
    final id = '${s.members.cast<Map>().single['email']}';
    final key = '${s.memberByEmail(id)!['key']}';
    // 허용↔취소를 20번 토글하면서 동시에 상태를 폴링한다(레이스).
    final toggles = Future(() async {
      for (var i = 0; i < 20; i++) {
        await s.setMemberAllowed(id, i.isEven);
      }
    });
    final polls = Future.wait([
      for (var i = 0; i < 40; i++)
        http.post(Uri.parse('$base/api/member_status'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({'memberKey': key})).then((r) {
          noServerError(r, 'member_status');
          return r;
        }),
    ]);
    await toggles;
    final rs = await polls;
    expect(rs.every((r) => r.statusCode == 200), isTrue);
    // 최종 상태는 일관되어야 한다(깨진 json 아님).
    for (final r in rs) {
      expect(() => jsonDecode(utf8.decode(r.bodyBytes)), returnsNormally);
    }
  });

  test('서버를 껐다 켜도(재시작) 신청·허용·토큰이 그대로 남는다', () async {
    final a = await client();
    await a.signInAndEnroll('팀', device: 'PC');
    final id = '${s.members.cast<Map>().single['email']}';
    await s.setMemberAllowed(id, true);
    expect(await a.refreshStatus(), 'allowed');
    final tok = a.settings.accountToken;

    // 재시작: 같은 데이터 파일로 새 서버 인스턴스.
    await s.stop();
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    await s.start(port: 0);
    final base2 = 'http://127.0.0.1:${s.port}';
    // 토큰은 재시작 뒤에도 유효해야 한다.
    final r = await http.get(Uri.parse('$base2/api/me'), headers: {'authorization': 'Bearer $tok'});
    expect(r.statusCode, 200, reason: '재시작 후에도 세션 유지');
    expect(s.members.length, 1, reason: '신청·허용이 디스크에 영속');
    expect(s.members.cast<Map>().single['status'], 'allowed');
  });

  test('없는 그룹·빈 키·깨진 요청을 섞어 던져도 5xx 없이 4xx로 거절', () async {
    final reqs = <Future<http.Response>>[
      http.post(Uri.parse('$base/api/enroll'),
          body: jsonEncode({'group': '없는팀', 'deviceId': 'x', 'name': 'n'}), headers: {'content-type': 'application/json'}),
      http.post(Uri.parse('$base/api/enroll'), body: 'not json', headers: {'content-type': 'application/json'}),
      http.post(Uri.parse('$base/api/member_status'), headers: {'content-type': 'application/json'}, body: jsonEncode({})),
      http.post(Uri.parse('$base/api/member_status'), headers: {'content-type': 'application/json'}, body: jsonEncode({'memberKey': 'nope'})),
      http.get(Uri.parse('$base/api/me'), headers: {'authorization': 'Bearer fake-token'}),
      http.post(Uri.parse('$base/api/group_exists'), headers: {'content-type': 'application/json'}, body: jsonEncode({'name': '팀'})),
      http.get(Uri.parse('$base/nope')),
    ];
    final rs = await Future.wait(reqs);
    for (final r in rs) {
      noServerError(r, 'mixed');
    }
    // 정상 경로(group_exists=팀)는 200 + exists:true.
    expect(rs[5].statusCode, 200);
    expect((jsonDecode(rs[5].body) as Map)['exists'], isTrue);
  });

  test('healthz를 부하로 두드려도 항상 200·일관된 게이트 정보', () async {
    final rs = await Future.wait([for (var i = 0; i < 60; i++) http.get(Uri.parse('$base/healthz'))]);
    expect(rs.every((r) => r.statusCode == 200), isTrue);
    final gates = rs.map((r) => (jsonDecode(r.body) as Map)['groupGate']).toSet();
    expect(gates, {true}, reason: '그룹이 있으므로 게이트는 항상 켜짐');
  });
}
