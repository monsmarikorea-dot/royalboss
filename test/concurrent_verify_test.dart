// 6회차(동시성): 여러 클라이언트가 한꺼번에 구글 확인을 신청하고, 그 사이 관리자가 메뉴를 바꾼다.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/frame_menus.dart';

import 'support/net.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  test('40명이 동시에 그룹 이름 없이 신청해도 기본 그룹은 하나, 사람마다 한 줄, 오류 0', () async {
    final tmp = Directory.systemTemp.createTempSync('rb_cv');
    final s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    s.googleVerify = (t) async => t.contains('@') ? t.toLowerCase() : null;
    await s.start(port: 0);
    addTearDown(() async {
      await s.stop();
      tmp.deleteSync(recursive: true);
    });
    final base = 'http://127.0.0.1:${s.port}';
    Future<http.Response> post(String path, Map body) =>
        http.post(Uri.parse('$base$path'), headers: {'content-type': 'application/json'}, body: jsonEncode(body));

    final rs = await Future.wait([
      for (var i = 0; i < 40; i++)
        post('/api/enroll', {'idToken': 'user${i % 20}@gmail.com', 'groupName': '', 'device': 'PC-$i', 'hw': 'HW-0000-0000-0000-${(i % 20).toRadixString(16).padLeft(4, '0').toUpperCase()}'}),
    ]);
    expect(rs.map((r) => r.statusCode).toSet(), {200}, reason: rs.where((r) => r.statusCode != 200).map((r) => r.body).take(3).join('\n'));
    expect(s.groups.values.cast<Map>().where((g) => g['name'] == AdminServer.defaultGroupName).length, 1);
    expect(s.members.length, 20, reason: '같은 구글 계정으로 두 번 신청해도 한 줄');
    expect(s.members.cast<Map>().every((m) => m['groupName'] == AdminServer.defaultGroupName && '${m['groupId']}'.isNotEmpty), true);

    // 허용 + 메뉴 변경 + 상태 확인을 한꺼번에.
    final keys = [for (final r in rs.take(20)) (jsonDecode(r.body) as Map)['memberKey'] as String];
    await Future.wait([
      for (var i = 0; i < 20; i++) s.setMemberAllowed('user$i@gmail.com', true),
    ]);
    await Future.wait([
      for (final k in keys) post('/api/member_status', {'memberKey': k, 'device': 'PC', 'build': 1}),
      for (var i = 0; i < 20; i++) s.setFrameMenus('g:user$i@gmail.com', FrameMenus.frames[i % 5], [FrameMenus.menus[i % 5]]),
    ]);
    for (var i = 0; i < 20; i++) {
      final perms = (s.accounts['g:user$i@gmail.com'] as Map)['perms'] as Map;
      expect(FrameMenus.clean(perms['frameMenus']), {FrameMenus.frames[i % 5]: [FrameMenus.menus[i % 5]]});
    }
    // 저장 파일이 깨지지 않았다: 다시 읽어도 같다.
    final again = AdminServer(File('${tmp.path}/admin.json'));
    await again.load();
    expect(again.members.length, 20);
    expect(again.accounts.length, 20);
  });
}
