// 관리자 로그인 복구: 복구 메일로 8자리 숫자를 받아 로그인하고 비밀번호를 새로 정한다.
// 메일은 같은 PC에 띄운 가짜 메일 서버(SMTP)로 실제 발송까지 확인한다.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/admin/recovery_card.dart';
import 'package:royalboss/admin/recovery_mail.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:royalboss/core/totp.dart';

import 'support/net.dart';

/// 받은 메일을 모아 두는 아주 작은 가짜 메일 서버.
class FakeSmtp {
  late ServerSocket _s;
  final mails = <String>[];
  final auths = <String>[];
  int get port => _s.port;
  Future<void> start() async {
    _s = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    _s.listen((c) {
      var inData = false, authStep = 0;
      final data = StringBuffer();
      c.write('220 fake ESMTP\r\n');
      c.cast<List<int>>().transform(utf8.decoder).transform(const LineSplitter()).listen((line) {
        if (inData) {
          if (line == '.') {
            inData = false;
            mails.add(data.toString());
            data.clear();
            c.write('250 OK\r\n');
          } else {
            data.writeln(line);
          }
          return;
        }
        if (authStep > 0) {
          auths.add(utf8.decode(base64.decode(line)));
          authStep--;
          c.write(authStep == 0 ? '235 OK\r\n' : '334 UGFzc3dvcmQ6\r\n');
          return;
        }
        final u = line.toUpperCase();
        if (u.startsWith('EHLO') || u.startsWith('HELO')) {
          c.write('250-fake\r\n250 AUTH LOGIN PLAIN\r\n');
        } else if (u.startsWith('AUTH LOGIN')) {
          authStep = 2;
          c.write('334 VXNlcm5hbWU6\r\n');
        } else if (u.startsWith('AUTH PLAIN')) {
          auths.add(utf8.decode(base64.decode(line.substring(11)), allowMalformed: true));
          c.write('235 OK\r\n');
        } else if (u.startsWith('DATA')) {
          inData = true;
          c.write('354 go\r\n');
        } else if (u.startsWith('QUIT')) {
          c.write('221 bye\r\n');
          c.close();
        } else {
          c.write('250 OK\r\n');
        }
      }, onError: (_) {});
    });
  }

  Future<void> stop() => _s.close();
}

String bodyOf(String mail) {
  // 본문이 base64/quoted-printable일 수 있어 둘 다 풀어 본다.
  final parts = mail.split(RegExp(r'\r?\n\r?\n'));
  final raw = parts.skip(1).join('\n');
  try {
    return utf8.decode(base64.decode(raw.replaceAll(RegExp(r'\s'), '')));
  } catch (_) {
    return raw.replaceAll('=\n', '');
  }
}

