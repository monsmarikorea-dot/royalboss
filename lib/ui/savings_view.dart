import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/flow.dart';
import '../core/i18n.dart';
import '../core/savings.dart';

/// v1.5.4 상단 바(항상 보임): 이번 달 아낀 토큰 숫자 + 로컬·무료 처리 비율 게이지.
class SavingsChip extends StatelessWidget {
  const SavingsChip(this.app, {super.key, this.color});
  final AppState app;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final r = app.savings();
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    return Tooltip(
      message: T.s('이번 달 아낀 토큰(추정) {0} · 로컬·무료가 처리한 비율 {1}%', [Savings.short(r.saved), (r.ratio * 100).round()]),
      child: Padding(
        key: const Key('savingsChip'),
        padding: const EdgeInsets.only(left: 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.savings_outlined, size: 16, color: c),
          const SizedBox(width: 3),
          Text(Savings.short(r.saved), style: TextStyle(fontSize: 12, color: c)),
          const SizedBox(width: 4),
          SizedBox(
            width: 30,
            height: 5,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(value: r.ratio, backgroundColor: c.withValues(alpha: 0.2), color: const Color(0xFF3DDC84)),
            ),
          ),
        ]),
      ),
    );
  }
}

/// v1.5.4 토큰 화면 카드: 로컬·무료·유료 처리량과 아낀 토큰.
class SavingsCard extends StatelessWidget {
  const SavingsCard(this.app, {super.key});
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final r = app.savings();
    Widget row(String k, int v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [Expanded(child: Text(k)), Text(Savings.short(v))]),
        );
    return Card(
      key: const Key('savingsCard'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(T.s('이번 달 아낀 토큰 (추정)'), style: th.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(Savings.short(r.saved), style: th.textTheme.headlineSmall),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: r.ratio, minHeight: 8, color: const Color(0xFF3DDC84)),
          const SizedBox(height: 4),
          Text(T.s('로컬·무료가 처리한 비율 {0}%', [(r.ratio * 100).round()]), style: th.textTheme.bodySmall),
          const Divider(height: 20),
          row(T.s('로컬 AI가 처리'), r.localTokens),
          row(T.s('무료 AI가 처리'), r.freeTokens),
          row(T.s('요약 덕분에 덜 보낸 이전 대화'), r.summarySaved),
          row(T.s('유료 AI가 처리'), r.paidTokens),
          const SizedBox(height: 6),
          Text(T.s('추정치: 로컬·무료가 처리한 토큰을 유료 AI가 했을 때로 세고, 요약으로 덜 보낸 대화 길이를 더합니다.'), style: th.textTheme.bodySmall),
        ]),
      ),
    );
  }
}

/// v1.5.4 작업 흐름판: 할 일마다 분류 → 배정 → 처리 → 검사 → 검수.
class FlowBoardView extends StatelessWidget {
  const FlowBoardView(this.app, {super.key, this.limit = 8});
  final AppState app;
  final int limit;

  static String stepName(String s) => switch (s) {
        'classify' => T.s('분류'),
        'assign' => T.s('배정'),
        'run' => T.s('처리'),
        'check' => T.s('검사'),
        _ => T.s('검수'),
      };

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final items = app.flows.items.reversed.take(limit).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    Color col(FlowState s) => switch (s) {
          FlowState.done => const Color(0xFF3DDC84),
          FlowState.active => th.colorScheme.primary,
          FlowState.failed => const Color(0xFFFF6B6B),
          FlowState.skipped => th.colorScheme.outlineVariant,
          FlowState.waiting => th.colorScheme.outline,
        };
    IconData ic(FlowState s) => switch (s) {
          FlowState.done => Icons.check_circle,
          FlowState.active => Icons.autorenew,
          FlowState.failed => Icons.cancel,
          FlowState.skipped => Icons.remove_circle_outline,
          FlowState.waiting => Icons.radio_button_unchecked,
        };
    return Column(key: const Key('flowBoard'), crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(T.s('작업 흐름판'), style: th.textTheme.titleSmall),
      const SizedBox(height: 6),
      for (final f in items)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${f.project} · ${f.task}', maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 4, children: [
                for (final s in TaskFlow.steps)
                  Tooltip(
                    message: f.note[s] ?? '',
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(ic(f.state[s]!), size: 15, color: col(f.state[s]!)),
                      const SizedBox(width: 2),
                      Text(stepName(s), style: th.textTheme.bodySmall),
                    ]),
                  ),
              ]),
            ]),
          ),
        ),
      const SizedBox(height: 12),
    ]);
  }
}
