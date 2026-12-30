import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/frame.dart';
import '../core/i18n.dart';
import '../core/major_usage.dart';
import 'savings_view.dart';

/// 메이저 토큰 화면: 상단에서 고른 메이저 AI의 남은 한도·리셋 시각·예상 사용 가능 시간.
/// 숫자는 그 브랜드의 CLI가 알려준 값 그대로이고, 없는 값은 ROYALBOSS가 센 사용량으로 채운다.
class UsageScreen extends StatelessWidget {
  const UsageScreen(this.app, {super.key, this.now});
  final AppState app;
  final DateTime? now;

  /// 선택된 메이저의 한도 구간(없으면 빈 목록).
  static List<UsageWindow> windowsFor(AppState app) {
    if (!app.isHub) return [];
    switch (app.frame.main) {
      case 'claude':
        final raw = app.cli.claudeStatusRaw();
        return raw == null ? [] : MajorUsage.parseClaude(raw);
      case 'openai':
        final line = app.cli.codexRateLimitLine();
        return line == null ? [] : MajorUsage.parseCodex(line.$1, at: line.$2);
    }
    return [];
  }

  static String windowName(int minutes) {
    if (minutes == 300) return T.s('5시간 한도');
    if (minutes == 10080) return T.s('7일 한도');
    if (minutes <= 0) return T.s('사용 한도');
    return minutes % 1440 == 0 ? T.s('{0}일 한도', [minutes ~/ 1440]) : (minutes % 60 == 0 ? T.s('{0}시간 한도', [minutes ~/ 60]) : T.s('{0}분 한도', [minutes]));
  }

  static String span(Duration d) {
    if (d.inMinutes < 1) return T.s('1분 미만');
    if (d.inHours < 1) return T.s('{0}분', [d.inMinutes]);
    if (d.inHours < 48) return T.s('{0}시간 {1}분', [d.inHours, d.inMinutes % 60]);
    return T.s('{0}일 {1}시간', [d.inDays, d.inHours % 24]);
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final f = app.frame;
    final t = now ?? DateTime.now();
    if (!f.isMajor) {
      return ListView(padding: const EdgeInsets.all(16), children: [
        SavingsCard(app),
        Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.data_usage, size: 44, color: th.colorScheme.outline),
            const SizedBox(height: 12),
            Text(T.s('상단에서 메이저 AI(Claude Code · Gemini · OpenAI)를 고르면 그 AI의 남은 토큰과 예상 사용 가능 시간을 여기서 보여 줍니다.'),
                textAlign: TextAlign.center),
          ]),
        ),
      ]);
    }
    final name = AiFrame.names[f.main]!;
    final windows = windowsFor(app);
    final ids = AiFrame.providersOf[f.main]!;
    final cliUse = app.router.usageOf(ids[0]);
    final apiUse = app.router.usageOf(ids[1]);
    final api = app.catalog.byId(ids[1]);
    final remainApi = api == null ? null : app.router.remainingTokensToday(api);
    return ListView(padding: const EdgeInsets.all(16), children: [
      SavingsCard(app),
      const SizedBox(height: 12),
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 4, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.data_usage),
          const SizedBox(width: 10),
          Flexible(child: Text(T.s('{0} 토큰', [name]), style: th.textTheme.titleLarge)),
        ]),
        TextButton.icon(
          icon: const Icon(Icons.open_in_new, size: 16),
          label: Text(T.s('공식 사용량 페이지')),
          onPressed: () => app.openUrl(MajorUsage.usagePage[f.main]!),
        ),
      ]),
      const SizedBox(height: 8),
      if (windows.isEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              f.main == 'gemini'
                  ? T.s('Gemini는 남은 한도를 기기에 알려주지 않습니다. 아래는 ROYALBOSS가 센 사용량이고, 정확한 남은 양은 공식 사용량 페이지에서 볼 수 있습니다.')
                  : T.s('{0}가 아직 한도 정보를 남기지 않았습니다. {0}로 한 번 작업하면 여기에 남은 양이 나타납니다.', [name]),
            ),
          ),
        ),
      for (final w in windows)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(windowName(w.minutes), style: th.textTheme.titleMedium)),
                Text(T.s('남음 {0}%', [w.remainingPercent.round()]),
                    style: th.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800, color: w.remainingPercent < 15 ? th.colorScheme.error : th.colorScheme.primary)),
              ]),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: w.remainingPercent / 100, minHeight: 8, borderRadius: BorderRadius.circular(4)),
              const SizedBox(height: 8),
              Text(T.s('사용 {0}%', [w.usedPercent.round()]), style: th.textTheme.bodySmall),
              if (w.resetsAt != null)
                Text(
                  T.s('리셋: {0} ({1} 뒤)', [
                    '${w.resetsAt!.month}/${w.resetsAt!.day} ${w.resetsAt!.hour.toString().padLeft(2, '0')}:${w.resetsAt!.minute.toString().padLeft(2, '0')}',
                    span(w.resetsAt!.isAfter(t) ? w.resetsAt!.difference(t) : Duration.zero),
                  ]),
                  style: th.textTheme.bodySmall,
                ),
              Builder(builder: (_) {
                final left = w.exhaustsIn(t);
                final msg = w.usedPercent >= 100
                    ? T.s('한도를 다 썼습니다. 리셋을 기다리거나 다른 프레임으로 바꾸세요.')
                    : left == null
                        ? T.s('예상 사용 가능 시간: 지금 속도면 리셋 때까지 충분합니다.')
                        : T.s('예상 사용 가능 시간: 지금 속도면 약 {0} 뒤 바닥납니다.', [span(left)]);
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(msg, style: th.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                );
              }),
            ]),
          ),
        ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(T.s('ROYALBOSS가 센 사용량'), style: th.textTheme.titleSmall),
            const SizedBox(height: 6),
            Text(T.s('오늘 {0} 대화 요청: {1}회', [name, cliUse.requestsToday + apiUse.requestsToday])),
            if (apiUse.tokensToday > 0 || apiUse.tokensMonth > 0)
              Text(T.s('API 키 사용: 오늘 {0} tok · 이번 달 {1} tok', [apiUse.tokensToday, apiUse.tokensMonth])),
            if (remainApi != null) Text(T.s('오늘 예산으로 남은 토큰: {0} tok', [remainApi])),
            Text(T.s('실행 중인 프로젝트 작업: {0}개', [app.cli.running])),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
        child: Text(
          windows.isEmpty
              ? T.s('한도 숫자는 각 브랜드가 알려줄 때만 표시합니다.')
              : T.s('한도 숫자는 {0}가 알려준 값 그대로입니다. 예상 시간만 지금까지의 사용 속도로 계산한 값입니다.', [name]),
          style: th.textTheme.bodySmall,
        ),
      ),
    ]);
  }
}
