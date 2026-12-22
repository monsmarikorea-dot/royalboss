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
        service: 'hub', // 루프백 시드(admin 전용)와 무관하게 순수 중복제거만 확인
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

  group('같은 PC 공존 + 그룹 자동 재접속', () {
    test('루프백 후보로 같은 PC의 관리 서버(31600)를 찾는다', () async {
      final u = await Discovery.find(
        current: '',
        known: const [], // 알려진 주소 없이도 루프백으로 로컬 서버 발견
        key: 'k',
        serverId: 's',
        service: 'admin',
        prober: (url) async => url == 'http://127.0.0.1:31600' ? url : null,
      );
      expect(u, 'http://127.0.0.1:31600');
    });

    test('관리 서버(31600)와 허브 게이트웨이(31500) 기본 포트가 달라 같은 PC 충돌 없음', () {
      expect(Discovery.loopbackCandidates().first, contains(':31600'));
      expect(Discovery.loopbackCandidates().first, isNot(contains(':31500')));
    });
  });

  group('페이크 서버 디코이 (리버싱 방해)', () {
    test('진짜 주소를 가짜들 사이에 섞고, 진짜는 그대로 들어 있다', () {
      final real = ['https://real.admin:443'];
      final blended = Discovery.blendDecoys(real, count: 6, seed: 7);
      expect(blended, contains('https://real.admin:443'));
      expect(blended.length, 7); // 진짜 1 + 가짜 6
      expect(blended.toSet().length, blended.length); // 중복 없음
    });

    test('같은 seed면 순서가 재현되고(결정적), 진짜가 맨 앞이 아닐 수 있다', () {
      final a = Discovery.blendDecoys(['https://real.admin:443'], seed: 42);
      final b = Discovery.blendDecoys(['https://real.admin:443'], seed: 42);
      expect(a, b);
    });

    test('디코이가 먼저 와도 find는 검증 통과하는 진짜 서버만 고른다(안전)', () async {
      const real = 'https://real.admin:443';
      final blended = Discovery.blendDecoys([real], count: 8, seed: 3);
      // 진짜가 목록 맨 앞이 아님을 전제로, 디코이는 모두 검증 실패.
      final u = await Discovery.find(
        current: '',
        known: blended,
        key: 'k',
        serverId: 's',
        prober: (url) async => url == real ? url : null, // 진짜만 nonce 서명 통과
      );
      expect(u, real);
    });
  });
}
