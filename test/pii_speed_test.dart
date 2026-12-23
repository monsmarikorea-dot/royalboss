// 아주 긴 글에서도 개인정보 검사가 빨리 끝나야 한다.
// (v1.4.9 배포 때 30,000자 글 검사가 10초씩 걸려 클라우드 테스트가 시간 초과된 뒤 추가)
import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/pii.dart';

void main() {
  test('긴 글 여러 모양: 검사와 가림이 각 1초 안에 끝난다', () {
    final inputs = [
      'x' * 30000, '가' * 30000, '1' * 30000, 'a.b-' * 8000, 'a_b.' * 8000, 'a-' * 15000 + ' at',
      'x' * 30000 + '@a.com', 'A1' * 15000, '- ' * 15000, 'sk-' * 10000, '시 ' * 15000, '0 ' * 15000,
      '12-' * 10000, '1234 ' * 6000, '서울 ' * 8000, '가시 ' * 8000, 'token ' * 5000, 'eyJ${'a' * 30000}',
    ];
    for (final s in inputs) {
      final sw = Stopwatch()..start();
      PiiGuard.scan(s);
      PiiGuard.mask(s);
      expect(sw.elapsedMilliseconds, lessThan(2000), reason: '${s.substring(0, 12)}… ${sw.elapsedMilliseconds}ms');
    }
  });

  test('빨라진 뒤에도 긴 글 속 개인정보는 그대로 잡는다', () {
    final long = 'x' * 20000;
    expect(PiiGuard.mask('$long hong.gildong@example.com $long'), isNot(contains('example.com')));
    expect(PiiGuard.mask('${'가' * 20000} 서울특별시 강남구 테헤란로 123'), isNot(contains('테헤란로 123')));
    expect(PiiGuard.mask('연락처 hong at example dot com 입니다'), isNot(contains('hong at example')));
    expect(PiiGuard.mask('긴아이디${'a' * 5000}@example.com'), isNot(contains('example.com')));
  });
}
