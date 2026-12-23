// 강제 규칙(12/23): 개인정보는 절대 무료 AI로 넘기지 않는다.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/catalog.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/pii.dart';
import 'package:royalboss/core/router.dart';
import 'package:royalboss/core/settings.dart';
import 'package:royalboss/hub/cli.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  group('감지 범위', () {
    test('주소·비밀번호·운전면허도 가린다', () {
      const t = '주소는 경기도 성남시 분당구 판교로 235, 비밀번호는 abcd1234! 면허 11-22-333333-44';
      final kinds = PiiGuard.scan(t).map((f) => f.kind).toSet();
      expect(kinds, containsAll(['주소', '비밀번호', '운전면허번호']));
      final m = PiiGuard.mask(t);
      expect(m, isNot(contains('판교로')));
      expect(m, isNot(contains('abcd1234')));
      expect(m, isNot(contains('333333')));
    });

    test('평범한 글은 건드리지 않는다', () {
      for (final t in ['오늘 서울 날씨 어때?', '비밀번호를 잊어버렸을 때 어떻게 해?', '부산시 맛집 추천해줘', 'How do I reset a password?']) {
        expect(PiiGuard.scan(t), isEmpty, reason: t);
      }
    });
  });

  group('메이저 판정', () {
    test('FreeLLMapi와 Anthropic 호환 프록시는 메이저가 아니다', () async {
      final s = await Settings.load();
      final r = LlmRouter(Catalog(s), s);
      final free = Catalog.frameProviders(s).firstWhere((p) => p.id == 'freellmapi');
      expect(r.isMajor3(free), false);
      expect(r.isMajor3(Provider(id: 'x', name: 'x', kind: ApiKind.anthropic, tier: Tier.keyed, baseUrl: 'http://127.0.0.1:31415/v1')), false);
      expect(r.isMajor3(Provider(id: 'y', name: 'y', kind: ApiKind.anthropic, tier: Tier.keyed, baseUrl: 'https://api.anthropic.com/v1')), true);
    });

    test('관리자 허용 목록에 무료 업체가 들어 있어도 허용으로 치지 않는다', () async {
      final s = (await Settings.load())..piiAllowed = ['freellmapi', 'groq', 'claude'];
      final r = LlmRouter(Catalog(s), s);
      final free = Catalog.frameProviders(s).firstWhere((p) => p.id == 'freellmapi');
      expect(r.piiAllowed(free), false);
      expect(r.piiAllowed(Provider(id: 'groq', name: 'Groq', tier: Tier.keyed, baseUrl: 'https://api.groq.com/openai/v1')), false);
      expect(r.piiAllowed(Provider(id: 'claude', name: 'Claude', kind: ApiKind.anthropic, tier: Tier.premium, baseUrl: 'https://api.anthropic.com/v1')), true);
    });
  });

  group('프로젝트 실행(Claude Code를 Free AI에 붙인 항목)', () {
    test('개인정보가 든 명령은 Free AI로 실행하지 않고 멈춘다', () async {
      final cli = CliManager();
      final blocked = <String>[];
      cli.onPiiBlocked = (e, f) => blocked.add('$e:${f.map((x) => x.kind).join(',')}');
      final dir = Directory.systemTemp.createTempSync('rb_pii');
      addTearDown(() => dir.deleteSync(recursive: true));
      final p = Project('t', dir.path);
      final ev = await cli.run(p, '고객 홍길동 010-1234-5678 에게 문자 보내는 코드 짜줘', order: ['claude@free']).toList();
      expect(ev.single.kind, 'error');
      expect(ev.single.text, contains('전화번호'));
      expect(blocked.single, startsWith('claude@free:'));
      expect(cli.running, 0);
    });
  });

  group('관리자', () {
    test('무료·외부 업체에는 개인정보 허용을 줄 수 없고, 메이저만 된다', () async {
      final dir = Directory.systemTemp.createTempSync('rb_adm');
      addTearDown(() => dir.deleteSync(recursive: true));
      final s = AdminServer(File('${dir.path}/admin.json'));
      await s.load();
      await s.createAccount('kim', 'abcd1234');
      for (final bad in ['groq', 'freellmapi', 'openrouter', 'local-x']) {
        await expectLater(s.allowPii('kim', bad, true), throwsStateError, reason: bad);
      }
      await s.allowPii('kim', 'claude', true);
      expect(((s.accounts['kim'] as Map)['perms'] as Map)['piiProviders'], ['claude']);
      // 요청으로 들어와도 승인되지 않는다.
      final req = await s.addRequest('kim', 'pii', 'groq');
      await s.decide(req['id'] as String, true);
      expect(req['status'], 'denied');
      expect(((s.accounts['kim'] as Map)['perms'] as Map)['piiProviders'], ['claude']);
    });
  });
}
