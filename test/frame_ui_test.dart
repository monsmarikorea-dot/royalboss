import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/app/connect_flow.dart';
import 'package:royalboss/core/free_ai.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:royalboss/core/major_usage.dart';
import 'package:royalboss/core/updates.dart';
import 'package:royalboss/hub/cli.dart';
import 'package:royalboss/main.dart';
import 'package:royalboss/ui/connect_wizard.dart';
import 'package:royalboss/ui/free_ai_screen.dart';
import 'package:royalboss/ui/keys_screen.dart';
import 'package:royalboss/ui/usage_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 상단 프레임 바 · Free AI 메뉴 · 토큰 메뉴 · 연결 마법사를 실제 화면으로 띄워 눌러 본다.

class WizardOps implements ConnectOps {
  bool loggedIn = false;
  final calls = <String>[];
  @override
  Future<bool> has(String exe) async => false;
  @override
  Future<String?> installNode() async {
    calls.add('node');
    return null;
  }

  @override
  Future<String?> installCli(CliTool tool) async {
    calls.add('cli');
    return null;
  }

  @override
  Future<void> openLogin(CliTool tool) async => calls.add('login');
  @override
  Future<void> openUrl(String url) async => calls.add('url:$url');
  @override
  Future<String?> verifyCli(String cliId) async => loggedIn ? null : 'no';
  @override
  Future<bool> statusHook() async => true;
  @override
  Future<FreeStatus> probe(String which) async => const FreeStatus(FreeState.off);
  @override
  Future<bool> launch(String which) async => false;
  @override
  Future<String?> install(String which) async => null;
  @override
  Future<FreeStatus> waitFor(String which) async => const FreeStatus(FreeState.off);
  @override
  Future<String?> saveFreeKey(String key) async => null;
  @override
  Future<void> finish() async => calls.add('finish');
}

/// FreeLLMapi가 이미 떠 있고 통합 키만 없는 상태.
class KeyOps extends WizardOps {
  String? saved;
  @override
  Future<FreeStatus> probe(String which) async =>
      FreeStatus(saved == null ? FreeState.needsKey : FreeState.connected, models: saved == null ? const [] : const ['auto', 'b']);
  @override
  Future<String?> saveFreeKey(String key) async {
    saved = key.trim();
    return null;
  }
}

/// 자동 설치가 안 되는 PC(winget 없음 등).
class FailOps extends WizardOps {
  bool up = false;
  @override
  Future<FreeStatus> probe(String which) async => FreeStatus(up ? FreeState.connected : FreeState.off, models: up ? const ['auto', 'groq/llama'] : const []);
  @override
  Future<String?> install(String which) async => 'winget을 찾을 수 없습니다';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  Future<AppState> pump(WidgetTester t, Size size, {String lang = 'ko'}) async {
    SharedPreferences.setMockInitialValues({});
    late AppState a;
    await t.runAsync(() async => a = await AppState.create());
    a.settings.lang = lang;
    T.lang = lang;
    addTearDown(() => T.lang = 'ko');
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(RoyalBossApp(a));
    await t.pump(const Duration(milliseconds: 100));
    return a;
  }

  Future<void> tick(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
  }

  const pc = Size(1440, 900);

  testWidgets('프레임 바: 맨 앞 ROYAL 로고 · 바로 옆 버전 · 메인 4개 · 함께 FreeLLMapi가 항상 보인다', (t) async {
    await pump(t, pc);
    expect(find.byKey(const Key('frameBar')), findsOneWidget);
    expect(find.text('ROYAL'), findsOneWidget);
    expect(find.text('v$appVersion'), findsOneWidget);
    final logo = t.getTopLeft(find.byKey(const Key('royalLogo')));
    final ver = t.getTopLeft(find.byKey(const Key('frame.version')));
    final first = t.getTopLeft(find.byKey(const Key('frame.claude')));
    final logoRight = t.getTopRight(find.byKey(const Key('royalLogo'))).dx;
    expect(ver.dx >= logoRight && ver.dx - logoRight < 16, true, reason: '로고 바로 옆에 버전 (로고 끝 $logoRight, 버전 ${ver.dx})');
    expect(logo.dy <= first.dy && logo.dx <= first.dx + 1, true, reason: '로고가 맨 앞(왼쪽 위)');
    expect(logo.dy, lessThan(100), reason: '화면 맨 위 띠(v1.5.6: 로컬 AI 최상위 줄 바로 아래)');
    for (final id in ['claude', 'gemini', 'openai', 'free', 'freellmapi']) {
      expect(find.byKey(Key('frame.$id')), findsOneWidget, reason: id);
    }
    expect(find.byKey(const Key('frame.ollama')), findsNothing, reason: 'Ollama는 메뉴에서 뺐다');
    expect(find.textContaining('Ollama'), findsNothing);
    expect(find.byKey(const Key('frame.direct')), findsNothing, reason: 'Free API는 켰을 때만');
    expect(find.text(T.s('AI 프레임을 선택하세요')), findsOneWidget);
  });

