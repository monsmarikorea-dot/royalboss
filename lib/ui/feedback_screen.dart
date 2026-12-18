import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';

/// 기능 개선 요청: 적어서 보내면 관리 프로그램에 알림으로 뜨고, 처리 상태·답변이 여기 돌아온다.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen(this.app, {super.key});
  final AppState app;
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final text = TextEditingController();
  String msg = '';
  AppState get app => widget.app;

  static const status = {'new': '접수됨', 'seen': '관리자 확인', 'planned': '반영 예정', 'done': '반영 완료', 'declined': '보류'};

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final pending = app.feedbackPending;
    final server = app.feedbackServer;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('기능 개선 요청', style: th.textTheme.titleMedium),
      const SizedBox(height: 4),
      Text('원하는 기능이나 불편한 점을 적어 주세요. 관리 프로그램에 알림으로 전달됩니다. 채팅에서 "개선 요청: 내용"이라고 말해도 됩니다.',
          style: th.textTheme.bodySmall),
      const SizedBox(height: 12),
      TextField(controller: text, minLines: 3, maxLines: 8, maxLength: 4000, decoration: const InputDecoration(hintText: '예) 프로젝트 기록을 파일로 저장하는 버튼이 있으면 좋겠어요')),
      Row(children: [
        FilledButton.icon(
          icon: const Icon(Icons.send),
          label: const Text('보내기'),
          onPressed: () async {
            final r = await app.sendFeedback(text.text);
            text.clear();
            setState(() => msg = r);
          },
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(msg, style: th.textTheme.bodySmall)),
      ]),
      const SizedBox(height: 16),
      Text('내 요청 목록', style: th.textTheme.titleSmall),
      if (pending.isEmpty && server.isEmpty)
        Padding(padding: const EdgeInsets.all(16), child: Text('아직 보낸 요청이 없습니다', style: TextStyle(color: th.hintColor))),
      for (final f in pending.reversed)
        Card(child: ListTile(leading: const Icon(Icons.schedule), title: Text('${f['text']}'), subtitle: const Text('보내는 중 (관리 서버 연결 시 자동 전송)'))),
      for (final f in server)
        Card(
          child: ListTile(
            leading: Icon(switch ('${f['status']}') { 'done' => Icons.check_circle, 'planned' => Icons.event_note, 'declined' => Icons.pause_circle_outline, _ => Icons.mark_email_read_outlined }),
            title: Text('${f['text']}'),
            subtitle: Text([
              status['${f['status']}'] ?? '${f['status']}',
              '${f['created']}'.substring(0, 10),
              if ('${f['reply'] ?? ''}'.isNotEmpty) '답변: ${f['reply']}',
            ].join(' · ')),
          ),
        ),
    ]);
  }
}
