import 'package:material_ui/material_ui.dart';

import '../core/frame_menus.dart';
import '../core/i18n.dart';
import 'admin_server.dart';

/// 계정 카드 안의 "프레임별 메뉴 열기": 큰 프레임마다 이 계정의 클라이언트에 열어 줄 메뉴를 고른다.
/// 비밀번호 계정·구글 계정·기기 신청 계정 모두 같은 계정 목록에 있으므로 똑같이 쓴다.
class FrameMenusCard extends StatefulWidget {
  const FrameMenusCard(this.server, this.accountId, {super.key});
  final AdminServer server;
  final String accountId;

  static Map<String, String> get frameNames => {
        'claude': 'Claude Code', 'gemini': 'Gemini', 'openai': 'OpenAI', 'free': 'Free AI', 'auto': T.s('프레임 미선택'),
      };
  static Map<String, String> get menuNames => {
        'projects': T.of('projects'), 'freeai': 'Free AI', 'keys': T.of('keys'), 'usage': T.s('토큰'), 'feedback': T.of('feedback'),
      };

  @override
  State<FrameMenusCard> createState() => _FrameMenusCardState();
}

class _FrameMenusCardState extends State<FrameMenusCard> {
  String get id => widget.accountId;

  Future<void> _set(String f, List<String>? m) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await widget.server.setFrameMenus(id, f, m);
    } on StateError catch (e) {
      messenger?.showSnackBar(SnackBar(content: Text(e.message)));
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.server.accounts[id] as Map?;
    final cur = FrameMenus.clean((a?['perms'] as Map?)?['frameMenus']);
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: Key('fm.$id'),
        tilePadding: EdgeInsets.zero,
        dense: true,
        title: Text(T.s('프레임별 메뉴 열기')),
        subtitle: Text(cur.isEmpty ? T.s('모든 프레임에서 전부 열림') : T.s('제한한 프레임 {0}개 (채팅·설정은 항상 열림)', [cur.length])),
        children: [
          for (final f in FrameMenus.frames)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                SizedBox(width: 110, child: Text(FrameMenusCard.frameNames[f]!, style: Theme.of(context).textTheme.labelLarge)),
                Expanded(
                  child: Wrap(spacing: 6, runSpacing: 4, children: [
                    for (final m in FrameMenus.menus)
                      FilterChip(
                        key: Key('fm.$id.$f.$m'),
                        label: Text(FrameMenusCard.menuNames[m]!),
                        selected: FrameMenus.open(cur, f, m),
                        onSelected: (on) {
                          final now = [for (final x in FrameMenus.menus) if (FrameMenus.open(cur, f, x)) x];
                          on ? now.add(m) : now.remove(m);
                          _set(f, now.length == FrameMenus.menus.length ? null : now);
                        },
                      ),
                  ]),
                ),
              ]),
            ),
        ],
      ),
    );
  }
}
