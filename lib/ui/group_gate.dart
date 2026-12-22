import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';

/// 그룹 인증 전 잠금 화면. 구글 로그인 → 그룹 이름 입력 → 이용 신청.
/// 관리자가 '허용'하면 채팅이 열린다(새로고침으로 상태 확인).
class GroupGate extends StatefulWidget {
  const GroupGate(this.app, {super.key});
  final AppState app;
  @override
  State<GroupGate> createState() => _GroupGateState();
}

class _GroupGateState extends State<GroupGate> {
  late final TextEditingController _group =
      TextEditingController(text: widget.app.settings.groupNameWanted);
  String _msg = '';
  bool _busy = false;

  Future<void> _run(Future<void> Function() f) async {
    setState(() {
      _busy = true;
      _msg = '';
    });
    try {
      await f();
    } catch (e) {
      _msg = '$e';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.app;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 16),
            Text('그룹 승인이 필요합니다',
                style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(a.chatLockReason, textAlign: TextAlign.center),
            if (a.settings.googleEmail.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('${a.settings.googleRequired ? '계정' : '이 기기'}: ${a.settings.googleEmail}',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 20),
            TextField(
              controller: _group,
              decoration: const InputDecoration(
                  labelText: '그룹 이름', hintText: '예: 우리팀', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(() async {
                            final st = await a.groupEnroll(_group.text);
                            _msg = st == 'allowed' ? '승인되었습니다!' : '이용 신청을 보냈습니다. 승인을 기다려 주세요.';
                            a.refresh();
                          }),
                  icon: Icon(a.settings.googleRequired ? Icons.login : Icons.how_to_reg_outlined),
                  label: Text(a.settings.googleRequired ? '구글로 로그인·신청' : '이용 신청'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                          await a.groupRefresh();
                          a.refresh();
                        }),
                icon: const Icon(Icons.refresh),
                label: const Text('상태 확인'),
              ),
            ]),
            if (_msg.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(_msg, textAlign: TextAlign.center),
            ],
            if (_busy) ...[const SizedBox(height: 12), const LinearProgressIndicator()],
          ]),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _group.dispose();
    super.dispose();
  }
}
