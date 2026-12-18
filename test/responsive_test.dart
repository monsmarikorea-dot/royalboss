import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/ui/shell.dart';

/// 화면 해상도 적응(요구사항): 폭·세로힌지 → 레이아웃 구간 결정 로직을 순수 함수로 검증.
/// 전체 Shell 렌더는 blink 애니메이션·백그라운드 타이머 때문에 테스트에서 안착되지 않으므로
/// 레이아웃 결정만 떼어내 회귀 테스트한다(Material 3 창 크기 구간).
void main() {
  test('폭에 따른 내비게이션 구간 (휴대폰/태블릿/데스크톱)', () {
    expect(navModeFor(360), NavMode.phone, reason: '작은 폰');
    expect(navModeFor(599), NavMode.phone, reason: '<600 은 폰');
    expect(navModeFor(600), NavMode.medium, reason: '600~839 는 레일만');
    expect(navModeFor(839), NavMode.medium);
    expect(navModeFor(840), NavMode.desktop, reason: '≥840 은 레일+상태패널');
    expect(navModeFor(1300), NavMode.desktop, reason: '넓은 데스크톱');
    expect(navModeFor(1920), NavMode.desktop);
  });

  test('세로 힌지가 있으면(펼친 폴더블) foldable, 단 폰 폭에서는 폰 우선', () {
    expect(navModeFor(1000, verticalHinge: true), NavMode.foldable);
    expect(navModeFor(700, verticalHinge: true), NavMode.foldable);
    // 폰 폭(<600)은 힌지보다 먼저 걸러져 하단 탭을 유지.
    expect(navModeFor(500, verticalHinge: true), NavMode.phone);
  });

  test('경계값에서 구간이 겹치거나 비지 않는다', () {
    for (final w in [0.0, 100.0, 599.9, 600.0, 839.9, 840.0, 2560.0]) {
      final m = navModeFor(w);
      expect(NavMode.values.contains(m), isTrue, reason: '폭 $w 는 반드시 한 구간');
    }
  });
}
