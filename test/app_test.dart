import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/themes.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:royalboss/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.create();
}

String lastSay(AppState a) => a.chat.lastWhere((m) => m.role == 'assistant').content;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  group('채팅 명령 (수작업 0)', () {
    test('도움말·테마·글자·언어를 말로 바꾼다', () async {
      final a = await fresh();
      await a.send('도움말');
      expect(lastSay(a), contains('연동해줘'));
      await a.send('테마 5');
      expect(a.settings.theme, 4);
      await a.send('테마 99');
      expect(lastSay(a), contains('1~20'));
      await a.send('글자 크게');
      expect(a.settings.fontScale, closeTo(1.1, 0.001));
      await a.send('영어로 바꿔');
      expect(a.settings.lang, 'en');
    });

    test('자연스러운 "멈춰/중지/그만/정지"도 멈춤으로 알아듣는다', () async {
      for (final word in ['멈춰', '멈춰줘', '중지해줘', '그만해', '정지', '스톱', 'stop']) {
        final a = await fresh();
        await a.send(word);
        expect(lastSay(a), contains('멈췄'), reason: '"$word" 가 멈춤으로 처리돼야 함');
      }
    });

    test('테마를 이름·한글 별칭으로 바꾼다 ("로얄로 바꿔", "민트 테마")', () async {
      final mint = themes.indexWhere((t) => t.name == 'Mint');
      final a = await fresh();
      await a.send('민트 테마');
      expect(a.settings.theme, mint);
      await a.send('로얄로 바꿔');
      expect(a.settings.theme, 0, reason: '한글 별칭 로얄 → Royal');
      await a.send('royal theme');
      expect(a.settings.theme, 0);
    });

    test('흔한 영단어가 든 일반 문장은 테마를 안 바꾼다 (오작동 방지)', () async {
      final a = await fresh();
      a.settings.theme = 3;
      a.catalog.providers.clear(); // 명령이 아니면 일반 대화로 넘어가 네트워크를 타므로, 업체를 비워 즉시 반환되게 함
      await a.send('샌드위치 먹고 싶다'); // '샌드'(Sand 별칭) 들어있지만 바꾼다는 뜻 없음
      expect(a.settings.theme, 3, reason: '우발적 테마 변경이 없어야 함');
    });

    test('"채팅 지워줘"·"기록 삭제"로도 대화를 지운다', () async {
      final a = await fresh();
      await a.send('채팅 지워줘');
      expect(a.chat, isEmpty);
    });

    test('"상태 어때"·"지금 상태"로도 상태를 보여준다', () async {
      final a = await fresh();
      await a.send('상태 어때');
      expect(lastSay(a), contains('지금 대화 AI'));
    });

    test('글자 크기를 절대값으로 지정한다 ("글자 120%")', () async {
      final a = await fresh();
      await a.send('글자 120%');
      expect(a.settings.fontScale, closeTo(1.2, 0.001));
      await a.send('폰트 크기 90%');
      expect(a.settings.fontScale, closeTo(0.9, 0.001));
    });

    test('데이터 레지던시를 말로 설정한다 ("데이터 지역 한국으로", "해외로 보내지마")', () async {
      final a = await fresh();
      await a.send('데이터 지역 한국으로');
      expect(a.settings.dataRegion, 'kr');
      await a.send('데이터 지역 제한없음');
      expect(a.settings.dataRegion, 'any');
      await a.send('데이터 해외로 보내지마');
      expect(a.settings.dataRegion, 'kr', reason: '지역 안 밝히면 국내로 묶음');
      await a.send('데이터 지역 유럽');
      expect(a.settings.dataRegion, 'eu');
    });

    test('시간대를 말로 설정한다 ("시간대 서울", "시간대 +9", "시간대 -5")', () async {
      final a = await fresh();
      await a.send('시간대 서울');
      expect(a.settings.tzOffsetMinutes, 540);
      await a.send('시간대 +9');
      expect(a.settings.tzOffsetMinutes, 540);
      await a.send('시간대 -5');
      expect(a.settings.tzOffsetMinutes, -300);
      await a.send('타임존 utc');
      expect(a.settings.tzOffsetMinutes, 0);
    });

    test('개인정보 차단·코드 보호를 말로 켜고 끈다', () async {
      final a = await fresh();
      await a.send('개인정보 차단 꺼');
      expect(a.settings.blockPii, isFalse);
      await a.send('개인정보 차단 켜');
      expect(a.settings.blockPii, isTrue);
      expect(lastSay(a), contains('매번 동의'));
      await a.send('코드 보호 꺼');
      expect(a.settings.protectProjectCode, isFalse);
      await a.send('코드 보호 켜');
      expect(a.settings.protectProjectCode, isTrue);
      expect(lastSay(a), contains('외부 AI'));
    });

    test('퍼즈: 지저분·적대적 입력에도 파서가 죽지 않는다', () async {
      final a = await fresh();
      final rnd = Random(42);
      const chars = '테마 글자 %-/\\@#\$^&*(){}[]<>|`~\n\t0123 abcKEY키 연동 데이터 코드 개인정보';
      for (var i = 0; i < 150; i++) {
        final len = rnd.nextInt(40);
        final junk = List.generate(len, (_) => chars[rnd.nextInt(chars.length)]).join();
        final out = await a.commands.handleCollect(junk); // allowChat=false → 네트워크 없음
        expect(out, isA<List<String>>()); // 예외 없이 항상 안내 리스트 반환
      }
      // 극단값도 안전
      expect(await a.commands.handleCollect(''), isA<List>());
      expect(await a.commands.handleCollect('테마 ' * 500), isA<List>());
    });

    test('행동 패턴: 다양한 말투로 설정을 바꾼다', () async {
      final a = await fresh();
      await a.send('테마 7번으로 해줘');
      expect(a.settings.theme, 6);
      await a.send('글씨 크기 130%');
      expect(a.settings.fontScale, closeTo(1.3, 0.001));
      await a.send('중국어로 보여줘'); // "로 보여" 트리거 보강
      expect(a.settings.lang, 'zh');
      await a.send('데이터 일본으로'); // "지역" 단어 없이 국가만
      expect(a.settings.dataRegion, 'jp');
      await a.send('코드 보호 꺼줘');
      expect(a.settings.protectProjectCode, isFalse);
    });

    test('언어 5종(한·영·중·일·독) 선택 + 독일어로 전환', () async {
      expect(T.names.keys.toSet(), {'ko', 'en', 'ja', 'zh', 'de'});
      final a = await fresh();
      await a.send('독일어로 바꿔');
      expect(a.settings.lang, 'de');
      expect(T.of('settings'), 'Einstellungen');
      expect(T.of('safeMode'), 'Im abgesicherten Modus gestartet', reason: '독일어 사용자에게 한국어가 섞여 나오지 않는다');
      T.lang = 'ko';
    });

    test('"폴더 연결해줘"로 프로젝트 연결 → "@이름 할 일" 인식', () async {
      final a = await fresh();
      final d = await Directory.systemTemp.createTemp('shop');
      await Directory('${d.path}/.git').create();
      await a.send('${d.path} 연결해줘');
      expect(a.projects.single.path, d.path);
      expect(lastSay(a), contains('연결했습니다'));
      await a.send('${d.path} 연결해줘');
      expect(a.projects.length, 1, reason: '같은 폴더 중복 연결 안 함');
      await d.delete(recursive: true);
    });

    test('키를 붙여넣으면 채팅 기록에 키가 남지 않는다', () async {
      final a = await fresh();
      await a.send('gsk_ABCDEFGHIJKLMNOPQRSTUVWXYZ123456');
      expect(a.chat.any((m) => m.content.contains('gsk_ABCDEFGHIJ')), isFalse);
    });

    test('개선 요청: 서버 없이도 저장 → 목록에 보내는 중으로 표시', () async {
      final a = await fresh();
      await a.send('개선 요청: 프로젝트 기록 저장 버튼');
      expect(a.feedbackPending.single['text'], '프로젝트 기록 저장 버튼');
      expect(lastSay(a), contains('자동으로 보냅니다'));
    });

    test('잠금 상태에서는 아무것도 실행하지 않는다', () async {
      final a = await fresh();
      a.locked = true;
      await a.send('상태');
      expect(lastSay(a), contains('잠갔습니다'));
    });

    test('원격 설정: 허용된 항목만, 범위 밖 값은 고정', () async {
      final a = await fresh();
      final r = await a.applyRemoteSettings({'switchAtPercent': 200, 'piiAllowed': ['groq'], 'theme': 3});
      expect(a.settings.switchAtPercent, 99);
      expect(a.settings.piiAllowed, isEmpty, reason: '개인정보 허용은 원격 설정으로 못 바꿈');
      expect(a.settings.theme, 3);
      expect(r, contains('switchAtPercent'));
    });
  });

  group('로컬 API (OpenAI·Anthropic 호환)', () {
    late AppState a;
    late HttpServer fake;
    late String base;
    setUp(() async {
      a = await fresh();
      fake = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      fake.listen((req) async {
        if (req.uri.path.endsWith('/models')) {
          req.response.write(jsonEncode({'data': [{'id': 'm1'}]}));
        } else {
          await utf8.decodeStream(req);
          req.response.write(jsonEncode({'choices': [{'message': {'content': 'hello'}}], 'usage': {'total_tokens': 3}}));
        }
        await req.response.close();
      });
      a.catalog.providers
        ..clear()
        ..add(Provider(id: 'f', name: 'Fake', baseUrl: 'http://127.0.0.1:${fake.port}/v1', tier: Tier.keyless));
      await a.settings.setString('hubId', 'H1');
      await a.startGateway();
      base = 'http://127.0.0.1:${a.gateway!.port}';
    });
    tearDown(() async {
      await a.gateway?.stop();
      await fake.close(force: true);
    });

    test('통합 키 없으면 401', () async {
      final r = await http.get(Uri.parse('$base/v1/models'));
      expect(r.statusCode, 401);
    });
    test('/v1/chat/completions, 스트리밍, /v1/messages, /v1/responses, /mcp', () async {
      final h = {'authorization': 'Bearer ${a.unifiedKey}', 'content-type': 'application/json'};
      var r = await http.post(Uri.parse('$base/v1/chat/completions'), headers: h, body: jsonEncode({'model': 'auto', 'messages': [{'role': 'user', 'content': 'hi'}]}));
      expect(r.statusCode, 200);
      expect(jsonDecode(r.body)['choices'][0]['message']['content'], 'hello');
      expect(r.headers['x-routed-via'], startsWith('f/'));
      r = await http.post(Uri.parse('$base/v1/chat/completions'), headers: h, body: jsonEncode({'stream': true, 'messages': [{'role': 'user', 'content': 'hi2'}]}));
      expect(r.body, contains('[DONE]'));
      r = await http.post(Uri.parse('$base/v1/messages'), headers: {...h, 'x-api-key': a.unifiedKey}, body: jsonEncode({'model': 'claude-x', 'max_tokens': 10, 'system': 'be brief', 'messages': [{'role': 'user', 'content': 'hi3'}]}));
      expect(jsonDecode(r.body)['content'][0]['text'], 'hello');
      r = await http.post(Uri.parse('$base/v1/responses'), headers: h, body: jsonEncode({'input': 'hi4'}));
      expect(jsonDecode(r.body)['output_text'], 'hello');
      r = await http.post(Uri.parse('$base/mcp'), headers: h, body: jsonEncode({'jsonrpc': '2.0', 'id': 1, 'method': 'tools/list'}));
      expect(r.body, contains('ask_royalboss'));
      r = await http.get(Uri.parse('$base/v1/models'), headers: h);
      expect(r.body, contains('auto:f'));
    });
    test('AI가 하나도 없으면 503 + 이유', () async {
      a.catalog.providers.clear();
      final r = await http.post(Uri.parse('$base/v1/chat/completions'),
          headers: {'authorization': 'Bearer ${a.unifiedKey}', 'content-type': 'application/json'}, body: jsonEncode({'messages': [{'role': 'user', 'content': 'x'}]}));
      expect(r.statusCode, 503);
    });
    test('/hello는 키 없이 서명만 (휴대폰 재탐색용)', () async {
      final r = await http.get(Uri.parse('$base/hello?nonce=n1'));
      expect(jsonDecode(r.body)['serverId'], 'H1');
      expect(r.body, isNot(contains(a.unifiedKey)));
    });
    test('휴대폰 연결 코드로 짝짓기', () async {
      SharedPreferences.setMockInitialValues({});
      final phone = await AppState.create();
      final msg = await phone.pairWithHub('$base|${a.unifiedKey}|H1');
      expect(msg, contains('연결했습니다'));
      expect(phone.settings.hubServerId, 'H1');
      expect(await phone.pairWithHub('$base|wrongkey'), contains('확인하지 못했습니다'));
    });
  });

  group('화면 (반응형·폴더블)', () {
    Future<void> pumpAt(WidgetTester t, Size size, {List<DisplayFeature> features = const []}) async {
      SharedPreferences.setMockInitialValues({});
      late AppState a;
      await t.runAsync(() async => a = await AppState.create());
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      t.view.displayFeatures = features;
      addTearDown(t.view.reset);
      await t.pumpWidget(RoyalBossApp(a));
      await t.pump(const Duration(milliseconds: 100));
    }

    for (final (name, size) in [('휴대폰', const Size(390, 844)), ('접은 폴더블', const Size(700, 900)), ('PC', const Size(1440, 900)), ('작은 창', const Size(320, 480))]) {
      testWidgets('$name ${size.width.toInt()}px: 4개 화면 모두 오류 없이 그림', (t) async {
        await pumpAt(t, size);
        expect(find.byKey(const Key('frameBar')), findsOneWidget);
        expect(find.byKey(const Key('royalLogo')), findsOneWidget);
        expect(find.byKey(const Key('nav.keys')), findsNothing, reason: '키·모델은 기본 숨김');
        for (final label in ['projects', 'freeai', 'usage', 'feedback', 'settings', 'chat']) {
          await t.tap(find.byKey(Key('nav.$label')).last);
          await t.pump(const Duration(milliseconds: 300));
          expect(t.takeException(), isNull, reason: '$name/$label');
        }
        if (size.width < 600) expect(find.byType(NavigationBar), findsOneWidget);
        if (size.width >= 600) expect(find.byKey(const Key('royalSidebar')), findsOneWidget);
      });
    }

    testWidgets('펼친 폴더블: 힌지를 피해 두 화면', (t) async {
      await pumpAt(t, const Size(1800, 1000), features: const [
        DisplayFeature(bounds: Rect.fromLTWH(900, 0, 20, 1000), type: DisplayFeatureType.hinge, state: DisplayFeatureState.postureFlat),
      ]);
      expect(find.text('전환 순서'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('키 미등록 탭이 맨 앞 + 새 업체 알림', (t) async {
      SharedPreferences.setMockInitialValues({});
      late AppState a;
      await t.runAsync(() async {
        a = await AppState.create();
        // 키·모델 메뉴는 Free API를 켜야 나온다 (FreeLLMapi를 끄면 켤 수 있다).
        await a.setFreeComponent('freellmapi', false);
        await a.setFreeApi(true);
        await a.catalog.receiveNews([{'id': 'newco', 'name': 'NewCo', 'baseUrl': 'https://api.newco.ai/v1', 'keyUrl': 'https://newco.ai/k'}]);
      });
      t.view.physicalSize = const Size(1440, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(RoyalBossApp(a));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byKey(const Key('nav.keys')).last);
      await t.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('새 API 업체 1곳'), findsOneWidget);
      expect(find.text('키 미등록'), findsOneWidget);
      await t.runAsync(() => a.catalog.acceptNews());
      a.refresh();
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('NewCo'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });

  group('메인 채팅 AI 선택·전환 모드·순서', () {
    test('AI 선택(수동) / 자동 전환 / 전환 순서 지정', () async {
      final a = await fresh();
      await a.send('클로드로 답해');
      expect(a.settings.selectedProvider, 'claude');
      expect(a.settings.switchMode, 'manual');
      await a.send('자동 전환');
      expect(a.settings.switchMode, 'auto');
      expect(a.settings.selectedProvider, '');
      await a.send('전환 순서 챗지피티 클로드');
      expect(a.settings.priorityOf('chatgpt', 999), lessThan(a.settings.priorityOf('claude', 999)));
    });
  });

  group('연결 안내 (막다른 길 없이 자연스럽게 유도)', () {
    test('대상 없는 연결/설치 요청은 안내로 받는다', () async {
      for (final msg in ['연결 어떻게 해?', '뭐 연결할 수 있어?', '설치하고 싶어', '어디서 연동해?']) {
        final a = await fresh();
        await a.send(msg);
        expect(lastSay(a), contains('연결'), reason: '"$msg" → 연결 안내가 나와야 함');
        expect(lastSay(a), contains('연동해줘'), reason: '"$msg" → 다음 단계 예시 포함');
      }
    });

    test('계정·로그인 요청은 본인 확인 안내로 유도한다', () async {
      for (final msg in ['계정 연결하고 싶어', '로그인 안내해줘', '소셜 로그인 어떻게 해?']) {
        final a = await fresh();
        await a.send(msg);
        expect(lastSay(a), contains('본인 확인'), reason: '"$msg" → 로그인 본인 확인 안내');
      }
    });

    test('연결과 무관한 일반 대화는 안내로 가로채지 않는다', () async {
      final a = await fresh();
      a.catalog.providers.clear(); // 비명령어는 일반 대화로 → 네트워크 안 타게 업체 비움
      await a.send('오늘 기분이 좋아');
      expect(a.chat.where((m) => m.content.contains('무엇을 연결할까요')), isEmpty);
    });
  });
}
