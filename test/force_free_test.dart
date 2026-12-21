import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/catalog.dart';
import 'package:royalboss/core/router.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<LlmRouter> router() async {
  SharedPreferences.setMockInitialValues({});
  final s = await Settings.load();
  return LlmRouter(Catalog(s), s);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FreeLLMAPI 강제 규칙 (보조 작업은 무조건 무료 티어)', () {
    test('기본으로 백업·테스트·리서치·회의·리뷰·톡·뮤직이 강제 대상', () async {
      final r = await router();
      for (final k in ['backup', 'test', 'research', 'meeting', 'review', 'talk', 'music']) {
        expect(r.strategyFor(k), 'auto:free', reason: '$k 은 무료 티어 강제');
      }
    });

    test('강제 대상이 아니면 요청한 전략 그대로(메인 대화·핵심 코딩)', () async {
      final r = await router();
      expect(r.strategyFor('chat'), 'auto');
      expect(r.strategyFor('coding', fallback: 'auto:smart'), 'auto:smart');
    });

    test("'task:<종류>' 모델 지정을 강제 규칙으로 해석", () async {
      final r = await router();
      expect(r.resolveStrategy('task:research'), 'auto:free');
      expect(r.resolveStrategy('auto:task:meeting'), 'auto:free');
      expect(r.resolveStrategy('task:coding'), 'auto', reason: '목록에 없으면 일반');
      expect(r.resolveStrategy('auto'), 'auto');
      expect(r.resolveStrategy('auto:smart'), 'auto:smart');
    });

    test('강제 목록은 저장·복원된다', () async {
      SharedPreferences.setMockInitialValues({});
      final s = await Settings.load();
      s.forceFreeFor = {'research', 'music'};
      await s.save();
      final s2 = await Settings.load();
      expect(s2.forceFreeFor, {'research', 'music'});
    });
  });
}
