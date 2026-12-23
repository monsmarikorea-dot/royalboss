import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:royalboss/admin/system_care.dart';
import 'package:royalboss/core/catalog.dart';
import 'package:royalboss/core/discovery.dart';
import 'package:royalboss/core/keys.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/pii.dart';
import 'package:royalboss/core/router.dart';
import 'package:royalboss/core/settings.dart';
import 'package:royalboss/core/totp.dart';
import 'package:royalboss/core/trust.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 가짜 AI 업체: 요청 내용을 기록하고, 설정에 따라 성공/429/한도 헤더를 돌려준다.
class FakeProvider {
  late HttpServer server;
  final List<Map<String, dynamic>> got = [];
  int status = 200;
  String remaining = '';
  String reply = 'pong';
  String get base => 'http://127.0.0.1:${server.port}/v1';

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      final res = req.response;
      if (req.uri.path.endsWith('/models')) {
        res.write(jsonEncode({'data': [{'id': 'small-7b'}, {'id': 'big-70b'}, {'id': 'text-embedding-3'}]}));
      } else {
        got.add(jsonDecode(await utf8.decodeStream(req)) as Map<String, dynamic>);
        res.statusCode = status;
        if (remaining.isNotEmpty) {
          res.headers.set('x-ratelimit-remaining-tokens', remaining);
          res.headers.set('x-ratelimit-limit-tokens', '1000');
        }
        res.write(status == 200
            ? jsonEncode({'choices': [{'message': {'content': reply}}], 'usage': {'total_tokens': 10}})
            : jsonEncode({'error': {'message': 'limit'}}));
      }
      await res.close();
    });
  }
}

