import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';

/// 6차 반복 테스트(새 패턴: 무작위 연산열 퍼즈).
/// 고정 시드로 enroll·member_status·group_exists·healthz·잘못된 요청과
/// 서버측 그룹 생성/허용/차단/삭제를 뒤섞어 길게 던진다.
/// 어떤 순서가 와도 5xx·예외·끊김이 하나도 없어야 하고(연결오류 0 요구),
/// 마지막에 서버 상태가 일관돼야 한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Directory tmp;
  late AdminServer s;
  late String base;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_fuzz');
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
  Future<http.Response> enroll(String g, String dev) => http.post(
      Uri.parse('$base/api/enroll'),
      headers: hdr,
      body: jsonEncode({'group': g, 'deviceId': dev, 'name': 'dev-$dev'}));

  test('무작위 연산 300회 — 5xx·예외 0, 상태 일관', () async {
    final rnd = Random(20261222); // 고정 시드로 재현 가능
    final devices = <String>[];
    var worstStatus = 0;
    Object? caught;

    for (var i = 0; i < 300; i++) {
      try {
        switch (rnd.nextInt(10)) {
          case 0:
          case 1:
            final dev = 'd${rnd.nextInt(12)}';
            final r = await enroll(rnd.nextBool() ? '팀' : '없는팀', dev);
            if (r.statusCode == 200) devices.add(dev);
            worstStatus = max(worstStatus, r.statusCode);
            break;
          case 2:
            // 멤버 상태 폴링(실제 멤버 키 or 가짜 키)
            final keys = s.members.cast<Map>().map((m) => '${m['key']}').toList();
            final body = keys.isNotEmpty && rnd.nextBool()
                ? {'memberKey': keys[rnd.nextInt(keys.length)]}
                : {'memberKey': 'bogus-${rnd.nextInt(99)}'};
            final r = await http.post(Uri.parse('$base/api/member_status'),
                headers: hdr, body: jsonEncode(body));
            worstStatus = max(worstStatus, r.statusCode);
            break;
          case 3:
            final r = await http.post(Uri.parse('$base/api/group_exists'),
                headers: hdr,
                body: jsonEncode({'name': rnd.nextBool() ? '팀' : 'x'}));
            worstStatus = max(worstStatus, r.statusCode);
            break;
          case 4:
            final r = await http.get(Uri.parse('$base/healthz'));
            worstStatus = max(worstStatus, r.statusCode);
            break;
          case 5:
            // 깨진/빈 요청 주입
            final r = await http.post(Uri.parse('$base/api/enroll'),
                headers: hdr, body: rnd.nextBool() ? 'not json' : '{}');
            worstStatus = max(worstStatus, r.statusCode);
            break;
          case 6:
            // 가짜 토큰으로 보호된 API 접근
            final r = await http.get(Uri.parse('$base/api/me'),
                headers: {'authorization': 'Bearer nope-${rnd.nextInt(9)}'});
            worstStatus = max(worstStatus, r.statusCode);
            break;
          case 7:
            // 서버측: 대기 멤버 허용(그룹 없는 허용은 예외→무시)
            final pending = s.members
                .cast<Map>()
                .where((m) => m['status'] == 'pending')
                .toList();
            if (pending.isNotEmpty) {
              try {
                await s.setMemberAllowed(
                    '${pending[rnd.nextInt(pending.length)]['email']}', true);
              } catch (_) {/* 그룹 없는 허용 방어 — 정상 거절 */}
            }
            break;
          case 8:
            // 서버측: 아무 멤버나 차단
            final all = s.members.cast<Map>().toList();
            if (all.isNotEmpty) {
              await s.blockAccount(
                  '${all[rnd.nextInt(all.length)]['email']}', true);
            }
            break;
          case 9:
            // 서버측: 멤버 삭제(토큰 회전 경로)
            final all = s.members.cast<Map>().toList();
            if (all.isNotEmpty) {
              await s.deleteMember('${all[rnd.nextInt(all.length)]['email']}');
            }
            break;
        }
      } catch (e) {
        caught = e;
        break;
      }
    }

    expect(caught, isNull, reason: '퍼즈 중 예외/끊김: $caught');
    expect(worstStatus < 500, isTrue,
        reason: '5xx 발생(worst=$worstStatus) — 연결 오류 0 위반');

    // 서버가 살아있고 상태가 읽혀야 한다(일관성).
    final h = await http.get(Uri.parse('$base/healthz'));
    expect(h.statusCode, 200);
    expect((jsonDecode(h.body) as Map)['groupGate'], true);
    // 모든 멤버는 유효한 status 중 하나.
    for (final m in s.members.cast<Map>()) {
      expect(['pending', 'allowed', 'blocked'].contains(m['status']), isTrue);
    }
  });
}
