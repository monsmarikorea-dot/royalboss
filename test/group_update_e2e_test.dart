import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 그룹 단위 업데이트: 관리자가 '업데이트 시작' → 그 그룹의 허용된 클라이언트 앱이
/// 다음 확인 때 스스로 설치를 시작한다(실제 서버 + 실제 앱 상태, 설치기만 대역).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Directory tmp;
  late AdminServer s;
  late AppState app;
  late Map sales, dev;
  var installs = 0;
  String? available;

  setUp(() async {
    installs = 0;
    available = '1.3.0';
    tmp = Directory.systemTemp.createTempSync('rb_gupd');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    await s.start(port: 0);
    sales = await s.createGroup('영업팀');
    dev = await s.createGroup('개발팀');
    final m = await s.enroll('kim@gmail.com', '영업팀', device: 'PC-1', ip: '10.0.0.5');
    SharedPreferences.setMockInitialValues({});
    app = await AppState.create();
    app.settings
      ..adminUrl = 'http://127.0.0.1:${s.port}'
      ..googleEmail = 'kim@gmail.com'
      ..memberKey = '${m['key']}';
    app
      ..groupUpdateCheck = (() async => available)
      ..groupUpdateInstall = () async {
        installs++;
        return '설치 완료';
      };
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  test('내 그룹에 업데이트 시작 → 자동 설치 1회, 같은 버전은 다시 시도하지 않음', () async {
    await s.setMemberAllowed('kim@gmail.com', true);
    await app.groupRefresh();
    expect(installs, 0, reason: '시작 전에는 설치 안 함');
    await s.startGroupUpdate('${sales['id']}');
    await app.groupRefresh();
    expect(installs, 1);
    expect(app.notice, '설치 완료');
    await app.groupRefresh();
    await app.groupRefresh();
    expect(installs, 1, reason: '1분마다 확인해도 같은 버전은 한 번만');
    available = '1.3.1';
    await app.groupRefresh();
    expect(installs, 2, reason: '더 새 버전이 나오면 다시 설치');
  });

  test('다른 그룹의 업데이트는 받지 않음', () async {
    await s.setMemberAllowed('kim@gmail.com', true);
    await s.startGroupUpdate('${dev['id']}');
    await app.groupRefresh();
    expect(installs, 0);
  });

  test('허용 전이거나 차단된 계정은 받지 않음', () async {
    await s.startGroupUpdate('${sales['id']}');
    await app.groupRefresh();
    expect(installs, 0, reason: '대기 중');
    expect(app.chatUnlocked, isFalse);
    await s.setMemberAllowed('kim@gmail.com', true);
    await s.blockAccount('kim@gmail.com', true);
    await app.groupRefresh();
    expect(installs, 0, reason: '차단');
  });

  test('새 버전 파일이 없으면 설치를 시작하지 않음', () async {
    available = null;
    await s.setMemberAllowed('kim@gmail.com', true);
    await s.startGroupUpdate('${sales['id']}');
    await app.groupRefresh();
    expect(installs, 0);
  });

  test('허용되면 앱이 관리 서버에 계정으로 붙는다(권한 동기화)', () async {
    await s.setMemberAllowed('kim@gmail.com', true);
    await app.groupRefresh();
    expect(app.chatUnlocked, isTrue);
    expect(app.policy.connected, isTrue);
    expect(app.policy.status, contains('kim@gmail.com'));
  });
}
