import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/discovery.dart';

void main() {
  group('네트워크 연결 실패 → 자동으로 다른 주소 찾기', () {
    test('지금 주소가 죽으면 기억해 둔 주소 중 되는 곳으로 재연결', () async {
      final u = await Discovery.find(
        current: 'http://dead.old:1',
        known: const ['http://also.dead:2', 'http://good.now:3'],
        key: 'k',
        serverId: 's',
        prober: (url) async => url == 'http://good.now:3' ? url : null, // 이 주소만 응답
      );
      expect(u, 'http://good.now:3');
    });

    test('되는 주소가 하나도 없으면 null (가짜 서버에 토큰 안 보냄)', () async {
      final u = await Discovery.find(
        current: 'http://dead:1',
        known: const [],
        key: 'k',
        serverId: 's',
        prober: (_) async => null,
      );
      expect(u, isNull);
    });

    test('같은 주소는 한 번만 확인(중복 제거)', () async {
      var calls = 0;
      final u = await Discovery.find(
        current: 'http://x:1',
        known: const ['http://x:1', 'http://x:1'],
        key: 'k',
        serverId: 's',
        prober: (_) async {
          calls++;
          return null;
        },
      );
      expect(u, isNull);
      expect(calls, 1, reason: '중복 주소는 한 번만 시도');
    });
  });

  group('서버 여러 대면 장애 적은(부하 낮고 빠른) 서버 선택', () {
    test('부하가 가장 낮은 서버를 고른다', () {
      final best = Discovery.pickBest([
        ServerHealth('http://a', ok: true, rttMs: 20, load: 0.9),
        ServerHealth('http://b', ok: true, rttMs: 80, load: 0.1),
        ServerHealth('http://c', ok: false, rttMs: 5, load: 0.0),
      ]);
      expect(best, 'http://b');
    });

    test('부하가 같으면 더 빠른 서버', () {
      final best = Discovery.pickBest([
        ServerHealth('http://slow', ok: true, rttMs: 200, load: 0.3),
        ServerHealth('http://fast', ok: true, rttMs: 30, load: 0.3),
      ]);
      expect(best, 'http://fast');
    });

    test('확인된 서버가 없으면 null', () {
      expect(Discovery.pickBest([ServerHealth('http://x', ok: false)]), isNull);
    });
  });
}
