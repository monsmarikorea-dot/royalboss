import 'dart:convert';

/// 메이저 AI 사용량 한 구간(예: 5시간, 7일).
class UsageWindow {
  UsageWindow(this.minutes, this.usedPercent, this.resetsAt);

  /// 구간 길이(분). 300 = 5시간, 10080 = 7일.
  final int minutes;
  final double usedPercent;
  final DateTime? resetsAt;

  double get remainingPercent => (100 - usedPercent).clamp(0, 100).toDouble();

  /// 지금 속도로 쓰면 언제 바닥나는지. 구간이 끝날 때까지 안 바닥나면 null(= 리셋까지 충분).
  /// 아직 쓴 게 없거나 리셋 시각을 모르면 null.
  Duration? exhaustsIn(DateTime now) {
    final r = resetsAt;
    if (r == null || usedPercent <= 0) return null;
    if (usedPercent >= 100) return Duration.zero;
    final start = r.subtract(Duration(minutes: minutes));
    final elapsed = now.difference(start);
    if (elapsed.inSeconds <= 0) return null;
    final secPerPercent = elapsed.inSeconds / usedPercent;
    final left = Duration(seconds: (secPerPercent * (100 - usedPercent)).round());
    return now.add(left).isBefore(r) ? left : null;
  }
}

/// 메이저 AI(Claude Code · Codex)의 한도 정보를 CLI가 남긴 기록에서 읽는다.
/// 값은 그 브랜드가 직접 알려준 숫자 그대로다(추정은 [UsageWindow.exhaustsIn]뿐).
class MajorUsage {
  static DateTime? _time(Object? v) {
    if (v == null) return null;
    if (v is num) {
      // 초 단위 epoch (밀리초면 13자리)
      final ms = v > 100000000000 ? v.toInt() : (v * 1000).toInt();
      return DateTime.fromMillisecondsSinceEpoch(ms);
    }
    return DateTime.tryParse('$v')?.toLocal();
  }

  /// Claude Code 상태줄 JSON → [5시간, 7일] 구간.
  static List<UsageWindow> parseClaude(String raw) {
    try {
      final rl = (jsonDecode(raw) as Map)['rate_limits'] as Map?;
      if (rl == null) return [];
      UsageWindow? w(String key, int minutes) {
        final m = rl[key] as Map?;
        final used = (m?['used_percentage'] as num?)?.toDouble();
        if (m == null || used == null) return null;
        return UsageWindow(minutes, used, _time(m['resets_at']));
      }

      return [w('five_hour', 300), w('seven_day', 10080)].whereType<UsageWindow>().toList();
    } catch (_) {
      return [];
    }
  }

  static Map? _findRateLimits(Object? j) {
    if (j is Map) {
      final rl = j['rate_limits'];
      if (rl is Map && (rl['primary'] is Map || rl['secondary'] is Map)) return rl;
      for (final v in j.values) {
        final r = _findRateLimits(v);
        if (r != null) return r;
      }
    } else if (j is List) {
      for (final v in j) {
        final r = _findRateLimits(v);
        if (r != null) return r;
      }
    }
    return null;
  }

  /// Codex 세션 기록의 한 줄(JSON) → [기본 구간, 보조 구간]. [at] = 그 줄이 적힌 시각.
  static List<UsageWindow> parseCodex(String line, {DateTime? at}) {
    try {
      final j = jsonDecode(line);
      final rl = _findRateLimits(j);
      if (rl == null) return [];
      final stamp = at ?? (j is Map ? _time(j['timestamp']) : null) ?? DateTime.now();
      UsageWindow? w(String key) {
        final m = rl[key] as Map?;
        final used = (m?['used_percent'] as num?)?.toDouble();
        if (m == null || used == null) return null;
        final minutes = (m['window_minutes'] as num?)?.toInt() ?? 0;
        DateTime? reset = _time(m['resets_at']);
        final inSec = (m['resets_in_seconds'] as num?)?.toInt();
        if (reset == null && inSec != null) reset = stamp.add(Duration(seconds: inSec));
        return UsageWindow(minutes, used, reset);
      }

      return [w('primary'), w('secondary')].whereType<UsageWindow>().toList();
    } catch (_) {
      return [];
    }
  }

  /// 공식 사용량 페이지.
  static const usagePage = {
    'claude': 'https://claude.ai/settings/usage',
    'openai': 'https://chatgpt.com/codex/settings/usage',
    'gemini': 'https://aistudio.google.com/usage',
  };
}
