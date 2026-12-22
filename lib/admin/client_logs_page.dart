import 'package:material_ui/material_ui.dart';

import 'admin_server.dart';
import '../core/i18n.dart';

/// 관리자 툴 · 클라이언트 로그: 클라이언트에서 난 정지·멈춤·오류·잘못된 동작이 같은 문제끼리 묶여 올라온다.
/// 여기서 '패치 대기'로 올린 항목은 패치 대기열(patch_queue.json)에 쌓여 다음 패치에서 고치고,
/// 새 버전이 깔린 뒤 다시 안 나오면 자동으로 '패치 후 재발 없음', 또 나오면 '재발'로 표시된다.
class ClientLogsPage extends StatefulWidget {
  const ClientLogsPage(this.server, {super.key});
  final AdminServer server;
  @override
  State<ClientLogsPage> createState() => _ClientLogsPageState();
}

class _ClientLogsPageState extends State<ClientLogsPage> {
  AdminServer get s => widget.server;
  static String stateLabel(String st) => switch (st) {
        'verified' => T.s('패치 후 재발 없음'),
        'recurred' => T.s('재발'),
        _ => T.s(AdminServer.incidentStatus[st] ?? ''),
      };

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final cs = th.colorScheme;
    final items = s.incidents.cast<Map>().toList();
    final queue = s.patchQueue();
    Color color(String st) => switch (st) {
          'open' || 'recurred' => cs.error,
          'queued' => Colors.orangeAccent,
          'verified' || 'done' => const Color(0xFF3DDC84),
          _ => cs.outline,
        };
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(T.s('클라이언트 로그 ({0})', [items.length]), style: th.textTheme.titleMedium),
      Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Text(
          T.s('클라이언트의 정지·멈춤·오류가 자동으로 모입니다. 다음 패치 대기열 {0}건 · 접속한 최신 클라이언트 빌드 {1}', [queue.length, s.maxClientBuild]),
          style: th.textTheme.bodySmall,
        ),
      ),
      if (items.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(T.s('아직 보고된 문제가 없습니다'))),
      for (final i in items)
        Card(
          key: Key('incident.${i['sig']}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.circle, size: 9, color: color(s.incidentState(i))),
                const SizedBox(width: 6),
                Text(T.s(AdminServer.incidentKinds['${i['kind']}'] ?? '오류'), style: th.textTheme.labelLarge),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    T.s('{0}회 · 기기 {1}대 · 빌드 {2}~{3}', [i['count'], (i['devices'] as List).length, i['firstBuild'], i['lastBuild']]),
                    style: th.textTheme.bodySmall,
                  ),
                ),
                Text(stateLabel(s.incidentState(i)), style: th.textTheme.labelMedium?.copyWith(color: color(s.incidentState(i)), fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 4),
              SelectableText('${i['message']}'),
              Text(
                T.s('버전 {0} · 마지막 {1}', [(i['versions'] as List).join(', '), '${i['last'] ?? ''}'.padRight(16).substring(0, 16).replaceAll('T', ' ')]),
                style: th.textTheme.bodySmall,
              ),
              Wrap(spacing: 6, children: [
                for (final e in AdminServer.incidentStatus.entries)
                  ChoiceChip(
                    label: Text(T.s(e.value)),
                    selected: i['status'] == e.key,
                    onSelected: (_) async {
                      await s.setIncident('${i['sig']}', status: e.key);
                      if (mounted) setState(() {});
                    },
                  ),
              ]),
            ]),
          ),
        ),
    ]);
  }
}
