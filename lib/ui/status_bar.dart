import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/errors.dart';
import '../core/i18n.dart';
import '../core/models.dart';

/// 지금 어떤 AI를 쓰는지, 얼마나 남았는지, 다음에 어디로 넘어가는지 한 줄로.
class StatusBar extends StatelessWidget {
  const StatusBar(this.app, {super.key});
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final cur = app.router.current;
    final next = app.router.nextAfter(cur);
    final ratio = cur == null ? null : app.router.usageOf(cur.id).remainingRatio;
    final th = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: th.dividerColor))),
      child: Row(children: [
        Icon(Icons.circle, size: 8, color: cur == null ? Colors.redAccent : const Color(0xFF3DDC84)),
        const SizedBox(width: 8),
        Flexible(child: Text('${T.of('nowUsing')}: ${cur?.name ?? T.of('none')}', overflow: TextOverflow.ellipsis, style: th.textTheme.bodySmall)),
        if (ratio != null) ...[
          const SizedBox(width: 8),
          SizedBox(width: 60, child: LinearProgressIndicator(value: ratio, minHeight: 4, borderRadius: BorderRadius.circular(2))),
        ],
        if (app.keyExpiryBadge > 0) ...[
          const SizedBox(width: 8),
          Tooltip(
            message: T.s('API 키 만료 경고 {0}건 — 키 화면에서 재발급', [app.keyExpiryBadge]),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.vpn_key_off, size: 14, color: th.colorScheme.error),
              const SizedBox(width: 2),
              Text('${app.keyExpiryBadge}', style: th.textTheme.bodySmall?.copyWith(color: th.colorScheme.error, fontWeight: FontWeight.w700)),
            ]),
          ),
        ],
        const Spacer(),
        Flexible(child: Text('${T.of('next')}: ${next?.name ?? '-'}', overflow: TextOverflow.ellipsis, style: th.textTheme.bodySmall)),
      ]),
    );
  }
}

String _modalityLabel(String m) =>
    {
      'text': T.s('대화·코드'),
      'image': T.s('이미지'),
      'music': T.s('작곡·음악'),
      'video': T.s('동영상'),
      '3d': T.s('3D 모델링'),
      'animation': T.s('애니메이션'),
    }[m] ??
    m;

/// 넓은 화면 오른쪽 패널: 전환 순서, 사용량, 실행 중 작업, 관리 서버, 최근 오류.
class StatusPanel extends StatelessWidget {
  const StatusPanel(this.app, {super.key});
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final order = (app.frame.active ? app.router.activeOrder : app.router.candidates()).take(8).toList();
    final cu = app.isHub ? app.cli.claudeUsedPercent() : null;
    Widget h(String s) => Padding(padding: const EdgeInsets.fromLTRB(0, 16, 0, 6), child: Text(s, style: th.textTheme.labelLarge));
    return ListView(padding: const EdgeInsets.all(16), children: [
      h(T.s('전환 순서')),
      if (order.isEmpty && app.frame.active)
        Text(T.s('이 프레임에 연결된 AI가 없습니다. 상단에서 반짝이는 연결 아이콘을 누르세요.'), style: th.textTheme.bodySmall),
      for (final p in order)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Icon(app.router.skipReason(p) == null ? Icons.check_circle_outline : Icons.pause_circle_outline, size: 16,
                color: app.router.skipReason(p) == null ? const Color(0xFF3DDC84) : th.disabledColor),
            const SizedBox(width: 8),
            Expanded(child: Text(p.name, overflow: TextOverflow.ellipsis)),
            Text(
              app.router.skipReason(p) ??
                  (app.router.remainingTokensToday(p) != null
                      ? T.s('남은 {0} tok', [app.router.remainingTokensToday(p)])
                      : (p.kind == ApiKind.cli ? T.s('구독') : (p.needsKey ? '${app.router.usageOf(p.id).tokensToday} tok' : T.s('무료')))),
              style: th.textTheme.bodySmall,
            ),
          ]),
        ),
      h(T.s('종목별 여력 (같은 종목이 여러 개여야 안 멈춰요)')),
      for (final m in app.router.modalitySummary())
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Icon((m['usable'] as int) >= 2 ? Icons.check_circle_outline : Icons.error_outline, size: 16,
                color: (m['usable'] as int) >= 2 ? const Color(0xFF3DDC84) : Colors.orangeAccent),
            const SizedBox(width: 8),
            Expanded(child: Text(_modalityLabel('${m['modality']}'), overflow: TextOverflow.ellipsis)),
            Text(T.s('{0}/{1} 사용가능', [m['usable'], m['total']]), style: th.textTheme.bodySmall),
          ]),
        ),
      if (cu != null) ...[
        h(T.s('Claude Code 사용량 (5시간·7일 중 큰 값)')),
        LinearProgressIndicator(value: cu / 100, minHeight: 6, borderRadius: BorderRadius.circular(3)),
        Text(T.s('{0}% · {1}%에서 다른 AI로 인계', [cu.round(), app.settings.switchAtPercent]), style: th.textTheme.bodySmall),
      ],
      h(T.s('작업')),
      Text(T.s('실행 중 {0}개 · 프로젝트 {1}개', [app.cli.running, app.projects.length])),
      h(T.of('adminServer')),
      Text(app.policy.status),
      if (ErrorLog.recent.isNotEmpty) ...[
        h(T.of('errors')),
        for (final e in ErrorLog.recent.take(3)) Text(e.split('\n').first, maxLines: 2, overflow: TextOverflow.ellipsis, style: th.textTheme.bodySmall),
      ],
    ]);
  }
}
