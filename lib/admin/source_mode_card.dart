import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/updates.dart' show kSourceMode;
import 'admin_server.dart';

/// 관리자 옵션: 배포판 소스 공개 / 비공개.
/// 비공개(기본)면 빌드 때 GPL 계열 구성 요소가 들어오면 빌드가 막히고, 사용자 PC는 비공개판 업데이트만 받는다.
/// 공개로 바꾸면 공개판도 받으며, 그 배포판의 소스를 공개해야 할 수 있다(한 번 더 확인).
class SourceModeCard extends StatefulWidget {
  const SourceModeCard(this.s, {super.key});
  final AdminServer s;
  @override
  State<SourceModeCard> createState() => _SourceModeCardState();
}

class _SourceModeCardState extends State<SourceModeCard> {
  AdminServer get s => widget.s;

  Future<void> _set(String mode) async {
    if (mode == 'public') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(T.s('소스 공개로 바꿀까요?')),
          content: Text(T.s('공개판에는 GPL 계열 구성 요소가 들어갈 수 있어, 이 배포판의 소스를 공개해야 할 수 있습니다. 사용자 PC도 공개판 업데이트를 받게 됩니다.')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(T.s('취소'))),
            FilledButton(key: const Key('src.confirm'), onPressed: () => Navigator.pop(ctx, true), child: Text(T.s('공개로 바꾸기'))),
          ],
        ),
      );
      if (ok != true) return;
    }
    await s.setSourceMode(mode);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    return Card(
      key: const Key('src.card'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(T.s('배포판 소스 공개 설정'), style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(T.s('비공개(기본): GPL 계열 구성 요소가 들어오면 빌드를 막고, 사용자 PC는 비공개판만 받습니다. GitHub 저장소의 공개 여부를 바꾸는 기능은 아닙니다.'), style: small),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'private', label: Text(T.s('비공개'))),
              ButtonSegment(value: 'public', label: Text(T.s('공개'))),
            ],
            selected: {s.sourceMode},
            onSelectionChanged: (v) => _set(v.first),
          ),
          const SizedBox(height: 6),
          Text(T.s('이 관리자 툴은 {0}판입니다.', [kSourceMode == 'public' ? T.s('공개') : T.s('비공개')]), style: small),
        ]),
      ),
    );
  }
}
