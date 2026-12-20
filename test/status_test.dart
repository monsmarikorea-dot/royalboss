import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.create();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('라이브 상태 + 무료 잔량 + 종목 여력', () {
    test('상태 항목에 종목·무료여부·리셋시각·남은여력이 담긴다', () async {
      final a = await fresh();
      final s = a.router.statusSummary();
      expect(s, isNotEmpty);
      final e = s.first;
      expect(e.containsKey('modality'), isTrue);
      expect(e.containsKey('free'), isTrue);
      expect(e.containsKey('resetAt'), isTrue);
      expect(e.containsKey('remainingTokens'), isTrue);
      // 리셋 시각은 미래(사용자 지역 자정)
      expect(DateTime.parse(e['resetAt'] as String).isAfter(DateTime.now()), isTrue);
    });

    test('종목별 여력 요약 — 이미지는 2곳 이상, 텍스트는 1곳 이상 사용 가능', () async {
      final a = await fresh();
      final m = a.router.modalitySummary();
      final img = m.firstWhere((x) => x['modality'] == 'image', orElse: () => {});
      final txt = m.firstWhere((x) => x['modality'] == 'text', orElse: () => {});
      expect(img['total'], greaterThanOrEqualTo(2));
      expect(img['usable'], greaterThanOrEqualTo(2), reason: '키 없이 되는 이미지 2곳');
      expect(txt['usable'], greaterThanOrEqualTo(1), reason: '키 없는 텍스트 업체 1곳 이상');
    });
  });
}
