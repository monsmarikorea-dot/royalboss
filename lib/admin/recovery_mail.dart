import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

/// 복구 메일을 보내는 함수. 테스트에서는 가짜로 바꾼다.
typedef MailSender = Future<void> Function(Map<String, dynamic> smtp, String to, String subject, String text);

/// 자주 쓰는 메일 서비스의 보내는 서버 값.
const mailPresets = <String, (String host, int port)>{
  'Gmail': ('smtp.gmail.com', 587),
  'Naver': ('smtp.naver.com', 587),
  'Daum/Kakao': ('smtp.daum.net', 465),
  'Outlook': ('smtp-mail.outlook.com', 587),
};

bool _loopback(String h) => h == '127.0.0.1' || h == 'localhost' || h == '::1';

/// 사용자가 넣은 메일 서버(SMTP)로 보낸다. 465는 처음부터 암호화, 그 밖은 STARTTLS.
/// 암호화가 안 되는 서버로는 보내지 않는다(같은 PC의 서버만 예외: 테스트용).
Future<void> sendSmtp(Map<String, dynamic> smtp, String to, String subject, String text) async {
  final host = '${smtp['host'] ?? ''}'.trim();
  final port = int.tryParse('${smtp['port']}') ?? 587;
  final user = '${smtp['user'] ?? ''}'.trim();
  final server = SmtpServer(host,
      port: port, ssl: port == 465, allowInsecure: _loopback(host), username: user.isEmpty ? null : user, password: user.isEmpty ? null : '${smtp['pass'] ?? ''}');
  final from = '${smtp['from'] ?? ''}'.trim();
  final msg = Message()
    ..from = Address(from.isEmpty ? user : from, 'ROYALBOSS Admin')
    ..recipients.add(to)
    ..subject = subject
    ..text = text;
  await send(msg, server, timeout: const Duration(seconds: 20));
}

/// g*******@gmail.com 처럼 가려서 보여 준다.
String maskEmail(String e) {
  final i = e.indexOf('@');
  if (i <= 0) return '***';
  return '${e[0]}${'*' * (i - 1).clamp(1, 8)}${e.substring(i)}';
}
