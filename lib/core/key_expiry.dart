/// API 키 만료 경고 — 클라이언트 키/상태 화면 배지 + 재발급 안내에 쓰는 순수 로직.
/// 네트워크/저장소에 의존하지 않아 테스트로 전부 검증한다.
library;

import 'i18n.dart';

enum KeyExpiryLevel { ok, soon, expired }

/// 업체 하나의 만료 상태.
class KeyExpiryStatus {
  final String providerId;
  final DateTime? expiresAt;
  final KeyExpiryLevel level;
  final int daysLeft; // 남은 일수(만료 시 음수, 날짜 없으면 0)
  const KeyExpiryStatus(this.providerId, this.expiresAt, this.level, this.daysLeft);

  bool get needsAttention => level != KeyExpiryLevel.ok;

  /// 사용자용 짧은 안내(5개 언어 대신 UI에서 번역; 여기선 한국어 기본).
  String get message {
    switch (level) {
      case KeyExpiryLevel.expired:
        return T.s('만료됨 — 재발급 필요');
      case KeyExpiryLevel.soon:
        return daysLeft <= 0 ? T.s('오늘 만료') : T.s('{0}일 후 만료', [daysLeft]);
      case KeyExpiryLevel.ok:
        return T.s('정상');
    }
  }
}

class KeyExpiry {
  /// soon 경고를 띄우기 시작할 기본 기준(일).
  static const int defaultWarnDays = 7;

  /// 업체 하나 평가. expiry=null/빈 문자열이면 만료 추적 안 함(ok).
  static KeyExpiryStatus statusFor(String providerId, String? expiryIso,
      {DateTime? now, int warnDays = defaultWarnDays}) {
    final at = (expiryIso == null || expiryIso.trim().isEmpty)
        ? null
        : DateTime.tryParse(expiryIso.trim());
    if (at == null) return KeyExpiryStatus(providerId, null, KeyExpiryLevel.ok, 0);
    final n = now ?? DateTime.now();
    // 날짜 경계로 비교(시/분 무시) — "오늘 만료"가 이미 지난 것으로 잡히지 않게.
    final d0 = DateTime(n.year, n.month, n.day);
    final d1 = DateTime(at.year, at.month, at.day);
    final days = d1.difference(d0).inDays;
    final level = days < 0
        ? KeyExpiryLevel.expired
        : (days <= warnDays ? KeyExpiryLevel.soon : KeyExpiryLevel.ok);
    return KeyExpiryStatus(providerId, at, level, days);
  }

  /// 전체 업체 평가 → 경고 대상만(심각도·임박 순) 반환.
  static List<KeyExpiryStatus> warnings(Map<String, String> expiryByProvider,
      {DateTime? now, int warnDays = defaultWarnDays}) {
    final out = <KeyExpiryStatus>[];
    expiryByProvider.forEach((pid, iso) {
      final s = statusFor(pid, iso, now: now, warnDays: warnDays);
      if (s.needsAttention) out.add(s);
    });
    out.sort((a, b) {
      if (a.level != b.level) return a.level == KeyExpiryLevel.expired ? -1 : 1;
      return a.daysLeft.compareTo(b.daysLeft);
    });
    return out;
  }

  /// 상태바/탭 배지 숫자(경고+만료 개수).
  static int badgeCount(Map<String, String> expiryByProvider,
          {DateTime? now, int warnDays = defaultWarnDays}) =>
      warnings(expiryByProvider, now: now, warnDays: warnDays).length;

  /// 업체 재발급 링크(알려진 업체는 콘솔 바로가기, 모르면 빈 문자열).
  static String reissueUrl(String providerId) {
    const m = {
      'openai': 'https://platform.openai.com/api-keys',
      'anthropic': 'https://console.anthropic.com/settings/keys',
      'groq': 'https://console.groq.com/keys',
      'google': 'https://aistudio.google.com/app/apikey',
      'gemini': 'https://aistudio.google.com/app/apikey',
      'mistral': 'https://console.mistral.ai/api-keys',
      'openrouter': 'https://openrouter.ai/keys',
      'together': 'https://api.together.ai/settings/api-keys',
      'deepseek': 'https://platform.deepseek.com/api_keys',
    };
    return m[providerId.toLowerCase()] ?? '';
  }
}
