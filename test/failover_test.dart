import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/group_auth.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 7차 반복 테스트(새 패턴: 다중 서버 페일오버 + 후보 순서 뒤섞기).
/// 같은 그룹을 가진 관리 서버가 여러 대일 때, 일부가 죽거나 후보 주소 순서가
/// 뒤섞여도 클라이언트(GroupAuth.locateServer)는 살아있는 서버를 찾아 붙어야 하고,
/// 죽은 주소에서 연결 오류(예외)로 흐름이 끊기면 안 된다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Directory tmp;
  late AdminServer a;
  late AdminServer b;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_failover');
    a = AdminServer(File('${tmp.path}/a.json'));
    b = AdminServer(File('${tmp.path}/b.json'));
    await a.load();
    await b.load();
    await a.start(port: 0);
    await b.start(port: 0);
    await a.createGroup('팀');
    await b.createGroup('팀');
  });
  tearDown(() async {
    await a.stop();
    await b.stop();
    tmp.deleteSync(recursive: true);
  });

  Future<GroupAuth> client(List<String> Function() cands) async {
    SharedPreferences.setMockInitialValues({});
    final st = await Settings.load();
    return GroupAuth(st, candidates: () async => cands());
  }

  const dead = 'http://127.0.0.1:1'; // 아무도 안 듣는 주소(연결 거부)

  test('죽은 주소가 앞에 있어도 살아있는 서버를 찾는다', () async {
    final ga = await client(() => [dead, 'http://127.0.0.1:${a.port}']);
    final ok = await ga.locateServer('팀');
    expect(ok, isTrue);
    expect(ga.settings.adminUrl, 'http://127.0.0.1:${a.port}');
  });

  test('붙어 있던 서버가 죽으면 다른 서버로 페일오버', () async {
    final live = <String>['http://127.0.0.1:${a.port}', 'http://127.0.0.1:${b.port}'];
    final ga = await client(() => [dead, ...live]);
    expect(await ga.locateServer('팀'), isTrue);
    final first = ga.settings.adminUrl;
    expect(first, 'http://127.0.0.1:${a.port}');

    // A를 내린다 → 같은 후보 목록에서 B로 넘어가야 한다.
    await a.stop();
    final ok2 = await ga.locateServer('팀');
    expect(ok2, isTrue);
    expect(ga.settings.adminUrl, 'http://127.0.0.1:${b.port}',
        reason: 'A가 죽었으니 B로 페일오버해야 함');
  });

  test('후보 순서를 매번 뒤섞어도 항상 살아있는 서버에 붙는다', () async {
    final rnd = Random(7);
    for (var i = 0; i < 12; i++) {
      final cands = [dead, 'http://127.0.0.1:${a.port}', 'http://127.0.0.1:${b.port}']
        ..shuffle(rnd);
      final ga = await client(() => cands);
      final ok = await ga.locateServer('팀');
      expect(ok, isTrue, reason: '순서 $cands 에서도 찾아야 함');
      expect([a.port, b.port].map((p) => 'http://127.0.0.1:$p').contains(ga.settings.adminUrl), isTrue);
    }
  });

  test('없는 그룹은 어느 서버에서도 못 찾고, 그래도 예외 없이 false', () async {
    final ga = await client(() => [dead, 'http://127.0.0.1:${a.port}', 'http://127.0.0.1:${b.port}']);
    final ok = await ga.locateServer('없는팀');
    expect(ok, isFalse);
  });
}
