import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/i18n.dart';

/// 그룹 인증 전 잠금 화면. 구글 로그인 → 그룹 이름 입력 → 이용 신청.
/// 관리자가 '허용'하면 채팅이 열린다(새로고침으로 상태 확인).
class GroupGate extends StatefulWidget {
  const GroupGate(this.app, {super.key});
  final AppState app;
  @override
  State<GroupGate> createState() => _GroupGateState();
}

class _GroupGateState extends State<GroupGate> {
  late final TextEditingController _group = TextEditingController(text: widget.app.settings.groupNameWanted);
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
    // 작은 휴대폰·긴 언어(영어·독일어)에서도 넘치지 않게: 세로는 스크롤, 버튼은 한 줄에 하나씩.
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.lock_outline, size: 48),
                const SizedBox(height: 16),
                Text(a.settings.googleRequired ? T.s('구글 계정 확인이 필요합니다') : T.of('gateTitle'), style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(a.chatLockReason, textAlign: TextAlign.center),
                if (a.settings.googleEmail.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${T.of(a.settings.googleRequired ? 'account' : 'thisDevice')}: ${a.settings.googleEmail}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 20),
                TextField(
                  controller: _group,
                  decoration: InputDecoration(
                    labelText: a.settings.googleRequired ? T.s('그룹 이름 (비워 두면 기본 그룹)') : T.of('groupName'),
                hintText: T.of('groupNameHint'),
                border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(() async {
                          final st = await a.groupEnroll(_group.text);
                          _msg = T.of(st == 'allowed' ? 'gateApproved' : 'gateSent');
                          a.refresh();
                        }),
                  icon: Icon(a.settings.googleRequired ? Icons.login : Icons.how_to_reg_outlined),
                  label: Text(T.of(a.settings.googleRequired ? 'applyGoogle' : 'apply')),
                ),
                // 설치 PC 대수를 넘었을 때: 가장 오래 안 쓴 PC를 해제하고 이 PC로 옮긴다(구글 로그인 한 번).
                if (a.settings.memberStatus == 'pc_limit') ...[
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    key: const Key('gate.moveHere'),
                    onPressed: _busy
                        ? null
                        : () => _run(() async {
                            final st = await a.groupEnroll(_group.text, moveHere: true);
                            _msg = T.of(st == 'allowed' ? 'gateApproved' : 'gateSent');
                            a.refresh();
                          }),
                    icon: const Icon(Icons.move_down),
                    label: Text(T.s('이 PC로 옮기기')),
                  ),
                ],
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(() async {
                          await a.groupRefresh();
                          a.refresh();
                        }),
                  icon: const Icon(Icons.refresh),
                  label: Text(T.of('checkStatus')),
                ),
                if (_msg.isNotEmpty) ...[const SizedBox(height: 12), Text(_msg, textAlign: TextAlign.center)],
                if (_busy) ...[const SizedBox(height: 12), const LinearProgressIndicator()],
              ],
            ),
          ),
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