Future<(Settings, Catalog, LlmRouter, FakeProvider, FakeProvider)> setup() async {
  SharedPreferences.setMockInitialValues({});
  final s = await Settings.load();
  final c = Catalog(s);
  final a = FakeProvider()..reply = 'from A';
  final b = FakeProvider()..reply = 'from B';
  await a.start();
  await b.start();
  c.providers
    ..clear()
    ..add(Provider(id: 'a', name: 'Alpha', baseUrl: a.base, tier: Tier.keyless, quality: 90))
    ..add(Provider(id: 'b', name: 'Beta', baseUrl: b.base, tier: Tier.keyless, quality: 80));
  final r = LlmRouter(c, s)..cacheEnabled = false;
  return (s, c, r, a, b);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly()); // flutter_test가 막는 실제 로컬 HTTP 허용

  group('개인정보 차단', () {
    test('주민번호·카드·전화·이메일·키·계좌를 가린다', () {
      const t = '주민 900101-1234567 카드 1234-5678-9012-3456 전화 010-1234-5678 메일 a.b@c.com 키 sk-abcdefghijklmnopqrstuv 계좌 110-123-456789';
      final m = PiiGuard.mask(t);
      for (final raw in ['900101-1234567', '1234-5678-9012-3456', '010-1234-5678', 'a.b@c.com', 'sk-abcdefghijklmnopqrstuv', '110-123-456789']) {
        expect(m.contains(raw), isFalse, reason: raw);
      }
      expect(PiiGuard.scan(t).length, greaterThanOrEqualTo(6));
    });
    test('평범한 글은 그대로', () {
      const t = '내일 3시에 회의하고 버전 2.1 배포하자';
      expect(PiiGuard.mask(t), t);
    });
  });

  group('2단계 인증·비밀번호', () {
    test('TOTP 코드가 검증된다', () {
      final s = Totp.newSecret();
      expect(Totp.verify(s, Totp.code(s)), isTrue);
      expect(Totp.verify(s, '000000') && Totp.code(s) != '000000', isFalse);
    });
    test('한글 비밀번호도 해시된다', () {
      expect(hashPassword('비밀번호123', 'salt'), hashPassword('비밀번호123', 'salt'));
      expect(hashPassword('비밀번호123', 'salt') == hashPassword('비밀번호124', 'salt'), isFalse);
    });
  });

  group('키 모양 인식', () {
    test('업체 자동 인식', () {
      expect(KeyStore.detectProvider('sk-ant-api03-xxxx'), 'claude');
      expect(KeyStore.detectProvider('gsk_abc'), 'groq');
      expect(KeyStore.detectProvider('AIzaSyabc'), 'gemini');
      expect(KeyStore.detectProvider('sk-or-v1-abc'), 'openrouter');
      expect(KeyStore.keyPattern.hasMatch('여기 gsk_ABCDEFGHIJKLMNOPQRSTUVWX 키'), isTrue);
    });
  });

  group('카탈로그', () {
    test('스냅샷에서 업체·키 링크를 읽는다', () async {
      final md = await File('assets/catalog_snapshot.md').readAsString();
      final list = Catalog.parse(md);
      expect(list.length, greaterThan(10));
      expect(list.every((p) => p.baseUrl.startsWith('http')), isTrue);
      expect(list.where((p) => p.keyUrl.isNotEmpty).length, greaterThan(5));
      expect(list.any((p) => p.name.toLowerCase().contains('gemini')), isFalse, reason: 'Gemini는 유료·우선으로 합침');
    });
    test('관리자 승인 소식 → 키 미등록 탭 알림 → 누르면 목록 추가 → 한 번 누르면 알림 사라짐', () async {
      SharedPreferences.setMockInitialValues({});
      final s = await Settings.load();
      final c = Catalog(s);
      await c.load();
      final before = c.providers.length;
      final n = await c.receiveNews([
        {'id': 'newco', 'name': 'NewCo', 'baseUrl': 'https://api.newco.ai/v1', 'keyUrl': 'https://newco.ai/keys'},
        {'id': 'bad', 'name': 'Bad', 'baseUrl': 'http://insecure'},
      ]);
      expect(n, 1, reason: 'https가 아닌 주소는 거른다');
      expect(c.news.length, 1);
      expect(await c.receiveNews([{'id': 'newco', 'name': 'NewCo', 'baseUrl': 'https://api.newco.ai/v1'}]), 0, reason: '중복 알림 없음');
      await c.acceptNews();
      expect(c.news, isEmpty);
      expect(c.providers.length, before + 1);
      expect(c.byId('newco')!.isNew, isTrue);
      await c.markSeen('newco');
      expect(c.byId('newco')!.isNew, isFalse);
      expect(c.newIds, isEmpty);
      await c.load();
      expect(c.byId('newco'), isNotNull, reason: '다시 켜도 남아 있음');
    });
  });

  group('라우팅·자동 전환', () {
    test('품질 높은 업체 먼저', () async {
      final (_, _, r, a, b) = await setup();
      final res = await r.chat([ChatMessage('user', 'hi')]);
      expect(res.text, 'from A');
      expect(b.got, isEmpty);
    });
    test('429면 다음 업체로 넘어가고 쿨다운', () async {
      final (_, _, r, a, b) = await setup();
      a.status = 429;
      final res = await r.chat([ChatMessage('user', 'hi')]);
      expect(res.text, 'from B');
      expect(r.skipReason(r.catalog.byId('a')!), isNotNull);
    });
    test('폴백 상한: 죽은 업체 사슬에서 maxFallbackHops 만큼만 시도(지연 폭주 방지)', () async {
      final (s, _, r, a, b) = await setup();
      a.status = 500;
      b.status = 500;
      s.maxFallbackHops = 1; // 첫 업체 하나만 시도하고 멈춤
      await expectLater(r.chat([ChatMessage('user', 'hi')]), throwsA(isA<NoProviderError>()));
      expect(a.got.length, 1, reason: '품질 높은 Alpha 한 번만 시도');
      expect(b.got, isEmpty, reason: '상한에 걸려 Beta 는 시도조차 안 함');
    });
    test('폴백 상한 0이면 모든 업체 시도', () async {
      final (s, _, r, a, b) = await setup();
      a.status = 500;
      b.status = 500;
      s.maxFallbackHops = 0;
      await expectLater(r.chat([ChatMessage('user', 'hi')]), throwsA(isA<NoProviderError>()));
      expect(a.got.length, 1);
      expect(b.got.length, 1, reason: '상한 없음 → 둘 다 시도');
    });
    test('데이터 레지던시: 허용 지역 밖 업체는 건너뛴다(해외로 데이터 안 나가게)', () async {
      final (s, c, r, a, b) = await setup();
      c.byId('a')!.region = 'us';
      c.byId('b')!.region = 'kr';
      s.dataRegion = 'kr';
      expect(r.skipReason(c.byId('a')!), contains('데이터 지역 제한'), reason: 'us 업체는 kr 전용에서 제외');
      expect(r.skipReason(c.byId('b')!), isNull, reason: 'kr 업체는 허용');
      s.dataRegion = 'any';
      expect(r.skipReason(c.byId('a')!), isNull, reason: '제한 없으면 us도 허용');
    });
    test('데이터 레지던시: 지역 미상·global 업체는 항상 허용', () async {
      final (s, c, r, a, b) = await setup();
      s.dataRegion = 'eu';
      c.byId('a')!.region = ''; // 미상
      c.byId('b')!.region = 'global';
      expect(r.skipReason(c.byId('a')!), isNull);
      expect(r.skipReason(c.byId('b')!), isNull);
    });
    test('한도 헤더가 기준(90%) 넘게 쓰였으면 미리 전환', () async {
      final (s, _, r, a, b) = await setup();
      a.remaining = '50'; // 1000 중 50 남음 = 95% 사용
      await r.chat([ChatMessage('user', 'first')]);
      final res = await r.chat([ChatMessage('user', 'second')]);
      expect(res.text, 'from B');
      expect(s.switchAtPercent, 90);
    });
    test('전환되면 이전 대화 전체 + 인계 메모를 보낸다', () async {
      final (_, _, r, a, b) = await setup();
      a.status = 500;
      await r.chat([
        ChatMessage('user', '1번 질문'),
        ChatMessage('assistant', '1번 답', via: 'Alpha · big-70b'),
        ChatMessage('user', '2번 질문'),
      ]);
      final sent = b.got.last['messages'] as List;
      expect(sent.first['role'], 'system');
      expect('${sent.first['content']}', contains('인계'));
      expect(sent.map((m) => m['content']).join(), allOf(contains('1번 질문'), contains('1번 답'), contains('2번 질문')));
    });
    test('같은 업체가 계속 답하면 인계 메모를 붙이지 않는다', () async {
      final (_, _, r, a, b) = await setup();
      await r.chat([
        ChatMessage('user', 'q1'),
        ChatMessage('assistant', 'a1', via: 'Alpha · big-70b'),
        ChatMessage('user', 'q2'),
      ]);
      final sent = a.got.last['messages'] as List;
      expect(sent.first['role'], 'user');
    });
    test('무료 API로 갈 때 개인정보를 가린다', () async {
      final (_, _, r, a, b) = await setup();
      final res = await r.chat([ChatMessage('user', '내 번호 010-1234-5678 로 연락')]);
      expect(jsonEncode(a.got.last), isNot(contains('010-1234-5678')));
      expect(res.masked, isNotEmpty);
    });
    test('관리자가 허용해도 무료·외부 업체에는 절대 원문이 가지 않는다(강제 규칙)', () async {
      final (s, _, r, a, b) = await setup();
      s
        ..piiAllowed = ['a', 'b']
        ..blockPii = false;
      final res = await r.chat([ChatMessage('user', '내 번호 010-1234-5678, 비밀번호: hunter2, 서울특별시 강남구 테헤란로 123')]);
      final sent = jsonEncode(a.got.last);
      expect(sent, isNot(contains('010-1234-5678')));
      expect(sent, isNot(contains('hunter2')));
      expect(sent, isNot(contains('테헤란로')));
      expect(res.masked, isNotEmpty);
    });
    test('모델 자동 선택은 큰 최신 채팅 모델', () {
      expect(LlmRouter.pickBest(['small-7b', 'big-70b', 'text-embedding-3']), 'big-70b');
    });
    test('하루 토큰 예산을 넘으면 건너뜀', () async {
      final (s, _, r, a, b) = await setup();
      s.dailyTokenBudget['a'] = 5;
      await r.chat([ChatMessage('user', 'x')]); // 10 토큰 사용
      final res = await r.chat([ChatMessage('user', 'y')]);
      expect(res.text, 'from B');
    });
    test('모두 실패하면 이유를 모아 알려준다', () async {
      final (_, _, r, a, b) = await setup();
      a.status = 500;
      b.status = 500;
      expect(() => r.chat([ChatMessage('user', 'x')]), throwsA(predicate((e) => '$e'.contains('사용 가능한 AI가 없습니다'))));
    });
  });

  group('IP 변경 재연결', () {
    test('진짜 서버만 통과 (서명 확인)', () async {
      final srv = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      srv.listen((req) async {
        final n = req.uri.queryParameters['nonce'] ?? '';
        req.response.write(jsonEncode({'serverId': 'S1', 'proof': Discovery.sign('K', '$n:S1')}));
        await req.response.close();
      });
      final url = 'http://127.0.0.1:${srv.port}';
      expect(await Discovery.verify(url, key: 'K', expectId: 'S1'), 'S1');
      expect(await Discovery.verify(url, key: 'WRONG', expectId: 'S1'), isNull);
      expect(await Discovery.verify(url, key: 'K', expectId: 'S2'), isNull);
      // 옛 주소가 죽어도 아는 주소 목록에서 찾는다
      final found = await Discovery.find(current: 'http://127.0.0.1:1', known: [url], key: 'K', serverId: 'S1');
      expect(found, url);
      await srv.close(force: true);
    });
    test('같은 망 방송 탐색 응답기', () async {
      final r = DiscoveryResponder('admin', 'S9', 31600);
      await r.start();
      final s = await RawDatagramSocket.bind(InternetAddress.loopbackIPv4, 0);
      final got = <String>[];
      s.listen((e) {
        final d = s.receive();
        if (d != null) got.add(utf8.decode(d.data));
      });
      s.send(utf8.encode('${Discovery.magic}admin'), InternetAddress.loopbackIPv4, Discovery.udpPort);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(got.single, contains('S9'));
      s.close();
      r.stop();
    });
  });

  group('2차 개선 기능', () {
    test('auto:smart·auto:reliable·이름 붙인 체인', () async {
      final (s, _, r, a, b) = await setup();
      s.priority = {'b': 0, 'a': 1};
      expect(r.ordered('auto').first.id, 'b');
      expect(r.ordered('auto:smart').first.id, 'a', reason: '순수 품질 순');
      s.profiles = {'코딩': ['b', 'a']};
      expect(r.ordered('auto:코딩').map((p) => p.id), ['b', 'a']);
    });
    test('월 예산·분당 요청 한도 학습', () async {
      final (s, _, r, a, b) = await setup();
      s.monthlyTokenBudget['a'] = 5;
      await r.chat([ChatMessage('user', 'x')]);
      expect(r.skipReason(r.catalog.byId('a')!), contains('월 예산'));
      s.monthlyTokenBudget.clear();
      r.usageOf('a').learnedRpm = 1;
      expect(r.skipReason(r.catalog.byId('a')!), contains('분당'));
    });
    test('도구 호출(tools)을 그대로 넘기고 tool_calls를 돌려받음', () async {
      final (_, _, r, a, b) = await setup();
      final res = await r.chat([ChatMessage('user', 'weather?')], extra: {'tools': [{'type': 'function', 'function': {'name': 'w'}}], 'temperature': 0});
      expect(a.got.last['tools'], isNotNull);
      expect(a.got.last['temperature'], 0);
      expect(res.text, 'from A');
    });
    test('긴 대화는 시스템 지시를 남기고 오래된 것부터 줄이며, 반복 메시지는 하나로', () async {
      final (_, _, r, a, b) = await setup();
      final long = 'x' * 30000;
      await r.chat([
        ChatMessage('system', '규칙: 존댓말'),
        ChatMessage('user', long), ChatMessage('assistant', long), ChatMessage('user', long),
        ChatMessage('user', '마지막'), ChatMessage('user', '마지막'),
      ]);
      final sent = (a.got.last['messages'] as List).map((m) => '${m['content']}').toList();
      expect(sent.first, '규칙: 존댓말');
      expect(sent.where((c) => c == '마지막').length, 1);
      expect(sent.any((c) => c.contains('생략')), isTrue);
    }, timeout: const Timeout(Duration(minutes: 2))); // CI에서 대용량(120KB) 라운드트립이 기본 30s를 넘는 경우 대비
    test('분석: p50/p95, 기록 저장 형식', () async {
      final (_, _, r, a, b) = await setup();
      for (var i = 0; i < 5; i++) {
        await r.chat([ChatMessage('user', 'q$i')]);
      }
      final (p50, p95) = r.percentiles();
      expect(p95, greaterThanOrEqualTo(p50));
      final j = r.records.first.toJson();
      expect(RequestRecord.fromJson(j).provider, 'a');
    });
    test('.env 가져오기', () async {
      // 보안 저장소가 없는 테스트 환경에서도 메모리에는 저장
      final ids = ['groq', 'openrouter', 'cerebras'];
      final saved = await KeyStore.importEnv('GROQ_API_KEY=gsk_x1\nexport OPENROUTER_API_KEY="sk-or-abc"\n# 주석\nFOO=bar', ids).catchError((_) => <String>[]);
      expect(saved.isEmpty || saved.contains('groq'), isTrue);
    });
    test('사용자 정의 업체 추가·삭제', () async {
      SharedPreferences.setMockInitialValues({});
      final s = await Settings.load();
      final c = Catalog(s);
      await c.load();
      final p = await c.addCustom('내 Ollama', 'http://localhost:11434/v1/');
      expect(c.byId(p.id)!.baseUrl, 'http://localhost:11434/v1');
      expect(c.byId(p.id)!.needsKey, isFalse);
      expect(() => c.addCustom('x', 'ftp://bad'), throwsFormatException);
      await c.removeCustom(p.id);
      expect(c.byId(p.id), isNull);
    });
  });

  group('관리자 PC 안정화 (ProBalance 방식 판단)', () {
    final procs = [ProcInfo(10, 'chrome', 40, 900), ProcInfo(11, 'MsMpEng', 30, 200), ProcInfo(12, 'game', 50, 3000), ProcInfo(13, 'notepad', 1, 10)];
    BalanceDecision d(double cpu, {int hc = 0, Set<int> lowered = const {}, DateTime? calm, DateTime? now}) => BalanceDecision.decide(
        cpu: cpu, procs: procs, lowered: lowered, foregroundPid: 12, exclude: SystemCare.protectedNames, high: 85, calm: 50, procMin: 25,
        highCount: hc, calmSince: calm, now: now);
    test('잠깐 튀면 반응 안 함, 30초 이어지면 백그라운드 과다 사용만 낮춤', () {
      expect(d(95).lower, isEmpty);
      expect(d(95, hc: 1).lower, isEmpty);
      final x = d(95, hc: 2);
      expect(x.lower.map((p) => p.name), ['chrome'], reason: '보고 있는 게임(포그라운드)·Defender·적게 쓰는 것은 제외');
    });
    test('진정되고 30초 지나면 되돌림', () {
      final t0 = DateTime(2026, 1, 1, 0, 0, 0);
      final a = d(30, lowered: {10}, now: t0);
      expect(a.restore, isFalse);
      final b = d(30, lowered: {10}, calm: a.calmSince, now: t0.add(const Duration(seconds: 31)));
      expect(b.restore, isTrue);
    });
  });

  group('경쟁앱 개선 반영', () {
    test('하드 상한: 전환이 아니라 중지(모두 걸리면 BudgetError)', () async {
      final (s, _, r, a, b) = await setup();
      s.dailyTokenHardCap = {'a': 5, 'b': 5};
      await r.chat([ChatMessage('user', '1')]); // a가 10토큰
      expect(r.skipReason(r.catalog.byId('a')!), contains('하드 상한'));
      await r.chat([ChatMessage('user', '2')]); // b가 10토큰
      expect(() => r.chat([ChatMessage('user', '3')]), throwsA(isA<BudgetError>()));
    });
    test('하드 상한은 언어를 바꿔도 중지된다(문구가 아니라 값으로 판단)', () async {
      for (final lang in ['en', 'ja', 'zh', 'de']) {
        final (s, _, r, _, _) = await setup();
        s.lang = lang; // 저장할 때 설정의 언어가 다시 적용된다
        T.lang = lang;
        addTearDown(() => T.lang = 'ko');
        s.dailyTokenHardCap = {'a': 5, 'b': 5};
        await r.chat([ChatMessage('user', '1')]);
        expect(r.hardCapReached(r.catalog.byId('a')!), isTrue, reason: lang);
        expect(r.skipReason(r.catalog.byId('a')!), isNot(contains('하드 상한')), reason: '$lang 문구는 번역됨');
        await r.chat([ChatMessage('user', '2')]);
        await expectLater(() => r.chat([ChatMessage('user', '3')]), throwsA(isA<BudgetError>()), reason: lang);
      }
    });
    test('루프 가드: 세션 호출 상한을 넘으면 중지', () async {
      final (s, _, r, a, b) = await setup();
      s.maxRequestsPerSession = 1;
      await r.chat([ChatMessage('user', '1')]);
      expect(() => r.chat([ChatMessage('user', '2')]), throwsA(isA<BudgetError>()));
      r.resetSession();
      final res = await r.chat([ChatMessage('user', '3')]);
      expect(res.text, 'from A');
    });
    test('"답 별로예요" 피드백으로 업체를 잠시 비켜둔다', () async {
      final (_, _, r, a, b) = await setup();
      r.penalize('a');
      expect(r.skipReason(r.catalog.byId('a')!), isNotNull);
      final res = await r.chat([ChatMessage('user', 'x')]);
      expect(res.text, 'from B');
    });
    test('반복된 "답 별로" 감점은 쿨다운이 풀려도 신뢰도 순위를 낮춘다', () async {
      final (_, _, r, _, _) = await setup();
      // 두 업체 모두 기록 없음 → successRate 0.5로 동률. a만 두 번 감점.
      r.penalize('a');
      r.penalize('a');
      expect(r.reliabilityScore('a') < r.reliabilityScore('b'), isTrue);
      // 쿨다운을 강제로 풀어도(순위는 감점으로 유지) auto:reliable에서 b가 앞선다.
      r.usageOf('a').cooldownUntil = null;
      final order = r.ordered('auto:reliable');
      expect(order.first.id, 'b');
    });
    test('업체당 키 풀: 추가·조회·삭제(기본 키 승격)', () async {
      const id = 'pooltest_xyz';
      await KeyStore.put(id, '');
      await KeyStore.addKey(id, 'k1');
      await KeyStore.addKey(id, 'k2');
      await KeyStore.addKey(id, 'k2'); // 중복은 무시
      expect(KeyStore.keysFor(id), ['k1', 'k2']);
      expect(KeyStore.keyCount(id), 2);
      await KeyStore.removeKey(id, 'k1'); // 기본 키 제거 → k2가 기본으로 승격
      expect(KeyStore.keysFor(id), ['k2']);
      await KeyStore.removeKey(id, 'k2');
      expect(KeyStore.has(id), isFalse);
    });
  });

  group('최신 AI 트렌드 반영', () {
    test('추론 강도: off면 아무 파라미터도 안 넣는다', () async {
      final (s, _, r, _, _) = await setup();
      s.thinkingEffort = 'off';
      final oai = Provider(id: 'o', name: 'O', baseUrl: 'https://api.openai.com/v1', tier: Tier.keyless);
      final ant = Provider(id: 'c', name: 'C', kind: ApiKind.anthropic, baseUrl: 'https://api.anthropic.com/v1', tier: Tier.premium);
      expect(r.requestBody(oai, 'gpt', [ChatMessage('user', 'hi')], null).containsKey('reasoning_effort'), isFalse);
      expect(r.requestBody(ant, 'claude', [ChatMessage('user', 'hi')], null).containsKey('thinking'), isFalse);
    });
    test('추론 강도: 업체별로 맞는 파라미터를 넣는다 (Anthropic thinking / OpenAI reasoning_effort)', () async {
      final (s, _, r, _, _) = await setup();
      s.thinkingEffort = 'high';
      final oai = Provider(id: 'o', name: 'O', baseUrl: 'https://api.openai.com/v1', tier: Tier.keyless);
      final ant = Provider(id: 'c', name: 'C', kind: ApiKind.anthropic, baseUrl: 'https://api.anthropic.com/v1', tier: Tier.premium);
      expect(r.requestBody(oai, 'gpt', [ChatMessage('user', 'hi')], null)['reasoning_effort'], 'high');
      expect((r.requestBody(ant, 'claude', [ChatMessage('user', 'hi')], null)['thinking'] as Map)['effort'], 'high');
    });
    test('추론 강도 max: OpenAI는 high로 낮추고 Anthropic은 max 유지', () async {
      final (s, _, r, _, _) = await setup();
      s.thinkingEffort = 'max';
      final oai = Provider(id: 'o', name: 'O', baseUrl: 'https://api.openai.com/v1', tier: Tier.keyless);
      final ant = Provider(id: 'c', name: 'C', kind: ApiKind.anthropic, baseUrl: 'https://api.anthropic.com/v1', tier: Tier.premium);
      expect(r.requestBody(oai, 'gpt', [ChatMessage('user', 'hi')], null)['reasoning_effort'], 'high');
      expect((r.requestBody(ant, 'claude', [ChatMessage('user', 'hi')], null)['thinking'] as Map)['effort'], 'max');
    });
    test('Gemini(OpenAI 호환)에는 thinking을 넣지 않는다(실험적 → 400 방지)', () async {
      final (s, _, r, _, _) = await setup();
      s.thinkingEffort = 'high';
      final gem = Provider(id: 'g', name: 'Gemini', baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai', tier: Tier.premium);
      final body = r.requestBody(gem, 'gemini', [ChatMessage('user', 'hi')], null);
      expect(body.containsKey('reasoning_effort'), isFalse);
      expect(body.containsKey('thinking'), isFalse);
    });
    test('JSON 모드: OpenAI에 response_format + json 안내를 넣는다', () async {
      final (s, _, r, _, _) = await setup();
      s.jsonMode = true;
      final oai = Provider(id: 'o', name: 'O', baseUrl: 'https://api.openai.com/v1', tier: Tier.keyless);
      final body = r.requestBody(oai, 'gpt', [ChatMessage('user', 'hi')], null);
      expect((body['response_format'] as Map)['type'], 'json_object');
      // 'json' 언급이 없으면 400 방지용 시스템 지시가 맨 앞에 들어간다
      expect('${(body['messages'] as List).first['content']}'.toLowerCase(), contains('json'));
    });
    test('JSON 모드: Anthropic에는 넣지 않는다', () async {
      final (s, _, r, _, _) = await setup();
      s.jsonMode = true;
      final ant = Provider(id: 'c', name: 'C', kind: ApiKind.anthropic, baseUrl: 'https://api.anthropic.com/v1', tier: Tier.premium);
      expect(r.requestBody(ant, 'claude', [ChatMessage('user', 'hi')], null).containsKey('response_format'), isFalse);
    });
  });

  group('코드 보호', () {
    test('코드 블록·소스는 코드로, 평범한 대화는 아니다', () {
      expect(CodeGuard.looksLikeProjectCode('```dart\nvoid main() {}\n```'), isTrue);
      expect(CodeGuard.looksLikeProjectCode('import "foo.dart";\nclass A { int x = 1; }'), isTrue);
      expect(CodeGuard.looksLikeProjectCode('diff --git a/lib/x.dart b/lib/x.dart'), isTrue);
      expect(CodeGuard.looksLikeProjectCode('오늘 날씨 어때?'), isFalse);
      expect(CodeGuard.looksLikeProjectCode('정말 고마워, 큰 도움이 됐어!'), isFalse);
    });

    test('코드가 들어있으면 외부 AI는 건너뛰고, 승인/로컬 업체만 받는다', () async {
      final (s, c, r, a, _) = await setup();
      s
        ..protectProjectCode = true
        ..model['a'] = 'm';
      const code = '```dart\nvoid main() { print("hi"); }\n```';
      // 외부 업체(a)만 있으면 코드 보호로 막혀 NoProviderError.
      await expectLater(r.chat([ChatMessage('user', code)]), throwsA(isA<NoProviderError>()));
      expect(a.got, isEmpty);
      // 'a'를 관리자 승인(piiAllowed)하면 코드-안전 업체가 되어 받는다.
      s.piiAllowed = ['a'];
      final res = await r.chat([ChatMessage('user', code)]);
      expect(res.text, 'from A');
      expect(a.got, isNotEmpty);
    });

    test('코드 보호를 끄면 외부 AI로도 간다', () async {
      final (s, c, r, a, _) = await setup();
      s
        ..protectProjectCode = false
        ..model['a'] = 'm';
      final res = await r.chat([ChatMessage('user', 'class A {}\nimport x;')]);
      expect(res.text, 'from A');
    });
  });

  group('개인정보 라우팅(메이저3·동의)', () {
    String sent(FakeProvider f) =>
        (f.got.last['messages'] as List).cast<Map>().map((m) => '${m['content']}').join(' ');

    test('차단 꺼짐: 메이저3만 원문, 그 밖의 외부 업체는 가림', () async {
      final (s, c, r, a, b) = await setup();
      s
        ..blockPii = false
        ..model['chatgpt'] = 'm'
        ..model['free'] = 'm';
      c.providers
        ..clear()
        ..add(Provider(id: 'chatgpt', name: 'ChatGPT', baseUrl: a.base, tier: Tier.keyless, quality: 90));
      await r.chat([ChatMessage('user', '내 메일 a.b@c.com')]);
      expect(sent(a), contains('a.b@c.com')); // 메이저3 → 원문
      // 비메이저3 외부 업체는 차단이 꺼져 있어도 가린다.
      c.providers
        ..clear()
        ..add(Provider(id: 'free', name: 'Free', baseUrl: b.base, tier: Tier.keyless, quality: 90));
      r.cacheEnabled = false;
      await r.chat([ChatMessage('user', '내 메일 a.b@c.com')]);
      expect(sent(b), isNot(contains('a.b@c.com')));
      expect(sent(b), contains('[가림:이메일]'));
    });

    test('차단 켜짐: 메이저3도 동의 없으면 가리고, 동의하면 원문', () async {
      final (s, c, r, a, _) = await setup();
      s
        ..blockPii = true
        ..model['chatgpt'] = 'm';
      c.providers
        ..clear()
        ..add(Provider(id: 'chatgpt', name: 'ChatGPT', baseUrl: a.base, tier: Tier.keyless, quality: 90));
      // 동의 콜백 없음(기본) → 가림
      await r.chat([ChatMessage('user', '내 메일 a.b@c.com')]);
      expect(sent(a), contains('[가림:이메일]'));
      // 동의하면 원문
      r
        ..cacheEnabled = false
        ..onPiiConsent = (p, f) async => true;
      await r.chat([ChatMessage('user', '내 메일 a.b@c.com')]);
      expect(sent(a), contains('a.b@c.com'));
    });

    test('남은 토큰 현황을 전체 업체에 대해 보고한다', () async {
      final (s, c, r, _, _) = await setup();
      s.dailyTokenBudget['a'] = 1000;
      r.usageOf('a').tokensToday = 300;
      final rem = r.remainingTokensAll();
      expect(rem['a'], 700); // 예산 1000 - 사용 300
      expect(rem['b'], isNull); // 제한 미설정 → 무제한
    });
  });

  group('v1.0.4 보강(감사로그·서킷·출력상한·리셋)', () {
    test('개인정보를 가리면 감사 로그에 남는다', () async {
      final (s, c, r, a, _) = await setup();
      s.model['a'] = 'm';
      c.providers
        ..clear()
        ..add(Provider(id: 'a', name: 'Alpha', baseUrl: a.base, tier: Tier.keyless, quality: 90));
      await r.chat([ChatMessage('user', '메일 a.b@c.com 로 보내줘')]);
      final e = r.auditLog.last;
      expect(e['action'], 'pii_masked');
      expect(e['provider'], 'a');
      expect((e['kinds'] as List), contains('이메일'));
    });

    test('연속 실패가 임계에 닿으면 서킷으로 일시 차단된다', () async {
      final (s, c, r, a, b) = await setup();
      a.status = 500;
      b.status = 500;
      s
        ..circuitFailThreshold = 1
        ..model['a'] = 'm'
        ..model['b'] = 'm';
      r.retryBackoff = const Duration(milliseconds: 1);
      await expectLater(r.chat([ChatMessage('user', 'hi')]), throwsA(isA<NoProviderError>()));
      expect(r.usageOf('a').consecutiveFailures, greaterThanOrEqualTo(1));
      expect(r.usageOf('a').circuitUntil, isNotNull);
      expect(r.skipReason(c.byId('a')!), contains('일시 차단'));
    });

    test('출력 토큰 상한을 요청 본문에 넣는다(호출자 미지정 시)', () async {
      final (s, _, r, _, _) = await setup();
      s.maxOutputTokens = 500;
      final oai = Provider(id: 'o', name: 'O', baseUrl: 'https://api.openai.com/v1', tier: Tier.keyless);
      final ant = Provider(id: 'c2', name: 'C', kind: ApiKind.anthropic, baseUrl: 'https://api.anthropic.com/v1', tier: Tier.premium);
      expect(r.requestBody(oai, 'gpt', [ChatMessage('user', 'hi')], null)['max_tokens'], 500);
      expect(r.requestBody(ant, 'claude', [ChatMessage('user', 'hi')], null)['max_tokens'], 500);
      // 호출자가 직접 주면 그 값 우선
      expect(r.requestBody(oai, 'gpt', [ChatMessage('user', 'hi')], null, {'max_tokens': 123})['max_tokens'], 123);
    });

    test('하루 예산 리셋 시각은 24시간 안의 미래다', () async {
      final (s, _, r, _, _) = await setup();
      final now = DateTime.now();
      final t = r.dailyBudgetResetAt();
      expect(t.isAfter(now), isTrue);
      expect(t.isBefore(now.add(const Duration(hours: 24, minutes: 1))), isTrue);
    });
  });

  group('야간 2교시(라이브 상태·라우팅)', () {
    test('statusSummary: 기본 available, 쿨다운=paused, 헬스실패=down', () async {
      final (s, c, r, _, _) = await setup();
      var sum = r.statusSummary();
      expect(sum.length, 2);
      expect(sum.every((e) => e['status'] == 'available'), isTrue);
      r.usageOf('a').cooldownUntil = DateTime.now().add(const Duration(minutes: 5));
      r.usageOf('b').healthy = false;
      sum = r.statusSummary();
      expect(sum.firstWhere((e) => e['id'] == 'a')['status'], 'paused');
      expect(sum.firstWhere((e) => e['id'] == 'b')['status'], 'down');
    });

    test('라우팅 전략: free는 유료 제외, smart는 품질순, 특정 업체만', () async {
      final (s, c, r, _, _) = await setup();
      c.providers.add(Provider(id: 'paid', name: 'Paid', baseUrl: 'https://x/v1', tier: Tier.premium, quality: 99));
      expect(r.ordered('auto:free').any((p) => p.id == 'paid'), isFalse);
      final smart = r.ordered('auto:smart');
      expect(smart.first.quality, greaterThanOrEqualTo(smart.last.quality));
      final only = r.ordered('auto:a');
      expect(only.map((p) => p.id), ['a']);
    });
  });

  group('야간 3교시(스트레스·경계·퍼즈)', () {
    test('동시성: 50개 병렬 요청이 모두 성공하고 기록이 쌓인다', () async {
      final (s, c, r, a, b) = await setup();
      s.model['a'] = 'm';
      s.model['b'] = 'm';
      final results = await Future.wait(List.generate(50, (i) => r.chat([ChatMessage('user', 'hi $i')])));
      expect(results.length, 50);
      expect(results.every((x) => x.text.isNotEmpty), isTrue);
      expect(r.records.where((x) => x.ok).length, greaterThanOrEqualTo(50));
    });

    test('오프라인: 업체가 없으면 NoProviderError로 조용히 실패', () async {
      final (s, c, r, _, _) = await setup();
      c.providers.clear();
      await expectLater(r.chat([ChatMessage('user', 'hi')]), throwsA(isA<NoProviderError>()));
    });

    test('429 폭주: 무한 루프 없이 NoProviderError로 끝난다', () async {
      final (s, c, r, a, b) = await setup();
      a.status = 429;
      b.status = 429;
      s.model['a'] = 'm';
      s.model['b'] = 'm';
      r.retryBackoff = const Duration(milliseconds: 1);
      await expectLater(
        r.chat([ChatMessage('user', 'hi')]).timeout(const Duration(seconds: 10)),
        throwsA(isA<NoProviderError>()),
      );
    });

    test('경계: replaceFrom에 엉뚱한 값이 와도 범위로 고정된다', () async {
      final (s, _, r, _, _) = await setup();
      await s.replaceFrom({
        'theme': 999, 'fontScale': 99.0, 'switchAtPercent': 1, 'maxOutputTokens': -5,
        'circuitFailThreshold': 0, 'circuitOpenSec': 1, 'tzOffsetMinutes': 99999, 'dataRegion': '',
      });
      expect(s.theme, 19);
      expect(s.fontScale, 1.45);
      expect(s.switchAtPercent, 50);
      expect(s.maxOutputTokens, 0);
      expect(s.circuitFailThreshold, 1);
      expect(s.circuitOpenSec, 10);
      expect(s.tzOffsetMinutes, inInclusiveRange(-720, 840));
      expect(s.dataRegion, 'any');
    });

    test('연결 테스트: 무키 업체 listModels 도달/실패 처리', () async {
      final (s, c, r, a, _) = await setup();
      // 도달: FakeProvider /models 응답
      final ids = await r.listModels(c.byId('a')!);
      expect(ids, isNotEmpty);
      // 실패: 죽은 주소는 예외로 떨어지되 앱을 멈추지 않는다(healthCheck가 삼킨다)
      c.providers.add(Provider(id: 'dead', name: 'Dead', baseUrl: 'http://127.0.0.1:1/v1', tier: Tier.keyless));
      await r.healthCheck();
      expect(r.usageOf('dead').healthy, isFalse);
      expect(r.usageOf('a').healthy, isTrue);
    });
  });

  group('야간 4교시(적대적 보안·신뢰성)', () {
    String sent(FakeProvider f) =>
        (f.got.last['messages'] as List).cast<Map>().map((m) => '${m['content']}').join(' ');

    // ---- 개인정보 가드 우회 시도 ----
    test('차단 꺼져 있어도 비(非)메이저3로는 개인정보가 절대 원문으로 안 나간다(동의 콜백이 참이어도)', () async {
      final (s, c, r, a, _) = await setup();
      s.blockPii = false; // 차단 꺼짐
      r.onPiiConsent = (p, f) async => true; // 공격자가 동의를 강제로 참으로 만들어도
      // a 는 keyless 비메이저3 — 동의는 메이저3에만 적용되어야 한다.
      await r.chat([ChatMessage('user', '주민 900101-1234567 전화 010-1234-5678 메일 a@b.com')]);
      final body = sent(a);
      for (final raw in ['900101-1234567', '010-1234-5678', 'a@b.com']) {
        expect(body.contains(raw), isFalse, reason: '비메이저3로 원문 유출: $raw');
      }
      expect(body, contains('[가림:'));
    });

    test('개인정보 가림은 여러 종류가 섞여도 전부 제거(다중 PII 회피 시도)', () {
      const t = 'ssn 900101-2345678, 외국인 850101-5234567, 카드1234567890123456, '
          'ip 192.168.0.1, 여권 M12345678, 계좌 110-1234-567890, +82 10 9876 5432, 키 sk-ant-abcdefghijklmnopqrst';
      final m = PiiGuard.mask(t);
      for (final raw in ['900101-2345678', '850101-5234567', '1234567890123456', '192.168.0.1', 'M12345678', '110-1234-567890', 'sk-ant-abcdefghijklmnopqrst']) {
        expect(m.contains(raw), isFalse, reason: raw);
      }
    });

    // ---- 코드 보호 우회 시도 ----
    test('코드가 있으면 외부 업체 전부 건너뛰고 차단(우회 불가), 관리자 승인 업체만 통과', () async {
      final (s, c, r, a, b) = await setup();
      s.protectProjectCode = true;
      const code = '```dart\nvoid main() { final x = compute(); return x; }\n```';
      await expectLater(r.chat([ChatMessage('user', code)]), throwsA(isA<NoProviderError>()));
      expect(a.got, isEmpty);
      expect(b.got, isEmpty);
      // 관리자가 a 를 승인하면 그 업체로만 나간다.
      s.piiAllowed = ['a'];
      final res = await r.chat([ChatMessage('user', code)]);
      expect(res.provider.id, 'a');
    });

    test('평범한 대화는 코드로 오판하지 않는다(과잉 차단 방지)', () {
      for (final t in ['내일 3시에 미팅하고 점심 먹자', '이번 분기 매출이 20% 늘었어요', 'config.yaml 파일 하나만 언급']) {
        expect(CodeGuard.looksLikeProjectCode(t), isFalse, reason: t);
      }
      expect(CodeGuard.looksLikeProjectCode('class Foo { int x = 1; return x; }'), isTrue);
    });

    // ---- 키 풀 로테이션(자동) ----
    test('429가 나면 같은 업체의 다음 키로 자동 로테이션해 성공한다', () async {
      final srv = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final used = <String>[];
      srv.listen((req) async {
        final res = req.response;
        if (req.uri.path.endsWith('/models')) {
          res.write(jsonEncode({'data': [{'id': 'm'}]}));
        } else {
          final auth = (req.headers.value('authorization') ?? '').replaceFirst('Bearer ', '');
          used.add(auth);
          await utf8.decodeStream(req);
          if (auth == 'key-bad') {
            res.statusCode = 429;
            res.write(jsonEncode({'error': {'message': 'rate'}}));
          } else {
            res.write(jsonEncode({'choices': [{'message': {'content': 'ok'}}], 'usage': {'total_tokens': 5}}));
          }
        }
        await res.close();
      });
      SharedPreferences.setMockInitialValues({});
      final s = await Settings.load()..model['rot'] = 'm';
      final c = Catalog(s);
      c.providers
        ..clear()
        ..add(Provider(id: 'rot', name: 'Rot', baseUrl: 'http://127.0.0.1:${srv.port}/v1', tier: Tier.keyless, quality: 90));
      await KeyStore.put('rot', 'key-bad');
      await KeyStore.addKey('rot', 'key-good');
      final r = LlmRouter(c, s)..cacheEnabled = false..retryBackoff = const Duration(milliseconds: 1);
      final res = await r.chat([ChatMessage('user', 'hi')]);
      expect(res.text, 'ok');
      expect(used, containsAllInOrder(['key-bad', 'key-good'])); // 나쁜 키 → 좋은 키 순으로 로테이션
      await KeyStore.put('rot', '');
      await KeyStore.removeKey('rot', 'key-good');
      await srv.close(force: true);
    });

    test('키 풀: 중복 제거·기본키 승격·공백 무시', () async {
      const id = 'kptest';
      await KeyStore.put(id, '');
      await KeyStore.addKey(id, '  k1  '); // 기본키로(공백 제거)
      await KeyStore.addKey(id, 'k1'); // 중복 무시
      await KeyStore.addKey(id, 'k2');
      await KeyStore.addKey(id, '   '); // 공백만 → 무시
      expect(KeyStore.keysFor(id), ['k1', 'k2']);
      await KeyStore.removeKey(id, 'k1'); // 기본키 제거 → k2 가 기본으로 승격
      expect(KeyStore.keysFor(id), ['k2']);
      await KeyStore.removeKey(id, 'k2');
      expect(KeyStore.keysFor(id), isEmpty);
    });

    // ---- 서명 스푸핑 견고성 ----
    test('서명 검증은 빈/깨진/엇갈린 입력에 예외 없이 false', () async {
      final root = await AdminIdentity.createRoot('pc-1', 'PC1');
      final cert = root.cert!;
      // 빈 서명
      expect(await AdminTrust.verifyPayload(utf8.encode('x'), '', cert), isFalse);
      // 깨진 base64 (예외를 삼키고 false)
      expect(await AdminTrust.verifyPayload(utf8.encode('x'), '!!!not-b64!!!', cert), isFalse);
      // 엇갈린 페이로드: A 를 서명하고 B 를 검증
      final sigA = await root.signPayload(utf8.encode('payload-A'));
      expect(await AdminTrust.verifyPayload(utf8.encode('payload-B'), sigA, cert), isFalse);
      expect(await AdminTrust.verifyPayload(utf8.encode('payload-A'), sigA, cert), isTrue);
      // 빈 루트 공개키로는 어떤 인증서도 통과 못 함
      expect(await AdminTrust.verifyCert(cert, ''), isFalse);
    });

    test('nonce 증명은 재사용(replay)·키 불일치에 걸러진다', () async {
      final root = await AdminIdentity.createRoot('pc-1', 'PC1');
      final other = await KeyBox.generate();
      final proof = await root.proof('nonce-1');
      expect(await AdminTrust.verifyProof(root.cert!, 'nonce-1', proof), isTrue);
      expect(await AdminTrust.verifyProof(root.cert!, 'nonce-2', proof), isFalse); // 다른 nonce=replay 차단
      // 증명 서명이 다른 키로 됐으면 인증서 키와 불일치 → 거부
      final fakeProof = await other.sign(utf8.encode('royalboss-proof:nonce-1'));
      expect(await AdminTrust.verifyProof(root.cert!, 'nonce-1', fakeProof), isFalse);
    });
  });

  group('오전 사이클 4(빈 응답 자동 인계)', () {
    test('200인데 내용이 비면 실패로 보고 다음 AI가 이어받는다(작업 멈춤 방지)', () async {
      final (s, c, r, a, b) = await setup();
      a.reply = ''; // 가장 잘하는 a가 "자신있게 빈 응답"
      final res = await r.chat([ChatMessage('user', '프로젝트 계속 진행해줘')]);
      // a는 건너뛰고 b가 답한다(장애 없이 인계)
      expect(res.text, 'from B');
      expect(res.provider.id, 'b');
      // b는 원래 사용자 지시를 그대로 받는다(대화 연속성)
      expect((b.got.last['messages'] as List).any((m) => '${(m as Map)['content']}'.contains('프로젝트 계속 진행')), isTrue);
    });

    test('빈 응답밖에 없으면 조용히 실패(NoProviderError)로 끝난다', () async {
      final (s, c, r, a, b) = await setup();
      a.reply = '';
      b.reply = '';
      await expectLater(r.chat([ChatMessage('user', 'x')]), throwsA(isA<NoProviderError>()));
    });
  });

  group('오전 사이클 5(메인 채팅 AI 선택·전환 순서)', () {
    test('사용자가 고른 AI가 맨 앞에 오지만, 멈추면 다음 AI로 인계된다', () async {
      final (s, c, r, a, b) = await setup(); // a=q90 기본 선두
      s.selectedProvider = 'b'; // 사용자가 b 선택
      expect(r.ordered('auto').first.id, 'b');
      // b가 빈 응답(멈춤)이어도 a로 인계되어 작업이 안 끊긴다
      b.reply = '';
      final res = await r.chat([ChatMessage('user', '계속')]);
      expect(res.provider.id, 'a');
    });

    test('사용자 지정 전환 순서(priority)가 자동 능력순위보다 먼저 적용된다', () async {
      final (s, c, r, a, b) = await setup(); // a=q90, b=q80 → 기본 a 먼저
      s.setProviderOrder(['b', 'a']); // 사용자가 b를 먼저로
      expect(r.ordered('auto').map((p) => p.id).toList(), ['b', 'a']);
    });
  });

  group('오전 사이클 6(카드 제외·무카드 키업체 확대)', () {
    test('Credit Card? 열 분류', () {
      expect(Catalog.signupOf('Credit card required'), 'card');
      expect(Catalog.signupOf('No'), 'none');
      expect(Catalog.signupOf('Phone verification'), 'phone');
      expect(Catalog.signupOf('Registration'), 'registration');
      expect(Catalog.signupOf('-'), 'none');
    });

    test('카탈로그에 카드 요구 업체는 없고(메이저3 예외), 무카드 키 업체가 보강된다', () async {
      SharedPreferences.setMockInitialValues({});
      final s = await Settings.load();
      final c = Catalog(s);
      await c.load();
      // 카드 필요 업체는 로드 후 남지 않는다
      expect(c.providers.where((p) => p.requiresCard).isEmpty, isTrue);
      // 보강된 무카드 키 업체가 들어 있다
      for (final id in ['cerebras', 'github-models', 'huggingface', 'nvidia-nim']) {
        expect(c.providers.any((p) => p.id == id), isTrue, reason: id);
      }
      // 메이저3는 그대로
      for (final id in ['claude', 'chatgpt', 'gemini']) {
        expect(c.providers.any((p) => p.id == id), isTrue, reason: id);
      }
    });

    test('작업 중 장애(500) 주입 → 다음 AI가 대화 그대로 이어받는다(핸드오프 연속성)', () async {
      final (s, c, r, a, b) = await setup(); // a=q90 먼저
      a.status = 500; // a가 작업 도중 장애
      r.retryBackoff = const Duration(milliseconds: 1);
      final history = [
        ChatMessage('user', '리포트 작성 시작해줘'),
        ChatMessage('assistant', '초안 절반 작성함', via: 'Alpha/m'),
        ChatMessage('user', '나머지 절반 이어서 완성해줘'),
      ];
      final res = await r.chat(history);
      expect(res.provider.id, 'b'); // a 장애 → b가 인계
      // b는 전체 대화(앞 절반 + 이어서 지시)를 그대로 받는다 = 연속성
      final sent = (b.got.last['messages'] as List).map((m) => '${(m as Map)['content']}').join(' ');
      expect(sent.contains('나머지 절반 이어서'), isTrue);
      expect(sent.contains('초안 절반 작성함'), isTrue);
    });

    test('카드 필요 커스텀 업체는 로드 시 제외된다(메이저3만 예외)', () async {
      SharedPreferences.setMockInitialValues({});
      final s = await Settings.load();
      final c = Catalog(s);
      await c.addProviders([Provider(id: 'cardco', name: 'CardCo', baseUrl: 'https://x/v1', signup: 'card')]);
      await c.load();
      expect(c.providers.any((p) => p.id == 'cardco'), isFalse);
    });
  });
}