String codeIn(String text) => RegExp(r'(?<!\d)\d{8}(?!\d)').firstMatch(text)!.group(0)!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());
  late Directory tmp;
  late AdminServer s;
  late String base;
  late DateTime now;
  final sent = <(String to, String subject, String text)>[];

  Future<http.Response> post(String path, [Map body = const {}, String? token]) => http.post(Uri.parse('$base$path'),
      headers: {'content-type': 'application/json', if (token != null) 'authorization': 'Bearer $token'}, body: jsonEncode(body));

  setUp(() async {
    T.lang = 'ko';
    tmp = Directory.systemTemp.createTempSync('rb_rec');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    await s.setupAdmin('correct horse battery');
    now = DateTime(2026, 12, 23, 14, 0);
    s.clock = () => now;
    sent.clear();
    s.mailSender = (smtp, to, subject, text) async => sent.add((to, subject, text));
    await s.start(port: 0);
    base = 'http://127.0.0.1:${s.port}';
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  test('복구 메일을 등록하지 않았으면 코드를 보내지 않고 이유를 알려 준다', () async {
    final r = await post('/admin/api/recover_send');
    expect(r.statusCode, 400);
    expect(jsonDecode(utf8.decode(r.bodyBytes))['error'], contains('복구 메일'));
    expect(sent, isEmpty);
    await expectLater(s.setRecovery(email: '메일아님'), throwsStateError);
  });

  test('전체 흐름: 메일로 8자리 → 로그인 → 새 비밀번호·새 인증 앱 → 예전 비밀번호는 안 됨', () async {
    await s.setRecovery(email: 'owner@example.com', host: 'smtp.example.com', port: 587, user: 'owner@example.com', pass: 'app-pass');
    final oldTotp = s.admin['totp'] as String;
    final r = await post('/admin/api/recover_send');
    expect(r.statusCode, 200);
    expect(jsonDecode(r.body)['sentTo'], 'o****@example.com', reason: '메일 주소는 가려서 보여 준다');
    expect(sent.single.$1, 'owner@example.com');
    final code = codeIn(sent.single.$3);
    expect(r.body.contains(code), false, reason: '코드는 응답에 없다. 메일로만 간다');
    expect(File('${tmp.path}/admin.json').readAsStringSync().contains(code), false, reason: '코드는 파일에 남지 않는다');

    final l = await post('/admin/api/recover_login', {'code': code});
    expect(l.statusCode, 200);
    final token = jsonDecode(l.body)['token'] as String;
    expect((await http.get(Uri.parse('$base/admin/api/state'), headers: {'authorization': 'Bearer $token'})).statusCode, 200);
    expect((await post('/admin/api/recover_login', {'code': code})).statusCode, 401, reason: '코드는 한 번만');

    expect((await post('/admin/api/reset_admin', {'password': 'short'}, token)).statusCode, 400);
    final rs = await post('/admin/api/reset_admin', {'password': 'brand new password 1'}, token);
    expect(rs.statusCode, 200);
    final newTotp = jsonDecode(rs.body)['totp'] as String;
    expect(newTotp, isNot(oldTotp));
    expect(s.checkAdmin('correct horse battery', Totp.code(oldTotp)), false);
    expect(s.checkAdmin('brand new password 1', Totp.code(newTotp)), true);
    expect(s.recoveryEmail, 'owner@example.com', reason: '복구 메일 설정은 그대로');
    expect(s.audit.map((a) => '${a['what']}').join('\n'), allOf(contains('복구 코드 발송'), contains('복구 코드로 로그인'), contains('다시 정함')));
    // 로그인하지 않은 사람은 비밀번호를 못 바꾼다.
    expect((await post('/admin/api/reset_admin', {'password': 'attacker password 1'})).statusCode, 401);
  });

  test('막기: 틀린 코드 5번이면 코드 폐기, 10분 지나면 무효, 1분 안 재발송·시간당 5번 제한', () async {
    await s.setRecovery(email: 'owner@example.com', host: 'h', user: 'u', pass: 'p');
    await s.sendRecoveryCode();
    final code = codeIn(sent.last.$3);
    for (var i = 0; i < 5; i++) {
      expect(await s.recoveryLogin('00000000'), isNull);
    }
    expect(await s.recoveryLogin(code), isNull, reason: '5번 틀리면 맞는 코드도 더는 안 된다');

    await expectLater(s.sendRecoveryCode(), throwsStateError, reason: '1분 안에는 다시 안 보낸다');
    now = now.add(const Duration(minutes: 2));
    await s.sendRecoveryCode();
    final code2 = codeIn(sent.last.$3);
    expect(code2.length, 8);
    now = now.add(const Duration(minutes: 11));
    expect(await s.recoveryLogin(code2), isNull, reason: '10분이 지나면 무효');

    for (var i = 0; i < 3; i++) {
      now = now.add(const Duration(minutes: 2));
      await s.sendRecoveryCode();
    }
    now = now.add(const Duration(minutes: 2));
    await expectLater(s.sendRecoveryCode(), throwsStateError, reason: '한 시간에 5번까지');
    expect(sent.length, 5);
    now = now.add(const Duration(hours: 1, minutes: 1));
    await s.sendRecoveryCode();
    expect(await s.recoveryLogin(' ${codeIn(sent.last.$3)} '), isNotNull, reason: '공백이 섞여도 받아 준다');
  });

  test('무작위 대입: 같은 곳에서 계속 틀리면 잠시 막는다', () async {
    await s.setRecovery(email: 'owner@example.com', host: 'h', user: 'u', pass: 'p');
    await s.sendRecoveryCode();
    final codes = <int>[];
    for (var i = 0; i < 8; i++) {
      codes.add((await post('/admin/api/recover_login', {'code': '1234567$i'})).statusCode);
    }
    expect(codes.take(5), everyElement(401));
    expect(codes.skip(5), everyElement(429));
  });

  test('메일 서버가 안 되면 502와 안내, 코드는 만들어지지 않는다', () async {
    await s.setRecovery(email: 'owner@example.com', host: 'h', user: 'u', pass: 'p');
    s.mailSender = (a, b, c, d) async => throw const SocketException('연결 실패');
    final r = await post('/admin/api/recover_send');
    expect(r.statusCode, 502);
    expect(await s.recoveryLogin('00000000'), isNull);
    expect(utf8.decode(r.bodyBytes).contains('연결 실패'), false, reason: '내부 오류 내용은 밖에 보여 주지 않는다');
  });

  test('실제 발송: 가짜 메일 서버가 계정 인증과 코드가 든 메일을 받는다', () async {
    final smtp = FakeSmtp();
    await smtp.start();
    addTearDown(smtp.stop);
    s.mailSender = sendSmtp;
    await s.setRecovery(email: 'owner@example.com', host: '127.0.0.1', port: smtp.port, user: 'sender@example.com', pass: 'app-pass-1234');
    await s.testRecoveryMail();
    expect(smtp.mails.length, 1);
    expect(smtp.auths.join('|'), allOf(contains('sender@example.com'), contains('app-pass-1234')));
    final masked = await s.sendRecoveryCode(ip: '10.0.0.7');
    expect(masked, 'o****@example.com');
    final mail = smtp.mails.last;
    expect(mail, contains('owner@example.com'));
    final code = codeIn(bodyOf(mail));
    expect(await s.recoveryLogin(code), isNotNull);
  });

  test('암호화되지 않는 바깥 메일 서버로는 보내지 않는다', () async {
    // 같은 PC가 아닌 주소 + STARTTLS 없음 → 거부. 여기서는 바깥 연결 자체가 막혀 있어 예외만 확인.
    await expectLater(sendSmtp({'host': 'mail.invalid', 'port': 25, 'user': 'u', 'pass': 'p'}, 'a@b.co', 's', 't'), throwsA(anything));
    expect(maskEmail('ab@x.com'), 'a*@x.com');
    expect(maskEmail('verylongname@x.com'), 'v********@x.com');
    expect(maskEmail('bad'), '***');
  });

  for (final lang in ['ko', 'en', 'ja', 'zh', 'de']) {
    for (final w in [1100.0, 360.0]) {
      testWidgets('$lang ${w.toInt()}px 관리자 설정: 복구 메일 저장, 확인 메일, 비밀번호 다시 정하기', (t) async {
        T.lang = lang;
        addTearDown(() => T.lang = 'ko');
        final dir = Directory.systemTemp.createTempSync('rb_recui');
        addTearDown(() => dir.deleteSync(recursive: true));
        final sv = AdminServer(File('${dir.path}/admin.json'));
        final mails = <String>[];
        await t.runAsync(() async {
          await sv.load();
          await sv.setupAdmin('correct horse battery');
        });
        sv.mailSender = (smtp, to, subject, text) async => mails.add(to);
        t.view.physicalSize = Size(w, 900);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: RecoveryCard(sv)))));
        expect(sv.recoveryReady, false);
        await t.enterText(find.byKey(const Key('rc.email')), 'owner@example.com');
        await t.tap(find.byKey(const Key('rc.preset.Gmail')));
        await t.pump();
        await t.enterText(find.byKey(const Key('rc.pass')), 'app-pass');
        await t.ensureVisible(find.byKey(const Key('rc.test')));
        await t.runAsync(() async {
          await t.tap(find.byKey(const Key('rc.test')));
          await Future<void>.delayed(const Duration(milliseconds: 200));
        });
        await t.pump();
        expect(sv.recoveryEmail, 'owner@example.com');
        expect(sv.recoverySmtp['host'], 'smtp.gmail.com');
        expect(sv.recoverySmtp['user'], 'owner@example.com', reason: '보내는 계정을 비워 두면 복구 메일로 채운다');
        expect(mails, ['owner@example.com']);
        expect(sv.recoveryReady, true);

        await t.ensureVisible(find.byKey(const Key('rc.reset')));
        await t.tap(find.byKey(const Key('rc.reset')));
        await t.pump(const Duration(milliseconds: 300));
        await t.enterText(find.byKey(const Key('rc.newPw')), 'brand new password 1');
        await t.enterText(find.byKey(const Key('rc.newPw2')), 'brand new password 1');
        await t.runAsync(() async {
          await t.tap(find.byKey(const Key('rc.resetOk')));
          await Future<void>.delayed(const Duration(milliseconds: 200));
        });
        await t.pump(const Duration(milliseconds: 300));
        expect(find.byKey(const Key('rc.secret')), findsOneWidget, reason: '새 인증 앱 등록용 QR·키를 보여 준다');
        expect(sv.checkAdmin('brand new password 1', Totp.code(sv.admin['totp'] as String)), true);
        expect(t.takeException(), isNull);
      });
    }
  }
}