  for (final w in [1024.0, 1280.0, 1440.0, 1920.0]) {
    testWidgets('프레임 바: PC 너비 ${w.toInt()}px에서 선택지 5개가 모두 화면 안에 있고 눌린다', (t) async {
      final a = await pump(t, Size(w, 800));
      for (final id in ['claude', 'gemini', 'openai', 'free', 'freellmapi']) {
        final r = t.getRect(find.byKey(Key('frame.$id')));
        expect(r.left >= 0 && r.right <= w, true, reason: '$id 칩이 ${w.toInt()}px 화면 밖으로 나감: $r');
      }
      await t.tap(find.byKey(const Key('frame.openai')));
      await tick(t);
      await t.tap(find.byKey(const Key('frame.freellmapi')));
      await tick(t);
      expect(a.frame.label, 'OpenAI + FreeLLMapi');
      final cur = t.getRect(find.byKey(const Key('frame.current')));
      expect(cur.right <= w, true);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('프레임 바: 고르면 "지금: …"으로 강조되고, 다시 누르면 해제, 탭을 옮겨도 그대로 보인다', (t) async {
    final a = await pump(t, pc);
    await t.tap(find.text('Claude Code'));
    await tick(t);
    expect(a.frame.main, 'claude');
    expect(find.text(T.s('지금: {0}', ['Claude Code'])), findsOneWidget);

    await t.tap(find.byKey(const Key('frame.freellmapi')));
    await tick(t);
    expect(find.text(T.s('지금: {0}', ['Claude Code + FreeLLMapi'])), findsOneWidget);

    for (final tab in ['projects', 'freeai', 'usage', 'settings']) {
      await t.tap(find.byKey(Key('nav.$tab')));
      await tick(t);
      expect(find.byKey(const Key('frame.current')), findsOneWidget, reason: '$tab 탭에서도 프레임 바가 보인다');
      expect(find.text(T.s('지금: {0}', ['Claude Code + FreeLLMapi'])), findsOneWidget);
    }

    await t.tap(find.text('Gemini'));
    await tick(t);
    expect(find.text(T.s('지금: {0}', ['Gemini + FreeLLMapi'])), findsOneWidget, reason: '언제든 바꿀 수 있다');
    await t.tap(find.text('Gemini'));
    await tick(t);
    expect(a.frame.active, false);
    expect(t.takeException(), isNull);
  });

  testWidgets('프레임 바: Free AI를 고르면 함께 슬롯이 꺼진다', (t) async {
    final a = await pump(t, pc);
    await t.tap(find.text('Free AI').first);
    await tick(t);
    expect(a.frame.isFree, true);
    await t.tap(find.byKey(const Key('frame.freellmapi')), warnIfMissed: false);
    await tick(t);
    expect(a.frame.companion, '');
    expect(find.text(T.s('지금: {0}', ['Free AI (FreeLLMapi)'])), findsOneWidget);
  });

  testWidgets('프레임 바: 연결 안 된 항목에는 연결 아이콘이 있고, 연결되면 사라진다', (t) async {
    final a = await pump(t, pc);
    expect(find.byKey(const Key('frame.connect.claude')), findsOneWidget);
    expect(find.byKey(const Key('frame.connect.freellmapi')), findsNothing, reason: '메이저를 고르기 전 함께 슬롯은 꺼져 있다');
    a.cli.installed['claude'] = true;
    a.refresh();
    await tick(t);
    expect(find.byKey(const Key('frame.connect.claude')), findsNothing);
    expect(find.byKey(const Key('frame.connect.gemini')), findsOneWidget);
  });

  for (final lang in ['ko', 'en', 'ja', 'zh', 'de']) {
    testWidgets('$lang 휴대폰(360px): 프레임 바가 두 줄로 넘침 없이 그려진다', (t) async {
      final a = await pump(t, const Size(360, 740), lang: lang);
      expect(find.byKey(const Key('frameBar')), findsOneWidget);
      expect(find.byKey(const Key('royalLogo')), findsOneWidget);
      await t.tap(find.byKey(const Key('frame.claude')));
      await tick(t);
      expect(a.frame.main, 'claude');
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('연결 마법사: 누르면 설치가 바로 돌고 로그인에서만 멈춘다 → 로그인 완료 → 끝', (t) async {
    final ops = WizardOps();
    final flow = ConnectFlow('claude', ops);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: Builder(builder: (c) => ConnectWizard(flow)))));
    await tick(t);
    expect(ops.calls, ['node', 'cli', 'login'], reason: '자동 단계는 묻지 않고 끝내고 로그인 창을 연다');
    expect(find.text(T.s('직접 해 주세요')), findsOneWidget);
    expect(find.text(T.s('로그인 완료')), findsOneWidget);
    expect(find.text(T.s('계정 가입 페이지')), findsOneWidget, reason: '계정이 없는 사람을 위한 가입 안내');
    expect(find.text('2/5'), findsOneWidget);

    await t.tap(find.text(T.s('계정 가입 페이지')));
    await tick(t);
    expect(ops.calls.last, startsWith('url:https://'));

    await t.tap(find.byKey(const Key('wizard.next')));
    await tick(t);
    expect(find.textContaining(T.s('아직 로그인이 확인되지 않습니다. 브라우저에서 승인까지 마친 뒤 다시 로그인 완료를 눌러 주세요.')), findsOneWidget);

    ops.loggedIn = true;
    await t.tap(find.byKey(const Key('wizard.next')));
    await tick(t);
    expect(flow.done, true);
    expect(find.text('5/5'), findsOneWidget);
    expect(find.text(T.s('닫기')), findsOneWidget);
    expect(ops.calls.last, 'finish');
    expect(t.takeException(), isNull);
  });

  testWidgets('연결 마법사: FreeLLMapi 창에서 Copy Key만 누르면 붙여넣기 없이 넘어간다', (t) async {
    final ops = KeyOps();
    var clip = '아무 글자';
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') return {'text': clip};
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final flow = ConnectFlow('freellmapi', ops);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: ConnectWizard(flow))));
    await tick(t);
    expect(flow.current?.id, 'f.key');
    expect(find.byKey(const Key('wizard.input')), findsOneWidget);

    await t.pump(const Duration(seconds: 2));
    expect(flow.current?.id, 'f.key', reason: '키가 아닌 글자는 무시');

    clip = ' freellmapi-copied12345 ';
    await t.pump(const Duration(seconds: 2));
    await tick(t);
    expect(ops.saved, 'freellmapi-copied12345');
    expect(flow.current?.id, isNot('f.key'));
    expect(t.takeException(), isNull);
  });

