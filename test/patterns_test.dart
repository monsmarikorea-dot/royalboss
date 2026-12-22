import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/catalog.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:royalboss/core/pii.dart';

/// 다양한 패턴 집중 테스트 (새벽 QA). 개인정보 차단·업체 파싱·다국어 폴백 등
/// 실제 입력이 섞이는 지점을 여러 형태로 두드려 누출/오작동을 찾는다.
void main() {
  group('개인정보 차단 — 다양한 실제 형식', () {
    test('각 종류가 가려진다', () {
      const cases = {
        '주민등록번호': '제 번호는 900101-1234567 입니다',
        '카드번호': '카드 1234-5678-9012-3456 로 결제',
        '전화번호': '연락처 010-1234-5678',
        '이메일': 'me@example.co.kr 로 메일',
        '계좌번호': '우리 1002-345-678901 입금',
        '여권번호': '여권 M12345678',
        'IP 주소': '서버 192.168.0.1 접속',
      };
      cases.forEach((kind, text) {
        final masked = PiiGuard.mask(text);
        expect(masked.contains('[가림:'), isTrue, reason: '$kind 미가림: $text');
        // 원래 숫자/값이 그대로 남지 않아야 함
        expect(masked, isNot(contains(text.replaceAll(RegExp(r'[^0-9A-Za-z@.\-]'), '').substring(0, 6))),
            reason: '$kind 원본 일부가 남음');
      });
    });

    test('API 키 여러 공급자 형식이 가려진다', () {
      for (final k in [
        'sk-ant-abcdefghij1234567890XYZ',
        'gsk_ABCDEFGHIJKLMNOPQRSTuvwx',
        'AIzaSyA1234567890abcdefghijklmnopqrstuv',
        'sk-abcdefghij1234567890',
      ]) {
        expect(PiiGuard.mask('키: $k 사용').contains(k), isFalse, reason: '키 노출: $k');
      }
    });

    test('여러 개인정보가 한 문장에 섞여도 모두 가린다', () {
      const t = '홍길동 010-1234-5678, gil@test.com, 900101-1234567, 카드 1234 5678 9012 3456';
      final m = PiiGuard.mask(t);
      for (final leak in ['010-1234-5678', 'gil@test.com', '900101-1234567', '1234 5678 9012 3456']) {
        expect(m.contains(leak), isFalse, reason: '누출: $leak');
      }
    });

    test('평범한 문장은 건드리지 않는다 (오탐 방지)', () {
      const t = '내일 3시에 회의하고 보고서 2건 정리하자';
      expect(PiiGuard.mask(t), t);
      expect(PiiGuard.scan(t), isEmpty);
    });
  });

  group('업체 목록 파싱 (awesome-freellm-apis 표)', () {
    test('표에서 업체명·주소를 뽑고, 깨진 줄은 건너뛴다', () {
      // 실제 소스(awesome-freellm-apis)의 "Quick Reference" 형식: Base URL은 백틱, Key는 href 링크
      const md = '''
## Quick Reference
| Provider | Base URL | Key | Notes |
| --- | --- | --- | --- |
| Groq | `https://api.groq.com/openai/v1` | <a href="https://console.groq.com/keys">keys</a> | fast |
| Cerebras | `https://api.cerebras.ai/v1` | <a href="https://cloud.cerebras.ai">keys</a> | |
| | | | |
''';
      final ps = Catalog.parse(md);
      expect(ps, isNotEmpty);
      expect(ps.any((p) => p.name.toLowerCase().contains('groq')), isTrue);
      expect(ps.every((p) => p.name.trim().isNotEmpty), isTrue);
    });
  });

  group('다국어 폴백', () {
    test('각 언어로 번역되고, 사전에 없는 키는 키 그대로', () {
      T.lang = 'en';
      expect(T.of('chat'), 'Chat');
      T.lang = 'ja'; // 예전엔 한국어로 떨어지던 키도 이제 일본어
      expect(T.of('safeMode'), 'セーフモードで起動しました');
      T.lang = 'zh';
      expect(T.of('이런키는없음_xyz'), '이런키는없음_xyz'); // 사전에 없으면 키 그대로
      T.lang = 'ko'; // 원복
    });
  });
}
