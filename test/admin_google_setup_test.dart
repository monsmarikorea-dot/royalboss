import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';

import 'support/net.dart';

/// 관리자 서버: 구글 계정으로 설치(OTP 없음) + 복구 메일 코드로 웹 콘솔 로그인.
void main() {
  setUpAll(() => HttpOverrides.global = LoopbackOnly());
  late Directory tmp;
  late AdminServer s;
  late String base;
  final sent = <String>[];

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('rb_gs');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    s.mailSender = (smtp, to, subject, body) async => sent.add(body);
    await s.start(port: 0);
    base = 'http://127.0.0.1:${s.port}';
    sent.clear();
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  Future<http.Response> post(String p, [Map? b]) =>
      http.post(Uri.parse('$base$p'), headers: {'content-type': 'application/json'}, body: jsonEncode(b ?? {}));

  test('구글 계정으로 설치하면 비밀번호·OTP 없이 설정 완료, 다른 계정으로는 못 바꿈', () async {
    expect(s.isSetUp, false);
    await s.setupAdminGoogle('Boss@Gmail.com');
    expect(s.isSetUp, true);
    expect(s.adminGoogleEmail, 'boss@gmail.com');
    expect(s.admin.containsKey('totp'), false);
    expect(s.checkAdmin('', ''), false, reason: '비밀번호 로그인은 없음');
    await s.setupAdminGoogle('boss@gmail.com'); // 같은 계정은 다시 해도 됨
    await expectLater(s.setupAdminGoogle('other@gmail.com'), throwsStateError);
    await s.setAdminDriveToken('rt-1');
    expect(File('${tmp.path}/admin.json').readAsStringSync().contains('rt-1'), true, reason: '서버 파일에만');
    expect((await http.get(Uri.parse('$base/healthz'))).body.contains('rt-1'), false);
  });

  test('구글 계정 관리자는 복구 메일 8자리 코드가 곧 웹 콘솔 로그인(비밀번호 다시 정하기 없음)', () async {
    await s.setupAdminGoogle('boss@gmail.com');
    await s.setRecovery(email: 'owner@example.com', host: 'smtp.example.com', port: 587, user: 'owner@example.com', pass: 'x');
    expect((await post('/admin/api/recover_send')).statusCode, 200);
    final code = RegExp(r'\b\d{8}\b').firstMatch(sent.single)!.group(0)!;
    final l = await post('/admin/api/recover_login', {'code': code});
    expect(l.statusCode, 200);
    expect(jsonDecode(l.body)['mustReset'], false);
  });

  test('비밀번호로 임시 시작하면 OTP 없이 비밀번호만으로 로그인', () async {
    await s.setupAdmin('a long password 12');
    expect(s.admin.containsKey('totp'), false);
    final r = await post('/admin/api/login', {'password': 'a long password 12', 'code': ''});
    expect(r.statusCode, 200);
    expect((await post('/admin/api/login', {'password': 'wrong one here', 'code': ''})).statusCode, 401);
  });
}
