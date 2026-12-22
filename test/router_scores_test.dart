import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  final a = await AppState.create();
  return a;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('라우터 3축 라이브 점수 (신뢰성/속도/지능) — FreeLLMAPI 대등+', () {
    test('기록 없으면 신뢰성 50·속도는 품질 기반 추정·지능=품질', () async {
      final a = await fresh();
      final p = Provider(id: 'x', name: 'X', baseUrl: 'http://x/v1', tier: Tier.keyless, quality: 80);
      final s = a.router.scores(p);
      expect(s.reliability, 50, reason: '기록 없을 때 성공률 0.5');
      expect(s.intelligence, 80);
      expect(s.speed, 64, reason: '품질 80 × 0.8');
    });

    test('빠른 성공 기록이 쌓이면 속도·신뢰성 상승', () async {
      final a = await fresh();
      final p = Provider(id: 'y', name: 'Y', baseUrl: 'http://y/v1', tier: Tier.keyless, quality: 70);
      for (var i = 0; i < 10; i++) {
        a.router.records.add(RequestRecord(DateTime.now(), 'y', 'm', true, 200, 100));
      }
      final s = a.router.scores(p);
      expect(s.reliability, 100);
      expect(s.speed, 100, reason: 'p50 200ms ≤ 300 → 만점');
    });

    test('느리고 실패 섞인 기록이면 점수 하락', () async {
      final a = await fresh();
      final p = Provider(id: 'z', name: 'Z', baseUrl: 'http://z/v1', tier: Tier.keyless, quality: 60);
      for (var i = 0; i < 5; i++) {
        a.router.records.add(RequestRecord(DateTime.now(), 'z', 'm', true, 8000, 100));
        a.router.records.add(RequestRecord(DateTime.now(), 'z', 'm', false, 8000, 0));
      }
      final s = a.router.scores(p);
      expect(s.reliability, 50, reason: '성공률 0.5');
      expect(s.speed, 0, reason: 'p50 ≥ 8000ms → 0');
      expect(s.intelligence, 60);
    });

    test('모든 점수는 0~100 범위', () async {
      final a = await fresh();
      final p = Provider(id: 'w', name: 'W', baseUrl: 'http://w/v1', tier: Tier.keyless, quality: 100);
      final s = a.router.scores(p);
      for (final v in [s.reliability, s.speed, s.intelligence]) {
        expect(v, inInclusiveRange(0, 100));
      }
    });
  });
}