  testWidgets('연결 마법사: 자동 설치가 안 될 때만 직접 설치 안내와 바로가기가 나오고, 다시 시도로 이어진다', (t) async {
    final ops = FailOps();
    final flow = ConnectFlow('freellmapi', ops);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: ConnectWizard(flow))));
    await tick(t);
    expect(flow.failed, true);
    expect(find.text(T.s('설치 파일 받기')), findsOneWidget);
    expect(find.textContaining(T.s('자동 설치가 되지 않았습니다. 아래에서 직접 설치한 뒤 다시 시도를 누르면 이어서 진행합니다.')), findsOneWidget);
    await t.tap(find.text(T.s('설치 파일 받기')));
    await tick(t);
    expect(ops.calls.last, 'url:https://github.com/tashfeenahmed/freellmapi/releases/latest');

    // 사용자가 직접 설치해 FreeLLMapi가 떴다 → 다시 시도 → 나머지는 자동.
    ops.up = true;
    await t.tap(find.byKey(const Key('wizard.retry')));
    await tick(t);
    expect(flow.done, true);
    expect(find.text(T.s('설치 파일 받기')), findsNothing, reason: '성공하면 직접 설치 안내는 사라진다');
    expect(t.takeException(), isNull);
  });

  testWidgets('Free AI 메뉴: 맨 위 AI 고급, 그 아래 FreeLLMapi 상태와 켜기/끄기, Free API 잠금 (Ollama 없음)', (t) async {
    final a = await pump(t, pc);
    await t.tap(find.byKey(const Key('nav.freeai')));
    await tick(t);
    expect(find.byType(FreeAiScreen), findsOneWidget);
    final adv = t.getTopLeft(find.text(T.s('AI 고급 (최신 기능)')).first).dy;
    final card = t.getTopLeft(find.byKey(const Key('freeai.freellmapi'))).dy;
    expect(adv, lessThan(card), reason: 'AI 고급이 맨 위');
    expect(find.byKey(const Key('freeai.ollama')), findsNothing);
    expect(find.textContaining('Ollama'), findsNothing);
    expect(find.byKey(const Key('freeai.localSoon')), findsOneWidget, reason: '로컬 AI 모델은 추후 추가 안내');
    expect(find.byKey(const Key('freeai.freellmapi.connect')), findsOneWidget, reason: '연결 안 됐으면 연결하기 버튼');

    // Free API는 FreeLLMapi가 켜져 있으면 못 켠다.
    await t.scrollUntilVisible(find.byKey(const Key('freeai.direct.switch')), 200, scrollable: find.byType(Scrollable).last);
    expect(t.widget<SwitchListTile>(find.byKey(const Key('freeai.direct.switch'))).onChanged, isNull);
    expect(find.byKey(const Key('nav.keys')), findsNothing);

    // FreeLLMapi를 끄면 Free API를 켤 수 있고, 켜면 왼쪽에 키·모델이 나타난다.
    await t.runAsync(() => a.setFreeComponent('freellmapi', false));
    await tick(t);
    expect(t.widget<SwitchListTile>(find.byKey(const Key('freeai.direct.switch'))).onChanged, isNotNull);
    await t.tap(find.byKey(const Key('freeai.direct.switch')));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tick(t);
    expect(a.frame.freeApiActive, true);
    expect(find.byKey(const Key('nav.keys')), findsOneWidget);
    await t.tap(find.byKey(const Key('nav.keys')));
    await tick(t);
    expect(find.byType(KeysScreen), findsOneWidget);

    // 다시 FreeLLMapi를 켜면 키·모델 메뉴가 사라지고 화면도 Free AI로 돌아온다.
    await t.runAsync(() => a.setFreeComponent('freellmapi', true));
    await tick(t);
    expect(find.byKey(const Key('nav.keys')), findsNothing);
    expect(find.byType(KeysScreen), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('토큰 메뉴: 메이저를 고르기 전엔 안내, 고르면 남은 양·예상 시간이 나온다', (t) async {
    final a = await pump(t, pc);
    await t.tap(find.byKey(const Key('nav.usage')));
    await tick(t);
    expect(find.byType(UsageScreen), findsOneWidget);
    expect(find.textContaining('Claude Code · Gemini · OpenAI'), findsOneWidget);

    await t.runAsync(() => a.selectFrameMain('gemini'));
    await tick(t);
    expect(find.text(T.s('{0} 토큰', ['Gemini'])), findsWidgets);
    expect(find.text(T.s('공식 사용량 페이지')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('토큰 화면 계산: 구간 이름과 남은 시간 표기', (t) async {
    expect(UsageScreen.windowName(300), T.s('5시간 한도'));
    expect(UsageScreen.windowName(10080), T.s('7일 한도'));
    expect(UsageScreen.windowName(60), T.s('{0}시간 한도', [1]));
    expect(UsageScreen.span(const Duration(seconds: 20)), T.s('1분 미만'));
    expect(UsageScreen.span(const Duration(minutes: 135)), T.s('{0}시간 {1}분', [2, 15]));
    expect(UsageScreen.span(const Duration(hours: 50)), T.s('{0}일 {1}시간', [2, 2]));
    expect(MajorUsage.usagePage.keys, containsAll(['claude', 'openai', 'gemini']));
  });
}
