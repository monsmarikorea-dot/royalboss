import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/admin/admin_server.dart';

/// 회사 저장 위치: NAS 쓰기 확인, 회사 그룹에만 적용, 사용자 PC에는 접속 정보가 가지 않음.
void main() {
  late Directory tmp;
  late AdminServer s;
  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_co');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  test('NAS: 쓰기 확인 전에는 쓰지 않고, 확인되면 회사 그룹 멤버에게만 이름·종류만 알린다', () async {
    final g = await s.createGroup('개발팀');
    final other = await s.createGroup('외부');
    final nas = Directory('${tmp.path}/nas')..createSync();
    await s.setCompany(name: '몬스마리', storage: 'nas', nasPath: nas.path, groups: ['${g['id']}', 'nope']);
    expect(s.companyGroups, ['${g['id']}'], reason: '없는 그룹은 빠짐');
    expect(s.companyReady, false, reason: '쓰기 확인 전');
    await s.testNasPath();
    expect(s.companyReady, true);
    expect(nas.listSync(), isEmpty, reason: '확인용 파일은 지운다');
    final m = {'groupId': g['id']};
    expect(s.companyFor(m), {'name': '몬스마리', 'storage': 'nas'});
    expect(s.companyFor({'groupId': other['id']}), isNull);
    // 경로를 바꾸면 다시 확인해야 한다.
    await s.setCompany(nasPath: '${tmp.path}/없는폴더');
    expect(s.companyReady, false);
    await expectLater(s.testNasPath(), throwsStateError);
  });

  test('회사 구글 드라이브: 연결 정보는 서버에만, 멤버에게는 종류만', () async {
    final g = await s.createGroup('영업');
    await s.setCompany(name: 'ACME', storage: 'drive', groups: ['${g['id']}']);
    expect(s.companyReady, false);
    await s.setCompanyDrive('Boss@Company.com', 'refresh-xyz');
    expect(s.companyReady, true);
    final info = s.companyFor({'groupId': g['id']})!;
    expect(info.toString().contains('refresh'), false);
    expect(info['storage'], 'drive');
  });
}
