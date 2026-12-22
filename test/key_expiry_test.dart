import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/key_expiry.dart';

void main() {
  final now = DateTime(2026, 12, 22, 10);

  group('API 키 만료 경고', () {
    test('만료일 없으면 ok', () {
      final s = KeyExpiry.statusFor('openai', null, now: now);
      expect(s.level, KeyExpiryLevel.ok);
      expect(s.needsAttention, isFalse);
    });

    test('기준일(7일) 밖은 ok', () {
      final s = KeyExpiry.statusFor('openai', '2027-01-30', now: now);
      expect(s.level, KeyExpiryLevel.ok);
      expect(s.daysLeft, greaterThan(7));
    });

    test('기준일 안이면 soon + 남은 일수', () {
      final s = KeyExpiry.statusFor('groq', '2026-12-27', now: now);
      expect(s.level, KeyExpiryLevel.soon);
      expect(s.daysLeft, 5);
      expect(s.message, contains('5일'));
    });

    test('오늘 만료는 soon(0일)', () {
      final s = KeyExpiry.statusFor('groq', '2026-12-22', now: now);
      expect(s.level, KeyExpiryLevel.soon);
      expect(s.daysLeft, 0);
      expect(s.message, '오늘 만료');
    });

    test('지난 날짜는 expired(음수)', () {
      final s = KeyExpiry.statusFor('openai', '2026-12-20', now: now);
      expect(s.level, KeyExpiryLevel.expired);
      expect(s.daysLeft, lessThan(0));
      expect(s.message, contains('재발급'));
    });

    test('경고 목록은 만료 먼저, 그다음 임박 순', () {
      final w = KeyExpiry.warnings({
        'ok1': '2027-06-01',
        'soon5': '2026-12-27',
        'soon2': '2026-12-24',
        'dead': '2026-12-10',
      }, now: now);
      expect(w.map((e) => e.providerId), ['dead', 'soon2', 'soon5']);
      expect(KeyExpiry.badgeCount({
        'ok1': '2027-06-01',
        'soon5': '2026-12-27',
        'dead': '2026-12-10',
      }, now: now), 2);
    });

    test('알려진 업체 재발급 링크 제공, 모르면 빈 문자열', () {
      expect(KeyExpiry.reissueUrl('OpenAI'), contains('openai.com'));
      expect(KeyExpiry.reissueUrl('anthropic'), contains('anthropic.com'));
      expect(KeyExpiry.reissueUrl('듣보업체'), '');
    });
  });
}
