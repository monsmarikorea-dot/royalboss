import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/i18n.dart';

/// 5개 언어(한·영·중·일·독)가 같은 키를 빠짐없이 갖추도록 강제.
void main() {
  test('모든 언어 사전이 한국어 사전과 같은 키를 가진다', () {
    final ko = T.keysOf('ko');
    for (final l in T.names.keys) {
      expect(ko.difference(T.keysOf(l)), isEmpty, reason: '$l 에 빠진 키');
      expect(T.keysOf(l).difference(ko), isEmpty, reason: '$l 에만 있는 키');
    }
  });

  test('언어를 바꾸면 그 언어 문구가 나온다', () {
    final before = T.lang;
    addTearDown(() => T.lang = before);
    T.lang = 'de';
    expect(T.of('apply'), 'Zugang beantragen');
    T.lang = 'ja';
    expect(T.of('gateTitle'), contains('グループ'));
    T.lang = 'zh';
    expect(T.of('checkStatus'), '查看状态');
    T.lang = 'en';
    expect(T.of('gatePending'), contains('approval'));
  });
}
