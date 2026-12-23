import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/i18n.dart';
import '../core/totp.dart';
import 'admin_server.dart';
import 'recovery_mail.dart';

/// 관리자 설정: 복구 메일 등록 + 비밀번호 다시 정하기.
/// 관리자 비밀번호나 인증 앱을 잃어버렸을 때 복구 메일로 8자리 코드를 받아 로그인한다.
class RecoveryCard extends StatefulWidget {
  const RecoveryCard(this.server, {super.key});
  final AdminServer server;
  @override
  State<RecoveryCard> createState() => _RecoveryCardState();
}

class _RecoveryCardState extends State<RecoveryCard> {
  AdminServer get s => widget.server;
  late final email = TextEditingController(text: s.recoveryEmail);
  late final host = TextEditingController(text: '${s.recoverySmtp['host'] ?? ''}');
  late final port = TextEditingController(text: '${s.recoverySmtp['port'] ?? 587}');
  late final user = TextEditingController(text: '${s.recoverySmtp['user'] ?? ''}');
  final pass = TextEditingController();
  String msg = '';
  bool busy = false;

  Future<void> _save() async {
    try {
      await s.setRecovery(
          email: email.text, host: host.text, port: int.tryParse(port.text.trim()) ?? 587, user: user.text, pass: pass.text.isEmpty ? null : pass.text);
      pass.clear();
      setState(() => msg = T.s('저장했습니다'));
    } on StateError catch (e) {
      setState(() => msg = e.message);
    }
  }

  Future<void> _test() async {
    setState(() {
      busy = true;
      msg = T.s('확인 메일을 보내는 중…');
    });
    try {
      await _save();
      await s.testRecoveryMail();
      msg = T.s('확인 메일을 보냈습니다. {0} 메일함을 확인하세요', [s.recoveryEmail]);
    } on StateError catch (e) {
      msg = e.message;
    } catch (e) {
      msg = T.s('보내지 못했습니다: {0}', [e]);
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _reset() async {
    final pw = TextEditingController(), pw2 = TextEditingController();
    String? secret;
    var err = '';
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(T.s('관리자 비밀번호 다시 정하기')),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (secret == null) ...[
                  Text(T.s('비밀번호와 인증 앱 등록을 새로 합니다. 예전 것은 더 쓸 수 없습니다.')),
                  const SizedBox(height: 8),
                  TextField(key: const Key('rc.newPw'), controller: pw, obscureText: true, decoration: InputDecoration(labelText: T.s('관리자 비밀번호 (12자 이상)'))),
                  const SizedBox(height: 8),
                  TextField(key: const Key('rc.newPw2'), controller: pw2, obscureText: true, decoration: InputDecoration(labelText: T.s('비밀번호 확인'))),
                ] else ...[
                  Text(T.s('휴대폰 인증 앱(Google Authenticator 등)으로 아래 QR을 찍고, 나온 6자리를 넣으세요.')),
                  const SizedBox(height: 8),
                  Container(color: Colors.white, padding: const EdgeInsets.all(8), child: QrImageView(data: Totp.uri(secret!, 'admin'), size: 180)),
                  SelectableText(T.s('직접 입력용 키: {0}', [secret]), key: const Key('rc.secret'), textAlign: TextAlign.center),
                ],
                if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err, style: const TextStyle(color: Colors.redAccent))),
              ]),
            ),
          ),
          actions: [
            if (secret == null) TextButton(onPressed: () => Navigator.pop(ctx), child: Text(T.s('취소'))),
            FilledButton(
              key: const Key('rc.resetOk'),
              onPressed: () async {
                if (secret != null) return Navigator.pop(ctx);
                if (pw.text != pw2.text) return set(() => err = T.s('두 비밀번호가 다릅니다'));
                try {
                  final sec = await s.resetAdmin(pw.text, by: 'admin(PC)');
                  set(() {
                    secret = sec;
                    err = '';
                  });
                } on StateError catch (e) {
                  set(() => err = e.message);
                }
              },
              child: Text(secret == null ? T.s('다시 정하기') : T.s('완료')),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    return Card(
      key: const Key('rc.card'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(s.recoveryReady ? Icons.mark_email_read_outlined : Icons.warning_amber_rounded, size: 20, color: s.recoveryReady ? null : Colors.orangeAccent),
            const SizedBox(width: 8),
            Expanded(child: Text(T.s('관리자 로그인 복구'), style: const TextStyle(fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 4),
          Text(
              s.recoveryReady
                  ? T.s('비밀번호나 인증 앱을 잃어버리면 로그인 화면의 "잃어버렸어요"를 누르세요. 복구 메일로 8자리 숫자가 갑니다.')
                  : T.s('복구 메일을 미리 등록해 두세요. 등록하지 않으면 비밀번호를 잃어버렸을 때 이 PC에서만 다시 정할 수 있습니다.'),
              style: small),
          const SizedBox(height: 10),
          TextField(key: const Key('rc.email'), controller: email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: T.s('복구 메일 주소'), isDense: true)),
          const SizedBox(height: 10),
          Text(T.s('코드를 보낼 메일 서버(보내는 메일 계정)'), style: small),
          const SizedBox(height: 4),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final p in mailPresets.entries)
              ActionChip(
                key: Key('rc.preset.${p.key}'),
                label: Text(p.key),
                onPressed: () => setState(() {
                  host.text = p.value.$1;
                  port.text = '${p.value.$2}';
                  if (user.text.isEmpty) user.text = email.text;
                }),
              ),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(flex: 3, child: TextField(key: const Key('rc.host'), controller: host, decoration: InputDecoration(labelText: T.s('메일 서버 주소 (SMTP)'), isDense: true))),
            const SizedBox(width: 8),
            Expanded(child: TextField(key: const Key('rc.port'), controller: port, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: T.s('포트'), isDense: true))),
          ]),
          const SizedBox(height: 6),
          TextField(key: const Key('rc.user'), controller: user, decoration: InputDecoration(labelText: T.s('보내는 메일 계정'), isDense: true)),
          const SizedBox(height: 6),
          TextField(
              key: const Key('rc.pass'),
              controller: pass,
              obscureText: true,
              decoration: InputDecoration(
                  labelText: T.s('메일 계정의 앱 비밀번호'), helperText: '${s.recoverySmtp['pass'] ?? ''}'.isEmpty ? null : T.s('저장된 값이 있습니다. 바꿀 때만 입력하세요'), isDense: true)),
          const SizedBox(height: 4),
          Text(T.s('Gmail·네이버는 평소 비밀번호가 아니라 "앱 비밀번호"를 만들어 넣어야 합니다(2단계 인증을 켠 뒤 계정 보안 메뉴에서 발급).'), style: small),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton(key: const Key('rc.save'), onPressed: busy ? null : _save, child: Text(T.s('저장'))),
            FilledButton.tonal(key: const Key('rc.test'), onPressed: busy ? null : _test, child: Text(T.s('저장하고 확인 메일 보내기'))),
            OutlinedButton(key: const Key('rc.reset'), onPressed: _reset, child: Text(T.s('관리자 비밀번호 다시 정하기'))),
          ]),
          if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(msg, key: const Key('rc.msg'), style: small)),
        ]),
      ),
    );
  }
}
