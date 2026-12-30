/// v1.5.4 아낀 토큰 계산(추정). 프로그램이 센다(토큰 0).
///
/// 아낀 토큰 = ① 로컬·무료 AI가 처리한 작업의 토큰(같은 일을 유료 AI가 했다면 들었을 양)
///          + ② 요약 덕분에 유료 AI에 보내지 않은 이전 대화 토큰(원래 기록 길이 − 실제로 보낸 길이)
/// 게이지 = 이번 달 전체 작업량 중 로컬·무료가 처리해 유료를 쓰지 않은 비율.
library;

import 'router.dart' show RequestRecord;

enum CostKind { local, free, paid }

class SavingsReport {
  const SavingsReport({this.localTokens = 0, this.freeTokens = 0, this.paidTokens = 0, this.summarySaved = 0, this.month = ''});
  final int localTokens, freeTokens, paidTokens, summarySaved;
  final String month;

  int get saved => localTokens + freeTokens + summarySaved;
  int get total => localTokens + freeTokens + paidTokens;

  /// 0~1. 작업이 없으면 0.
  double get ratio => total == 0 ? 0 : (localTokens + freeTokens) / total;
}

class Savings {
  /// 업체 id → 비용 종류. local-* = 로컬, isPaid가 true = 유료, 나머지 = 무료.
  static CostKind kindOf(String providerId, bool Function(String id) isPaid) {
    if (providerId.startsWith('local-')) return CostKind.local;
    return isPaid(providerId) ? CostKind.paid : CostKind.free;
  }

  static String monthKey(DateTime t) => '${t.year}-${t.month.toString().padLeft(2, '0')}';

  static SavingsReport compute(Iterable<RequestRecord> records, bool Function(String id) isPaid,
      {required DateTime now, int summarySaved = 0}) {
    final m = monthKey(now);
    var l = 0, f = 0, p = 0;
    for (final r in records) {
      if (!r.ok || r.tokens <= 0 || monthKey(r.at) != m) continue;
      switch (kindOf(r.provider, isPaid)) {
        case CostKind.local:
          l += r.tokens;
        case CostKind.free:
          f += r.tokens;
        case CostKind.paid:
          p += r.tokens;
      }
    }
    return SavingsReport(localTokens: l, freeTokens: f, paidTokens: p, summarySaved: summarySaved, month: m);
  }

  /// 요약 절약분 누적 저장 형식: "YYYY-MM:토큰". 달이 바뀌면 0부터.
  static int readMonthly(String? raw, DateTime now) {
    if (raw == null) return 0;
    final i = raw.lastIndexOf(':');
    if (i < 0 || raw.substring(0, i) != monthKey(now)) return 0;
    return int.tryParse(raw.substring(i + 1)) ?? 0;
  }

  static String addMonthly(String? raw, DateTime now, int add) => '${monthKey(now)}:${readMonthly(raw, now) + (add < 0 ? 0 : add)}';

  /// 화면 표시용 짧은 숫자(12,345 → 12.3K, 1,234,567 → 1.2M).
  static String short(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }
}
