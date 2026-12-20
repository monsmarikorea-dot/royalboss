import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.create();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('업데이트 검색 (10분 리서치 → 찾으면 설치)', () {
    test('새 업체를 찾으면 바로 설치하고 결과를 알린다', () async {
      final a = await fresh();
      a.updateSearch.finder = () async => [
            Provider(id: 'newco-x', name: 'NewCo X', baseUrl: 'https://api.newco.example/v1', signup: 'registration', quality: 60),
          ];
      await a.updateSearch.start(budget: const Duration(seconds: 5));
      expect(a.updateSearch.found.map((p) => p.id), contains('newco-x'));
      expect(a.catalog.byId('newco-x'), isNotNull, reason: '찾은 업체가 카탈로그에 설치됨');
      expect(a.catalog.byId('newco-x')!.isNew, isTrue);
      expect(a.updateSearch.status, contains('설치'));
      expect(a.updateSearch.running, isFalse);
    });

    test('카드 필요 업체는 찾아도 설치되지 않는다(메이저3 예외 규칙 유지)', () async {
      final a = await fresh();
      a.updateSearch.finder = () async => [
            Provider(id: 'cardco', name: 'CardCo', baseUrl: 'https://x/v1', signup: 'card', quality: 60),
          ];
      await a.updateSearch.start(budget: const Duration(seconds: 5));
      expect(a.catalog.byId('cardco'), isNull, reason: '카드 요구 업체는 load()에서 제외');
    });

    test('새 게 없으면 최신 상태로 알린다', () async {
      final a = await fresh();
      a.updateSearch.finder = () async => [];
      await a.updateSearch.start(budget: const Duration(seconds: 5));
      expect(a.updateSearch.found, isEmpty);
      expect(a.updateSearch.status, contains('최신'));
    });

    test('채팅 "업데이트 검색"이 검색을 시작한다', () async {
      final a = await fresh();
      a.updateSearch.finder = () async => [];
      await a.send('업데이트 검색해줘');
      expect(a.chat.any((m) => m.content.contains('업데이트 검색을 시작')), isTrue);
    });
  });
}
