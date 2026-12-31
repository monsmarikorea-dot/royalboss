import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../core/catalog.dart';
import '../core/errors.dart';
import '../core/feedback_guard.dart';
import '../core/frame.dart';
import '../core/free_ai.dart';
import '../core/incidents.dart';
import '../core/google_loopback.dart';
import '../core/group_auth.dart';
import '../core/guard.dart';
import '../core/heartbeat.dart';
import '../core/key_expiry.dart';
import '../core/keys.dart';
import '../core/rules.dart';
import '../core/links.dart';
import '../core/localai.dart';
import '../core/openclaw.dart';
import '../core/chat_memory.dart';
import '../core/flow.dart';
import '../core/project_templates.dart';
import '../core/savings.dart';
import '../core/local_center.dart';
import 'local_runtime.dart';
import '../core/qwen.dart';
import '../core/media.dart';
import '../core/models.dart';
import '../core/pii.dart';
import '../core/frame_menus.dart';
import '../core/hardware_id.dart';
import '../core/policy.dart';
import '../core/unreal.dart';
import 'unreal_session.dart';
import '../core/router.dart';
import '../core/roles.dart';
import '../core/ai_board.dart';
import '../core/session_import.dart';
import '../core/settings.dart';
import '../core/totp.dart';
import '../core/updates.dart';
import '../core/discovery.dart';
import '../hub/cli.dart';
import '../hub/gateway.dart';
import '../hub/limits.dart';
import 'remote_api.dart';
import 'commands.dart';
import 'verify.dart';
import '../core/i18n.dart';

/// 앱 전체 상태. 화면은 이것만 보고 그린다.
class AppState extends ChangeNotifier {
  AppState._(this.settings)
      : catalog = Catalog(settings),
        policy = Policy(settings) {
    router = LlmRouter(catalog, settings);
    router.planOverride = (p, text) => assignFor().apply(p, text);
    links = LinkResolver(catalog);
    updates = Updates(settings, policy);
    commands = Commands(this);
  }

  final Settings settings;
  final Catalog catalog;
  final Policy policy;
  late final LlmRouter router;
  late final LinkResolver links;
  late final Updates updates;
  late final Commands commands;
  late final UpdateSearch updateSearch = UpdateSearch(this);
  // 구글 로그인: 데스크톱은 브라우저 로그인(loopback+PKCE). 휴대폰은 아직 미지원(안내만).
  late final GroupAuth groupAuth = GroupAuth(settings,
      // 구글 로그인: 브라우저 로그인(loopback+PKCE). PC·휴대폰 같은 방식(휴대폰은 실기기 미검증).
      google: LoopbackGoogleSignIn(settings, openBrowser: (u) => launchUrl(u, mode: LaunchMode.externalApplication)));
  // 그룹 게이트: 허용 전이면 프로젝트 채팅을 잠근다(단독/게이트 없는 서버면 항상 열림).
  bool get chatUnlocked => groupAuth.chatUnlocked;
  String get chatLockReason => groupAuth.lockReason;

  /// 구글 로그인 → 그룹 이용 신청. 허용 상태면 받은 토큰으로 바로 관리 서버에 붙는다.
  Future<String> groupEnroll(String groupName, {bool moveHere = false}) async {
    final st = await groupAuth.signInAndEnroll(groupName, device: Platform.localHostname, hw: await hardwareCode(), moveHere: moveHere);
    // 드라이브 앱 폴더(PC 간 공유) 갱신 토큰은 기기 보안 저장소에만 둔다(다음 단계 공유 기능이 쓴다).
    final g = groupAuth.google;
    if (g is LoopbackGoogleSignIn && g.refreshToken.isNotEmpty) {
      await KeyStore.put('google.drive', g.refreshToken);
      g.refreshToken = '';
    }
    await _afterGroupStatus();
    return st;
  }

  /// 허용 여부·그룹 업데이트 신호를 다시 확인한다(화면 버튼 + 1분 주기).
  Future<String> groupRefresh() async {
    await groupAuth.refreshGate();
    final st = settings.memberKey.isEmpty && settings.googleEmail.isEmpty
        ? settings.memberStatus
        : await groupAuth.refreshStatus(build: appBuild, device: Platform.localHostname, hw: await hardwareCode());
    await _afterGroupStatus();
    return st;
  }

  // ───── 언리얼 엔진 게임 테스트 ─────
  /// 메이저 AI(고른 프레임의 구독 CLI, 없으면 자동 라우팅)에 한 번 묻는다.
  Future<String> _askMajor(String prompt) async {
    final c = AiFrame.cliOf[frame.main];
    if (c != null && (cli.installed[c] ?? false)) return askCli(c, prompt);
    if (cli.installed['claude'] ?? false) return askCli('claude', prompt);
    return (await router.chat([ChatMessage('user', prompt)])).text;
  }

  /// 무료 AI에 한 번 묻는다(리서치 전용). 개인정보는 라우터가 가린다.
  Future<String> _askFree(String prompt) async =>
      (await router.chat([ChatMessage('user', prompt)], strategy: settings.freeLlmApiEnabled ? 'auto:freellmapi' : 'auto')).text;

  late final UnrealSession unreal = UnrealSession(
    runProc: (exe, args, {timeout}) => Process.run(exe, args).timeout(timeout ?? const Duration(minutes: 30)),
    askMajor: _askMajor,
    askFree: _askFree,
    // 보안 위협 검토는 Claude(Fable)로. Claude Code가 없으면 메이저 AI로 대신한다.
    askSecurity: (p) => (cli.installed['claude'] ?? false) ? askCli('claude', p) : _askMajor(p),
    onChange: notifyListeners,
  );
  List<UnrealProject> unrealProjects = [];
  bool unrealSearching = false;

  /// 이 PC에서 언리얼 프로젝트를 찾는다(켜져 있는 에디터 우선).
  Future<void> findUnrealProjects() async {
    unrealSearching = true;
    notifyListeners();
    try {
      unrealProjects = await (unrealFinder ?? Unreal.find)();
      if (unreal.project == null && unrealProjects.isNotEmpty) unreal.project = unrealProjects.first;
    } finally {
      unrealSearching = false;
      notifyListeners();
    }
  }

  @visibleForTesting
  Future<List<UnrealProject>> Function()? unrealFinder;

  /// 매일 한 번: 무료 AI가 언리얼 테스트 기능을 리서치해 개선 후보를 남긴다(개선은 다음 패치에서 Claude가 한다).
  Future<String> unrealDailyResearch({bool force = false}) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (!force && settings.getString('unreal.researchDay') == today) return settings.getString('unreal.research') ?? '';
    await settings.setString('unreal.researchDay', today);
    try {
      final text = await _askFree('언리얼 엔진 게임을 자동으로 테스트하는 도구를 개선하려고 합니다. 최신 언리얼 엔진의 자동화 테스트 기능'
          '(Automation Test Framework, Functional Test, Gauntlet, Automation Driver, 성능·메모리 측정)과 다른 게임 테스트 도구의 기능 중에서, '
          '"종목을 적으면 정해진 시간 동안 자동으로 테스트하고 결과를 정리해 주는 도구"에 추가하면 좋은 기능 5가지를 한국어로, '
          '각각 한 줄 설명과 구현 방법 한 줄로 적어 주세요.');
      await settings.setString('unreal.research', text.trim());
      notifyListeners();
      return text.trim();
    } catch (_) {
      return settings.getString('unreal.research') ?? '';
    }
  }

  /// 관리자 툴에 보여 줄 이 기기의 하드웨어 고유 코드.
  Future<String> hardwareCode() async {
    if (settings.deviceId.isEmpty) {
      final r = Random.secure();
      settings.deviceId = List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join();
      await settings.save();
    }
    return HardwareId.get(fallbackId: settings.deviceId);
  }

  /// 설치 직후 구글 확인을 요구하는 관리 서버를 찾아 잠근다(관리자 툴은 하지 않는다).
  /// 자동 테스트에서는 네트워크 탐색을 하지 않는다.
  static bool autoFindVerifyServer = !Platform.environment.containsKey('FLUTTER_TEST');
  Future<void> findVerifyServer() async {
    if (appIsAdmin || settings.adminUrl.isNotEmpty) return;
    if (await groupAuth.findVerifyServer()) {
      notifyListeners();
      unawaited(groupRefresh().catchError((_) => ''));
    }
  }

  bool _groupUpdating = false;
  String _groupUpdateTried = '';
  Future<void> _afterGroupStatus() async {
    if (policy.connected) {
      await policy.sync();
      unawaited(heartbeat?.beat());
    }
    notifyListeners();
    // 관리자가 내 그룹에 '업데이트 시작'을 눌렀으면 새 버전을 받아 자동 설치.
    if (groupAuth.updateReady && !_groupUpdating) {
      _groupUpdating = true;
      try {
        final version = await (groupUpdateCheck ?? _defaultGroupUpdateCheck)();
        // 같은 버전 설치는 한 번만 시도(실패 시 1분마다 되풀이하지 않게).
        if (version != null && version != _groupUpdateTried) {
          _groupUpdateTried = version;
          notice = await (groupUpdateInstall ??
              () => updates.install(onStatus: (s) {
                    notice = s;
                    notifyListeners();
                  }))();
          notifyListeners();
        }
      } catch (e) {
        ErrorLog.add(T.s('그룹 업데이트 실패: {0}', [e]));
      } finally {
        _groupUpdating = false;
      }
    }
  }

  /// 설치할 새 버전이 있으면 그 버전 문자열, 없으면 null.
  Future<String?> _defaultGroupUpdateCheck() async =>
      await updates.check() && updates.available ? updates.latestVersion : null;

  /// 테스트 주입점: 새 버전 확인 / 설치 실행(기본은 서명 검증 설치기 updates).
  @visibleForTesting
  Future<String?> Function()? groupUpdateCheck;
  @visibleForTesting
  Future<String> Function()? groupUpdateInstall;

  // API 키 만료 경고 — 키/상태 화면 배지 + 재발급 안내.
  List<KeyExpiryStatus> get keyExpiryWarnings => KeyExpiry.warnings(settings.keyExpiry);
  int get keyExpiryBadge => KeyExpiry.badgeCount(settings.keyExpiry);
  Future<void> setKeyExpiry(String providerId, String? iso) async {
    if (iso == null || iso.trim().isEmpty) {
      settings.keyExpiry.remove(providerId);
    } else {
      settings.keyExpiry[providerId] = iso.trim();
    }
    await settings.save();
    refresh();
  }
  final CliManager cli = CliManager();

  // ───── AI 프레임 (상단 프레임 바) ─────
  AiFrame get frame => router.frame;

  /// 관리자가 이 계정·지금 프레임에 열어 준 메뉴인가(채팅·설정은 항상 열림).
  bool menuOpen(String menu) => FrameMenus.open(settings.frameMenus, settings.frameMain, menu);
  late final FreeHub freeHub = FreeHub(settings, selfPort: () => gateway?.running == true ? gateway!.port : null);
  /// 지금 연결(설치·실행) 중인 프레임 항목 id — 화면에서 진행 표시.
  String? frameBusy;

  /// 프레임 항목이 바로 쓸 수 있게 연결돼 있는가.
  bool frameConnected(String id) => remoteMode ? (hubFrameConnected[id] ?? false) : _frameConnectedHere(id);

  bool _frameConnectedHere(String id) => switch (id) {
        'claude' => _cliUsable('claude') || KeyStore.has('claude'),
        'gemini' => _cliUsable('gemini') || KeyStore.has('gemini'),
        'openai' => _cliUsable('codex') || KeyStore.has('chatgpt'),
        'freellmapi' => freeHub.freeLlmApi.ok,
        'free' => (settings.freeLlmApiEnabled && freeHub.freeLlmApi.ok) || frame.freeApiActive,
        'direct' => frame.freeApiActive,
        _ => false,
      };

  /// 설치는 돼 있지만 로그인이 풀린 CLI — 프레임 바에 연결 아이콘을 다시 띄워 로그인 안내로 이끈다.
  final Set<String> cliNeedsLogin = {};
  static final _authError = RegExp(r"authenticat|not signed in|isn't signed in|sign in|log ?in|api key|credential|unauthori[sz]ed|401", caseSensitive: false);

  /// CLI에 실제로 물어볼 함수(테스트에서 바꿔 끼움).
  @visibleForTesting
  Future<String> Function(String cliId, String prompt)? cliAsker;

  /// 구독 CLI로 답 한 번 받기. 로그인 문제면 기억해 두고 화면에 알린다.
  Future<String> askCli(String cliId, String prompt) async {
    try {
      // 유료 3사(구독 CLI)에는 관리자가 정한 상위·하위 규칙을 앞에 붙인다(규칙이 없으면 아무것도 붙이지 않음).
      final text = await (cliAsker ?? cli.ask)(cliId, RuleBook.preamble(settings.rulesUpper, settings.rulesLower) + prompt);
      // 답이 왔으면 그 CLI는 지금 쓸 수 있다 → 앞선 실패로 걸린 대기를 풀어 바로 다시 쓴다(로그인 직후 등).
      router.usageOf('cli-$cliId')
        ..cooldownUntil = null
        ..circuitUntil = null;
      if (cliNeedsLogin.remove(cliId)) notifyListeners();
      return text;
    } catch (e) {
      if (_authError.hasMatch('$e') && cliNeedsLogin.add(cliId)) notifyListeners();
      rethrow;
    }
  }

  bool _cliUsable(String cliId) => (cli.installed[cliId] ?? false) && !cliNeedsLogin.contains(cliId);

  Future<void> selectFrameMain(String id) async {
    frame.selectMain(id);
    await settings.save();
    notifyListeners();
    if (remoteMode) await syncFrameWithHub(push: true);
  }

  Future<void> selectFrameCompanion(String id) async {
    frame.selectCompanion(id);
    await settings.save();
    notifyListeners();
    if (remoteMode) await syncFrameWithHub(push: true);
  }

  /// 휴대폰(허브 연결): PC가 알려준 항목별 연결 상태. 실제 일은 PC에서 하므로 PC 기준으로 보여 준다.
  Map<String, bool> hubFrameConnected = {};

  /// 허브(PC)가 휴대폰에 돌려주는 프레임 상태. [set]이 오면 PC의 프레임을 그대로 바꾼다.
  Future<Map<String, dynamic>> _frameForPhone(Map<String, dynamic>? set) async {
    if (set != null) {
      if (set['main'] is String) frame.selectMain(set['main'] as String);
      if (set['companion'] is String) {
        final c = set['companion'] as String;
        settings.frameCompanion = AiFrame.companions.contains(c) ? c : '';
      }
      await settings.save();
      notifyListeners();
    }
    return {
      'main': settings.frameMain,
      'companion': settings.frameCompanion,
      'label': frame.label,
      'freeLlmApiEnabled': settings.freeLlmApiEnabled,
      'freeApiEnabled': settings.freeApiEnabled,
      'connected': {for (final id in AiFrame.names.keys) id: frameConnected(id)},
    };
  }

  /// 휴대폰 → 허브: [push]면 내 선택을 PC에 적용하고, 아니면 PC의 현재 프레임을 가져와 맞춘다.
  Future<bool> syncFrameWithHub({bool push = false}) async {
    try {
      final uri = Uri.parse('${settings.hubUrl}/api/remote/frame');
      final headers = {'authorization': 'Bearer ${settings.hubToken}', 'content-type': 'application/json'};
      final r = push
          ? await http
              .post(uri, headers: headers, body: jsonEncode({'main': settings.frameMain, 'companion': settings.frameCompanion}))
              .timeout(const Duration(seconds: 8))
          : await http.get(uri, headers: headers).timeout(const Duration(seconds: 8));
      if (r.statusCode != 200) return false;
      final j = (jsonDecode(utf8.decode(r.bodyBytes)) as Map).cast<String, dynamic>();
      if (j['main'] is! String) return false; // 프레임을 모르는 예전 버전 허브
      settings
        ..frameMain = j['main'] as String
        ..frameCompanion = '${j['companion'] ?? ''}'
        ..freeLlmApiEnabled = j['freeLlmApiEnabled'] != false
        ..freeApiEnabled = j['freeApiEnabled'] == true;
      hubFrameConnected = {for (final e in ((j['connected'] as Map?) ?? {}).entries) '${e.key}': e.value == true};
      await settings.save();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// FreeLLMapi 켜기/끄기. 끄면 그 프로그램도 닫아 PC 자원을 돌려준다.
  Future<void> setFreeComponent(String which, bool on) async {
    if (which != 'freellmapi') return;
    settings.freeLlmApiEnabled = on;
    await settings.save();
    notifyListeners();
    if (isHub && !on) unawaited(freeHub.stop(which));
    if (on) unawaited(refreshFrame());
  }

  Future<bool> setFreeApi(bool on) async {
    final ok = frame.setFreeApi(on);
    await settings.save();
    notifyListeners();
    return ok;
  }

  /// 연결 상태를 다시 확인한다(CLI 설치 여부, FreeLLMapi 응답). 화면을 열 때·1분마다.
  Future<void> refreshFrame() async {
    try {
      if (remoteMode) {
        await syncFrameWithHub();
        return;
      }
      if (isHub) {
        await cli.detect();
        final before = settings.freeLlmApiUrl;
        await freeHub.probeAll();
        if (settings.freeLlmApiUrl != before) {
          await settings.save();
          await catalog.load();
        }
      }
    } catch (e) {
      ErrorLog.add(T.s('프레임 상태 확인 실패: {0}', [e]));
    }
    notifyListeners();
  }

  /// 반짝이는 연결 아이콘을 눌렀을 때: 설치 → 실행 → 연결까지 알아서 한다. 진행은 채팅에 적는다.
  Future<void> connectFrame(String id) async {
    if (frameBusy != null) return;
    frameBusy = id;
    notifyListeners();
    try {
      if (!isHub) {
        say(T.s('{0} 연결은 PC(허브)에서 합니다. 휴대폰은 허브와 연결하면 PC의 구성을 그대로 씁니다.', [AiFrame.names[id] ?? id]));
        return;
      }
      if (AiFrame.majors.contains(id)) {
        final tool = cliTools.firstWhere((t) => t.id == AiFrame.cliOf[id]);
        await for (final line in cli.connect(tool)) {
          say(line);
        }
        for (final p in projects) {
          if (!p.order.contains(tool.id)) p.order.add(tool.id);
        }
        await saveLocal();
      } else if (id == 'free') {
        if (settings.freeLlmApiEnabled) await _connectFree('freellmapi');
      } else if (id == 'freellmapi') {
        await _connectFree(id);
      }
    } catch (e, st) {
      ErrorLog.add(e, st);
      say(T.s('연결 중 문제가 생겼습니다: {0}', [ErrorLog.redact('$e')]));
    } finally {
      frameBusy = null;
      await refreshFrame();
    }
  }

  Future<void> _connectFree(String which) async {
    final name = AiFrame.names[which]!;
    var st = await freeHub.probeFreeLlmApi();
    if (st.state == FreeState.off) {
      say(T.s('{0}를 실행합니다…', [name]));
      if (!await freeHub.launch(which)) {
        say(T.s('{0}가 설치돼 있지 않아 설치합니다. 몇 분 걸릴 수 있어요…', [name]));
        var failed = '';
        await for (final ev in freeHub.install(which)) {
          if (ev.startsWith('failed')) failed = ev.substring(ev.indexOf(':') + 1);
          if (ev == 'unsupported') failed = T.s('이 기기에서는 자동 설치를 지원하지 않습니다');
        }
        if (failed.isNotEmpty) {
          say(T.s('{0} 설치에 실패했습니다: {1}', [name, failed]));
          return;
        }
        say(T.s('{0} 설치 완료. 실행합니다…', [name]));
        await freeHub.launch(which);
      }
      st = await freeHub.waitFor(which);
    }
    if (st.state == FreeState.off) {
      say(T.s('{0}가 아직 응답하지 않습니다. 잠시 뒤 연결 아이콘을 다시 눌러 주세요.', [name]));
    } else if (st.state == FreeState.needsKey) {
      pendingKeyProvider = 'freellmapi';
      say(T.s('FreeLLMapi가 켜져 있습니다. 트레이 아이콘 창에 있는 통합 키(freellmapi-…)를 복사해 여기에 붙여넣으면 연결이 끝납니다.'));
    } else {
      say(T.s('FreeLLMapi 연결 완료.'));
    }
  }

  /// 프레임에 맞는 프로젝트 실행 순서. 프레임 미선택이면 null(프로젝트 기본 순서).
  /// 'claude@free' = Claude Code를 FreeLLMapi에 붙여 무료 풀로 돌리는 항목.
  (List<String>?, Map<String, Map<String, String>>) frameJobPlan() {
    if (!frame.active) return (null, const {});
    final key = KeyStore.get('freellmapi');
    final freeOk = settings.freeLlmApiEnabled && key.isNotEmpty;
    final env = {
      'claude@free': {
        'ANTHROPIC_BASE_URL': settings.freeLlmApiUrl,
        'ANTHROPIC_AUTH_TOKEN': key,
        'CLAUDE_CODE_AUTO_MODE_SERVER': '0',
      },
    };
    if (frame.isFree) return (freeOk ? ['claude@free'] : <String>[], env);
    return ([AiFrame.cliOf[frame.main]!, if (frame.companion == 'freellmapi' && freeOk) 'claude@free'], env);
  }

  Gateway? gateway;
  Heartbeat? heartbeat;

  final List<ChatMessage> chat = [];
  final List<Project> projects = [];

  // v1.5.3 로컬 AI 센터·대화 요약 보관함
  late final LocalRuntime local = LocalRuntime(settings)..onNotice = _localNotice;
  final ChatMemory memory = ChatMemory();

  // v1.5.4 작업 흐름판·아낀 토큰
  final FlowBoard flows = FlowBoard();

  /// 유료로 치는 업체: 메이저 3사(구독 CLI·API)와 유료 등급.
  bool isPaidProvider(String id) {
    if (id.startsWith('local-')) return false;
    if (AiFrame.providersOf.values.any((l) => l.contains(id))) return true;
    return catalog.byId(id)?.tier == Tier.premium;
  }

  /// 이번 달 아낀 토큰(추정).
  SavingsReport savings({DateTime? now}) {
    final t = now ?? DateTime.now();
    return Savings.compute(router.records, isPaidProvider, now: t, summarySaved: Savings.readMonthly(settings.getString('summarySaved'), t));
  }
  bool _summarizing = false;
  Timer? _summaryTimer;
  final List<Timer> _timers = []; // start()가 건 타이머(종료 때 모두 해제)
  bool _shutDown = false;
  final Map<String, List<JobEvent>> jobLog = {};
  bool busy = false;
  bool locked = false;
  String? notice; // 관리자가 보낸 알림 등
  String? pendingKeyProvider; // "XXX 연동해줘" 뒤 붙여넣을 키를 기다리는 업체
  /// 개인정보 차단이 켜져 있을 때 메이저3로 원문을 보내려면 매번 사용자 동의를 받는다.
  /// UI(RoyalBossApp)가 다이얼로그로 연결한다. 없으면 거부=가림.
  Future<bool> Function(Provider provider, List<PiiFinding> found)? piiConsentHandler;

  /// 허브(PC) 여부. 윈도우·리눅스 데스크톱은 허브, 안드로이드는 원격 + 단독 채팅.
  bool get isHub => !Platform.isAndroid && !Platform.isIOS;
  bool get remoteMode => Platform.isAndroid && settings.hubUrl.isNotEmpty;

  static Future<AppState> create() async {
    final s = await Settings.load();
    await ErrorLog.init();
    await KeyStore.loadAll();
    final a = AppState._(s);
    await a.catalog.load();
    a._loadLocal();
    a.router.onRecord = a._saveRecordsSoon;
    a.router.onPiiConsent = (p, f) async => await (a.piiConsentHandler?.call(p, f) ?? Future<bool>.value(false));
    a.cli.onPiiBlocked = (entry, f) => a.router.audit('pii_blocked_free', entry, f);
    a.router.cliReady = (id) => a.isHub && (a.cli.installed[id] ?? false);
    a.router.onCliChat = a.askCli;
    IncidentLog.init(s, appVersion: appVersion, appBuild: appBuild);
    ErrorLog.onAdd = (m) => IncidentLog.record('error', m);
    return a;
  }

  // ───── 시작 ─────
  Timer _every(Duration d, void Function(Timer) f) {
    final t = Timer.periodic(d, f);
    _timers.add(t);
    return t;
  }

  Timer _after(Duration d, void Function() f) {
    final t = Timer(d, f);
    _timers.add(t);
    return t;
  }

  Future<void> start() async {
    // 지난 실행이 시작 20초를 못 버티고 꺼졌으면 비정상 종료로 기록(관리자 보고).
    if (settings.crashCount >= 1) IncidentLog.record('crash', T.s('지난 실행이 시작 직후 비정상 종료됨'));
    await settings.markStarting();
    final hang = HangWatch();
    _every(hang.period, (_) {
      final sec = hang.tick();
      if (sec != null) IncidentLog.record('hang', '화면 멈춤 ${sec}s');
    });
    // 휴대폰은 PC 설치판의 리모컨: 자기 AI·키·로컬 AI·보고는 돌리지 않고 PC를 찾고 앱 업데이트만 확인한다.
    if (!isHub) {
      if (settings.hubUrl.isNotEmpty) unawaited(findHub());
      if (await updates.check()) notifyListeners();
      return;
    }
    unawaited(refreshFrame());
    _every(const Duration(minutes: 1), (_) => unawaited(refreshFrame()));
    // v1.5.6: 쓰던 프로젝트·세션 가져오기 + 지휘판의 로컬 AI 상태
    unawaited(refreshImported());
    unawaited(refreshLocalBoard());
    _every(const Duration(seconds: 20), (_) => unawaited(refreshLocalBoard())); // 꺼졌는데 초록으로 남지 않게
    _every(const Duration(minutes: 10), (_) => unawaited(refreshImported()));
    await Guard.I.rememberSelf();
    if (Guard.I.debuggerPresent) notice = T.s('보안: 디버거가 감지되었습니다. 키·프로젝트 실행이 잠깁니다.');
    catalog.startAutoRefresh(notifyListeners); // 최초 실행 1분 안 + 하루 1회
    // v1.5.3 로컬 AI 센터: ROYALBOSS와 함께 켠다(서버 → 사양 → 메모리 배분 → 감시)
    if (isHub && LocalRuntime.supported() && settings.localWithApp) {
      unawaited(local.startAll().then((r) {
        if (r == 'other_running' && local.lastBlocked != null) notice = local.lastBlocked!;
        if (r == 'ok' || r == 'other_running') notifyListeners();
      }).catchError((Object e) => ErrorLog.add(T.s('로컬 AI 시작 실패: {0}', [e]))));
    }
    if (isHub) {
      JobLimits.instance.registerRestart();
      JobLimits.instance.configure(cpuPercent: settings.cpuLimitPercent, memGb: settings.memLimitGb);
      await cli.detect();
      await startGateway();
    } else if (settings.hubUrl.isNotEmpty) {
      unawaited(findHub());
    }
    unawaited(policy.sync().then((_) => notifyListeners()));
    heartbeat = Heartbeat(settings, policy, catalog, onCommand: _remoteCommand, status: _status, onNews: (n) {
      notice = T.s('새 API 업체 {0}곳이 승인되었습니다. 키·모델 → 키 미등록 탭에서 확인하세요', [n]);
      notifyListeners();
    })
      ..onMenus = notifyListeners
      ..start();
    // 그룹 인증: 시작할 때와 1분마다 허용 여부·그룹 업데이트 신호를 확인(실패는 조용히 다음 주기에).
    if (settings.adminUrl.isNotEmpty) unawaited(groupRefresh().catchError((_) => ''));
    if (autoFindVerifyServer) unawaited(findVerifyServer().catchError((_) {}));
    _every(const Duration(minutes: 1), (_) {
      if (settings.adminUrl.isNotEmpty) unawaited(groupRefresh().catchError((_) => ''));
    });
    if (await updates.check()) notifyListeners();
    // 주기적 키 상태 점검 (시작 1분 뒤 + 6시간마다)
    _after(const Duration(minutes: 1), () => router.healthCheck().then((_) => notifyListeners()));
    _every(const Duration(hours: 6), (_) => router.healthCheck().then((_) => notifyListeners()));
    _after(const Duration(seconds: 20), () {
      settings.markStarted(); // 20초 버티면 정상 시작으로 봄
      if (!Platform.isAndroid) Updates.markHealthy(); // 업데이트 직후였다면 롤백 대기 해제
    });
    // 자동 설치: 관리자가 자동 업데이트를 허락했으면 작업이 없을 때 조용히 설치(시작 2분 뒤 + 1시간마다)
    void autoUpdate() => unawaited(updates
        .autoInstallIfIdle(runningJobs: cli.running, onStatus: (s) {
          notice = s;
          notifyListeners();
        })
        .catchError((e) {
      ErrorLog.add(T.s('자동 업데이트 실패: {0}', [e]));
      return false;
    }));
    _after(const Duration(minutes: 2), autoUpdate);
    _every(const Duration(hours: 1), (_) => autoUpdate());
  }

  Future<void> startGateway() async {
    try {
      gateway?.stop();
      var id = settings.getString('hubId');
      if (id == null || id.isEmpty) {
        id = randomToken(12);
        await settings.setString('hubId', id);
      }
      gateway = Gateway(router, cli, () => projects, () => unifiedKey, updateInfo: updates.infoForHub)
        ..runProject = ((p, prompt, sink) => runProject(p, prompt, sink: sink))
        ..runCommand = commands.handleCollect
        ..frameSync = _frameForPhone
        ..remoteState = this.remoteState
        ..remoteCall = this.remoteCall;
      // 기본 포트가 다른 프로그램에 잡혀 있으면 다음 포트로 옮겨 연다(휴대폰은 같은 망 탐색으로 새 포트를 찾는다).
      // 단, 그 포트의 주인이 이미 실행 중인 이 ROYALBOSS면 중복 실행이므로 열지 않는다.
      Object? last;
      StackTrace? lastSt;
      for (var port = Gateway.defaultPort; port < Gateway.defaultPort + 10; port++) {
        try {
          await gateway!.start(lan: settings.allowLan, port: port, serverId: id);
          last = null;
          break;
        } catch (e, st) {
          last = e;
          lastSt = st;
          if (await _sameHubAt(port, id)) break;
        }
      }
      if (last != null) ErrorLog.add(T.s('게이트웨이 시작 실패: {0}', [last]), lastSt);
    } catch (e, st) {
      ErrorLog.add(T.s('게이트웨이 시작 실패: {0}', [e]), st);
    }
  }

  /// 그 포트에서 듣고 있는 것이 같은 허브 id의 ROYALBOSS인가(= 이미 실행 중).
  Future<bool> _sameHubAt(int port, String id) async {
    try {
      final r = await http.get(Uri.parse('http://127.0.0.1:$port/hello')).timeout(const Duration(seconds: 2));
      if (r.statusCode != 200) return false;
      final j = jsonDecode(r.body);
      return j is Map && j['service'] == 'hub' && j['serverId'] == id;
    } catch (_) {
      return false;
    }
  }

  String get unifiedKey {
    var k = settings.getString('unifiedKey');
    if (k == null || k.isEmpty) {
      k = 'rb-${randomToken(32)}';
      settings.setString('unifiedKey', k);
    }
    return k;
  }

  /// 휴대폰: 허브 PC의 IP가 바뀌었으면 같은 와이파이에서 다시 찾는다.
  Future<void> findHub() async {
    final ok = await Discovery.verify(settings.hubUrl, key: settings.hubToken, expectId: settings.hubServerId, service: 'hub');
    if (ok != null) return;
    final u = await Discovery.find(current: '', known: const [], key: settings.hubToken, serverId: settings.hubServerId, service: 'hub');
    if (u != null) {
      settings.hubUrl = u;
      await settings.save();
      notifyListeners();
    }
  }

  /// 휴대폰 ↔ 허브 연결 코드: "허브주소|통합키|허브ID"
  String get pairCode {
    final ip = _lanIp ?? '127.0.0.1';
    return 'http://$ip:${gateway?.port ?? Gateway.defaultPort}|$unifiedKey|${settings.getString('hubId') ?? ''}';
  }

  String? _lanIp;
  Future<void> detectLanIp() async {
    for (final ni in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
      for (final a in ni.addresses) {
        if (a.address.startsWith('192.168.') || a.address.startsWith('10.') || a.address.startsWith('172.')) {
          _lanIp = a.address;
          notifyListeners();
          return;
        }
      }
    }
  }

  Future<String> pairWithHub(String code) async {
    final p = code.trim().split('|');
    if (p.length < 2) return T.s('연결 코드 형식이 아닙니다');
    final id = await Discovery.verify(p[0], key: p[1], service: 'hub');
    if (id == null) return T.s('허브를 확인하지 못했습니다 (같은 와이파이인지, PC에서 휴대폰 연결 허용이 켜져 있는지 확인)');
    settings
      ..hubUrl = p[0]
      ..hubToken = p[1]
      ..hubServerId = id;
    await settings.save();
    notifyListeners();
    return T.s('허브에 연결했습니다');
  }

  // ───── 저장 ─────
  Timer? _recTimer;
  void _saveRecordsSoon() {
    _recTimer?.cancel();
    _recTimer = Timer(const Duration(seconds: 5), () {
      final keep = router.records.length > 3000 ? router.records.sublist(router.records.length - 3000) : router.records;
      settings.setString('records', jsonEncode(keep.map((r) => r.toJson()).toList()));
    });
  }

  void _loadLocal() {
    try {
      final rj = jsonDecode(settings.getString('records') ?? '[]') as List;
      router.records.addAll(rj.map((e) => RequestRecord.fromJson(e as Map)));
    } catch (_) {}
    try {
      final pj = jsonDecode(settings.getString('projects') ?? '[]') as List;
      projects
        ..clear()
        ..addAll(pj.map((e) => Project.fromJson((e as Map).cast<String, dynamic>())));
      final cj = jsonDecode(settings.getString('chat') ?? '[]') as List;
      chat
        ..clear()
        ..addAll(cj.map((e) => ChatMessage.fromJson((e as Map).cast<String, dynamic>())));
      memory.decode(settings.getString('summaries'));
      try {
        flows.items.addAll((jsonDecode(settings.getString('flows') ?? '[]') as List).map((e) => TaskFlow.fromJson(e as Map)));
      } catch (_) {}
    } catch (e) {
      ErrorLog.add(T.s('저장된 대화·프로젝트 복구 실패: {0}', [e]));
    }
  }

  Future<void> saveLocal() async {
    await settings.setString('projects', jsonEncode(projects.map((p) => p.toJson()).toList()));
    // 앱 메모리도 무한히 늘지 않게: 600개를 넘으면 오래된 것을 파일 보관함으로 넘기고 비운다.
    if (chat.length > 600) {
      final old = chat.sublist(0, chat.length - 400);
      chat.removeRange(0, chat.length - 400);
      await _archive('chat-archive.jsonl', old.map((m) => m.toJson()));
    }
    final keep = chat.length > 400 ? chat.sublist(chat.length - 400) : chat;
    await settings.setString('chat', jsonEncode(keep.map((m) => m.toJson()).toList()));
    final over = memory.archiveOverflow();
    if (over.isNotEmpty) await _archive('summary-archive.jsonl', over.map((x) => x.toJson()));
    await settings.setString('summaries', memory.encode());
    await settings.setString('flows', jsonEncode([for (final f in flows.items) f.toJson()]));
  }

  /// 원문 보관함(앱 폴더): 지우지 않고 덧붙이기만 한다. 모델과 상관없는 JSON 한 줄씩.
  Future<void> _archive(String name, Iterable<Map<String, dynamic>> rows) async {
    try {
      final dir = Directory('${Platform.environment['APPDATA'] ?? Directory.systemTemp.path}${Platform.pathSeparator}ROYALBOSS');
      await dir.create(recursive: true);
      await File('${dir.path}${Platform.pathSeparator}$name')
          .writeAsString(rows.map((r) => '${jsonEncode(r)}\n').join(), mode: FileMode.append, flush: true);
    } catch (e) {
      ErrorLog.add(T.s('대화 보관함 저장 실패: {0}', [e]));
    }
  }

  // ───── v1.5.3 대화 요약(로컬 AI) ─────
  /// 요약할 때가 됐으면 한가할 때(답이 끝나고 20초 동안 새 요청이 없을 때) 요약한다.
  void _summarizeWhenIdle() {
    if (!memory.due(chat)) return;
    _summaryTimer?.cancel();
    _summaryTimer = Timer(const Duration(seconds: 20), () {
      if (!busy) unawaited(summarizeNow());
    });
  }

  /// 지금 요약. 요약 모델은 로컬 AI만 쓴다(대화에 개인정보가 있을 수 있어 무료 AI로 보내지 않음).
  /// 결과: 'ok' | 'none'(로컬 모델 없음) | 'nothing'(요약할 것 없음) | 'fail'
  Future<String> summarizeNow() async {
    if (_summarizing || remoteMode) return 'nothing';
    _summarizing = true;
    try {
      if (local.spec == null) await local.readSpec();
      final model = local.summaryModelFor(await local.installed());
      if (model == null) return 'none';
      final alloc = local.plan.where((a) => a.model == model).firstOrNull;
      final ctx = alloc?.ctx ?? LocalCenter.info(model).ctx;
      final lowSpec = (local.spec?.tier ?? SpecTier.low) == SpecTier.low;
      final s = await ChatMemory.build(
        all: chat,
        previous: memory.latest,
        model: 'local:$model',
        ctx: ctx,
        run: (p, {required int ctx}) => local.summarize(model, p, ctx: ctx),
        localCheck: lowSpec ? null : (src, sum) => local.crossCheck(model, src, sum, ctx: ctx),
      );
      if (s == null) return memory.due(chat) ? 'fail' : 'nothing';
      memory.summaries.add(s);
      await saveLocal();
      return 'ok';
    } finally {
      _summarizing = false;
    }
  }

  void _localNotice(String code) {
    if (code == 'local_restart') {
      notice = T.s('로컬 AI 서버가 멈춰 다시 켰습니다.');
    } else if (code == 'local_stop') {
      notice = T.s('메모리가 계속 부족해 로컬 AI를 내렸습니다. 필요하면 다시 올립니다.');
    } else if (code.startsWith('local_unload:')) {
      notice = T.s('메모리가 부족해 뒤 순서 로컬 AI({0})를 내렸습니다.', [code.substring(13)]);
    }
    IncidentLog.record('local_ai', code);
    notifyListeners();
  }

  /// ROYALBOSS 종료: 로컬 AI 모두 끄기 + 타이머·연결 정리 + 저장.
  Future<void> shutdown() async {
    if (_shutDown) return;
    _shutDown = true;
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    _summaryTimer?.cancel();
    heartbeat?.stop();
    try {
      await local.close().timeout(const Duration(seconds: 8));
    } catch (_) {}
    await saveLocal();
  }

  void refresh() => notifyListeners();

  void say(String text) {
    chat.add(ChatMessage('assistant', text, system: true));
    notifyListeners();
  }

  // ───── v1.5.6: 가져온 프로젝트·세션, 세션별 AI 배정, 상단 AI 지휘판 ─────
  /// 이 PC에서 쓰던 Claude Code·Codex·Gemini 프로젝트·세션(+ 넣어 준 웹 내보내기 파일).
  List<ImportedProject> imported = [];

  /// 지금 고른 세션 키: '' = ROYALBOSS 새 세션, '<출처>:<세션 id>' = 가져온 세션.
  String sessionKey = '';
  String sessionTitle = '';
  int _sessionSavedStart = 0;

  /// 로컬 AI(Ollama)에 설치된 모델(지휘판 표시용, 1분마다 갱신).
  List<String> localInstalled = [];
  bool localUp = false;

  /// v1.5.8 OpenClaw(최상위 지휘) 게이트웨이 상태·설정. 1분마다 지휘판과 함께 갱신.
  OpenClawState openclawState = OpenClawState.missing;
  OpenClawConfig? openclawCfg;

  /// 테스트 주입점.
  Future<OpenClawConfig?> Function()? openclawReader;
  OpenClawProbe Function()? openclawProbe;

  /// OpenClaw를 찾아 상태를 갱신하고, 쓸 수 있으면 업체 목록에 넣고 게이트웨이 키를 저장한다.
  Future<OpenClawState> refreshOpenClaw() async {
    if (!isHub) return openclawState;
    final cfg = await (openclawReader ?? () => OpenClawConfig.read())();
    final probe = (openclawProbe ?? OpenClawProbe.new)();
    final st = await probe.check(cfg);
    probe.close();
    final changed = st != openclawState || cfg?.primary != openclawCfg?.primary;
    openclawState = st;
    openclawCfg = cfg;
    router.openclawUp = st == OpenClawState.up;
    if (st == OpenClawState.up && cfg != null) {
      if ((cfg.token).isNotEmpty && KeyStore.get(OpenClaw.id) != cfg.token) await KeyStore.put(OpenClaw.id, cfg.token);
      if (catalog.byId(OpenClaw.id)?.baseUrl != OpenClaw.provider(cfg.port).baseUrl) {
        await catalog.addProviders([OpenClaw.provider(cfg.port)]);
      }
      if (settings.openclawPort != cfg.port || settings.openclawBrainLocal != cfg.brainLocal) {
        settings.openclawPort = cfg.port;
        settings.openclawBrainLocal = cfg.brainLocal;
        await settings.save();
      }
    }
    if (changed) notifyListeners();
    return st;
  }

  /// OpenClaw를 최상위 지휘로 켜고 끈다. 켤 때 게이트웨이가 준비 안 됐으면 무엇이 필요한지 돌려준다.
  Future<String> setCommander(bool openclaw) async {
    if (!openclaw) {
      settings.commander = '';
      await settings.save();
      notifyListeners();
      return T.s('최상위 지휘를 로컬 AI로 되돌렸습니다. OpenClaw는 켜진 채로 두고 일만 맡기지 않아요.');
    }
    final st = await refreshOpenClaw();
    if (st != OpenClawState.up) return openclawHelp(st);
    // 안전 점검: 127.0.0.1 밖으로 열렸거나 오래된 버전(CVE-2026-27004)이면 지휘로 쓰지 않는다.
    final version = await (openclawVersion ?? _openclawVersion)();
    final block = OpenClawSafety.blocking(openclawCfg!, version);
    if (block.contains('bind')) {
      return T.s('OpenClaw 게이트웨이가 이 PC 밖으로도 열려 있어(bind: {0}) 최상위 지휘로 쓰지 않았어요. `openclaw config set gateway.bind loopback` 후 다시 해 주세요.', [openclawCfg!.bind]);
    }
    if (block.contains('version')) {
      return T.s('OpenClaw 버전({0})을 확인하지 못했거나 {1}보다 낮아요. 다른 세션 대화가 보이는 보안 문제(CVE-2026-27004)가 있어 업데이트 후 다시 해 주세요.', [version ?? '?', OpenClawSafety.minVersion]);
    }
    settings.commander = 'openclaw';
    await settings.save();
    notifyListeners();
    final brain = openclawCfg?.primary ?? '';
    return [
      T.s('OpenClaw를 최상위 지휘로 바꿨습니다. 애매한 일 나누기와 로컬 칸 일은 OpenClaw가 먼저 맡아요.'),
      T.s('두뇌 모델: {0}', [brain.isEmpty ? '?' : brain]),
      if (!settings.openclawBrainLocal)
        T.s('두뇌가 PC 밖(클라우드) 모델이라 개인정보·프로젝트 코드는 OpenClaw에 넘기지 않아요. OpenClaw 두뇌를 ollama/… 로컬 모델로 바꾸면 풀려요.'),
      T.s('위험한 일(지우기·배포·결제)은 그대로 유료 코딩 AI가, 개인정보 차단·호출 상한은 OpenClaw보다 위에서 계속 지켜요.'),
      T.s('OpenClaw가 멈추거나 꺼지면 바로 로컬 AI 총괄이 이어받아요.'),
      if (OpenClawSafety.wideSessions(openclawCfg!))
        T.s('권장: OpenClaw 세션 보기 범위가 넓어요({0}). `openclaw config set tools.sessions.visibility self`로 좁혀 주세요.', [openclawCfg!.sessionsVisibility]),
    ].join('\n');
  }

  /// 테스트 주입점: OpenClaw 버전 읽기.
  Future<String?> Function()? openclawVersion;

  Future<String?> _openclawVersion() async {
    try {
      final r = await Process.run(Platform.isWindows ? 'openclaw.cmd' : 'openclaw', ['--version'], runInShell: Platform.isWindows)
          .timeout(const Duration(seconds: 10));
      return r.exitCode == 0 ? '${r.stdout}'.trim() : null;
    } catch (_) {
      return null;
    }
  }

  /// OpenClaw가 준비 안 됐을 때 사용자에게 보일 안내.
  String openclawHelp(OpenClawState st) => switch (st) {
        OpenClawState.missing => T.s('OpenClaw가 이 PC에서 실행 중이 아니에요. OpenClaw(무료, MIT)를 설치·실행한 뒤 다시 눌러 주세요.\n윈도우: OpenClaw Windows Hub 설치 또는 PowerShell에서 `iwr -useb https://openclaw.ai/install.ps1 | iex`\n두뇌 모델은 이미 있는 로컬 모델(ollama/…)로 고르면 토큰 0이고 개인정보도 PC 밖으로 안 나가요.'),
        OpenClawState.httpOff => T.s('OpenClaw는 실행 중이지만 ROYALBOSS가 일을 맡길 창구(OpenAI 호환)가 꺼져 있어요. 채팅에 "OpenClaw 창구 켜줘"라고 하면 OpenClaw 명령으로 켜요.\n직접 하려면: `openclaw config set gateway.http.endpoints.chatCompletions.enabled true`'),
        OpenClawState.needsToken => T.s(
            'OpenClaw 게이트웨이 키를 읽지 못했어요. OpenClaw 설정(~/.openclaw/openclaw.json)의 gateway.auth.token을 확인하거나 OPENCLAW_GATEWAY_TOKEN 환경 변수를 넣어 주세요.'),
        OpenClawState.up => T.s('OpenClaw 연결됨'),
      };

  /// 사용자가 요청하면 OpenClaw 자체 명령으로 OpenAI 호환 창구를 켠다(설정 파일을 직접 고치지 않음).
  Future<String> enableOpenClawHttp() async {
    if (!isHub) return T.s('PC에서만 할 수 있어요.');
    try {
      final r = await Process.run(Platform.isWindows ? 'openclaw.cmd' : 'openclaw', enableCommand, runInShell: Platform.isWindows);
      if (r.exitCode != 0) return T.s('OpenClaw 명령이 실패했어요: {0}', ['${r.stderr}'.trim()]);
    } catch (e) {
      return T.s('OpenClaw 명령을 찾지 못했어요({0}). OpenClaw가 설치됐는지 확인해 주세요.', [e]);
    }
    await Future<void>.delayed(const Duration(seconds: 2)); // 게이트웨이가 설정을 다시 읽는 시간
    final st = await refreshOpenClaw();
    return st == OpenClawState.up ? T.s('OpenClaw 창구를 켰어요. 이제 "OpenClaw 지휘"라고 하면 최상위 지휘로 바뀌어요.') : openclawHelp(st);
  }

  /// 가져온 목록을 다시 읽는다(CLI 기록은 자동, 웹 내보내기는 저장된 것 유지).
  Future<void> refreshImported({String? homeDir}) async {
    if (!isHub) return;
    // 테스트에서는 실행하는 컴퓨터의 진짜 기록을 읽지 않는다(경로를 준 경우만).
    if (homeDir == null && Platform.environment.containsKey('FLUTTER_TEST')) return;
    try {
      final cliProjects = await SessionImport.scanAll(homeDir: homeDir);
      final web = SessionImport.decode(settings.getString('import.web'));
      imported = [...cliProjects, ...web];
      notifyListeners();
    } catch (e) {
      ErrorLog.add(T.s('세션 가져오기 실패: {0}', [e]));
    }
  }

  /// claude.ai·ChatGPT "데이터 내보내기"의 conversations.json(+ claude.ai의 projects.json)을 넣는다.
  Future<int> importExport(String conversationsJson, {String? projectsJson}) async {
    final ps = SessionImport.parseExport(conversationsJson,
        claudeProjects: projectsJson == null ? const {} : SessionImport.parseClaudeProjects(projectsJson));
    if (ps.isEmpty) return 0;
    final src = ps.first.source;
    final keep = SessionImport.decode(settings.getString('import.web')).where((p) => p.source != src);
    final web = [...keep, ...ps];
    await settings.setString('import.web', SessionImport.encode(web));
    imported = [...imported.where((p) => p.source != src), ...ps];
    notifyListeners();
    return ps.fold<int>(0, (a, p) => a + p.sessions.length);
  }

  /// 왼쪽 메뉴에서 세션을 고른다(빈 키 = 새 세션).
  void openSession(String key, String title) {
    sessionKey = key;
    sessionTitle = title;
    _sessionSavedStart = savings().saved;
    notifyListeners();
  }

  /// 이 세션을 연 뒤로 아낀 토큰(추정).
  int get sessionSaved {
    final n = savings().saved - _sessionSavedStart;
    return n < 0 ? 0 : n;
  }

  SessionAssign assignFor([String? key]) => SessionAssign.decode(settings.getString('assign.${key ?? sessionKey}'));

  Future<void> setAssign(SessionAssign a, [String? key]) async {
    await settings.setString('assign.${key ?? sessionKey}', a.encode());
    notifyListeners();
  }

  /// 상단 지휘판 입력.
  BoardInput boardInput() {
    final slots = local.slots(localInstalled);
    bool inst(String id) => cli.installed[id] ?? false;
    return BoardInput(
      localMain: slots.isNotEmpty
          ? slots.first.model
          : (localInstalled.isNotEmpty ? localInstalled.first : (settings.localPriority.isNotEmpty ? settings.localPriority.first : null)),
      localSecond: slots.length > 1 ? slots[1].model : null,
      localUp: localUp,
      cli: {
        'claude': (inst('claude'), frameConnected('claude')),
        'codex': (inst('codex'), frameConnected('openai')),
        'gemini': (inst('gemini'), frameConnected('gemini')),
      },
      freeLlmApi: frameConnected('freellmapi'),
      directKeys: frame.freeApiActive ? catalog.providers.where((p) => p.needsKey && KeyStore.has(p.id)).length : 0,
      upperRules: settings.rulesUpper.length,
      lowerRules: settings.rulesLower.length,
      lastRole: router.lastPlan?.role,
      lastProvider: router.records.isEmpty ? '' : router.records.last.provider,
      openclaw: openclawState,
      openclawCommands: settings.commander == 'openclaw',
      openclawBrain: openclawCfg?.primary ?? '',
    );
  }

  Future<void> refreshLocalBoard() async {
    if (!isHub || !LocalRuntime.supported()) return;
    if (!Platform.environment.containsKey('FLUTTER_TEST') || openclawProbe != null) unawaited(refreshOpenClaw());
    final up = await local.up();
    // 서버가 잠깐 꺼져도(다시 켜는 중) 마지막으로 본 모델 목록은 유지한다 → "설치 전"으로 잘못 보이지 않게.
    final inst = up ? await local.installed() : localInstalled;
    if (up != localUp || inst.join(',') != localInstalled.join(',')) {
      localUp = up;
      localInstalled = inst;
      notifyListeners();
    }
  }

  /// 첫 실행 설정을 마쳤는가(마친 뒤에만 상단을 접을 수 있다).
  bool get setupDone => (settings.getString('setup.done') ?? '').isNotEmpty;

  Future<void> finishSetup() async {
    await settings.setString('setup.done', DateTime.now().toIso8601String());
    notifyListeners();
  }

  void clearChat() {
    chat.clear();
    saveLocal();
    notifyListeners();
  }

  // ───── 채팅 입력 ─────
  Future<void> send(String text) async {
    if (text.trim().isEmpty || busy) return;
    if (locked) {
      say(T.s('관리자가 이 앱을 잠갔습니다. 관리자에게 잠금 해제를 요청하세요.'));
      return;
    }
    chat.add(ChatMessage('user', text.trim()));
    busy = true;
    notifyListeners();
    try {
      await commands.handle(text.trim());
    } catch (e, st) {
      ErrorLog.add(e, st);
      say(T.s('오류: {0}', [ErrorLog.redact('$e')]));
    } finally {
      busy = false;
      await saveLocal();
      notifyListeners();
    }
  }

  /// 일반 대화: 휴대폰이 허브에 연결돼 있으면 허브를 통해, 아니면 직접 라우팅.
  Future<void> askAi(String strategy) async {
    if (remoteMode) {
      final r = await http
          .post(Uri.parse('${settings.hubUrl}/api/remote/chat'),
              headers: {'authorization': 'Bearer ${settings.hubToken}', 'content-type': 'application/json'},
              body: jsonEncode({'messages': [for (final m in chat.where((m) => !m.system)) {'role': m.role, 'content': m.content}]}))
          .timeout(const Duration(minutes: 3));
      final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
      if (r.statusCode != 200) throw Exception(j['error']);
      chat.add(ChatMessage('assistant', '${j['text']}', via: '${j['via']}'));
      return;
    }
    // 요약본이 있으면 [요약 + 원문 고정 구역 + 그 뒤 대화]만 보낸다(이전 대화 다시 읽는 토큰 절약).
    final full = chat.where((m) => !m.system).toList();
    final hist = memory.context(full);
    final r = strategy == 'fusion' ? await router.fusion(hist) : await router.chat(hist, strategy: strategy);
    // v1.5.4 아낀 토큰: 요약 덕분에 유료 AI에 보내지 않은 이전 대화(원래 길이 − 보낸 길이)
    if (hist.length != full.length && isPaidProvider(r.provider.id)) {
      int len(List<ChatMessage> l) => l.fold(0, (n, m) => n + ChatMemory.estimateTokens(m.content));
      await settings.setString('summarySaved', Savings.addMonthly(settings.getString('summarySaved'), DateTime.now(), len(full) - len(hist)));
    }
    if (r.masked.isNotEmpty) {
      say(T.s('개인정보 {0}건({1})을 가리고 {2}에 보냈습니다.', [r.masked.length, r.masked.map((f) => f.kind).toSet().join(', '), r.provider.name]));
    }
    chat.add(ChatMessage('assistant', r.text, via: T.s('{0} · {1} · {2}초', [r.provider.name, r.model, (r.ms / 1000).toStringAsFixed(1)])));
    _summarizeWhenIdle();
  }

  /// 코딩 도구가 ROYALBOSS를 쓰도록 설정하는 방법 (FreeLLMAPI의 setup 명령 대응).
  String get setupGuide {
    final base = 'http://127.0.0.1:${gateway?.port ?? Gateway.defaultPort}';
    return 'ROYALBOSS 로컬 API 연결 방법\n'
        '· OpenAI 호환 도구 (Cursor, Continue, Aider, Open WebUI 등): Base URL $base/v1 · API 키 = 통합 키\n'
        '· Codex CLI: 환경 변수 OPENAI_BASE_URL=$base/v1, OPENAI_API_KEY=통합 키\n'
        '· Anthropic SDK: ANTHROPIC_BASE_URL=$base · ANTHROPIC_API_KEY=통합 키 (Claude Code는 본인 Claude 계정 사용 권장)\n'
        '· MCP(ChatGPT·Claude 데스크톱 등): $base/mcp\n'
        '· 모델 이름: auto, auto:fast, auto:free, auto:smart, auto:reliable, fusion, auto:업체id\n'
        '통합 키는 설정 → 허브 연결에서 복사하세요.';
  }

  // ───── 생성형 미디어(만들기) ─────
  MediaGen? _media;
  MediaGen get media => _media ??= MediaGen(router);

  /// "고양이 이미지 만들어줘" 같은 생성 명령. 같은 종목 안에서 업체 자동 전환.
  Future<void> generateMedia(String modality, String prompt, void Function(String) out) async {
    final label = {'image': T.s('이미지'), 'music': T.s('음악'), 'video': T.s('동영상'), '3d': T.s('3D 모델'), 'animation': T.s('애니메이션')};
    final name = label[modality] ?? modality;
    if (prompt.trim().isEmpty) {
      out(T.s('무엇을 {0}(으)로 만들까요? 예: "고양이 {0} 만들어줘"', [name]));
      return;
    }
    // 생성 프롬프트에도 코드·개인정보 가드를 적용한다(미디어 업체는 모두 외부 무료 = 메이저3 아님).
    if (settings.protectProjectCode && CodeGuard.looksLikeProjectCode(prompt)) {
      router.audit('code_blocked_media', modality);
      out(T.s('프로젝트 코드로 보이는 내용은 외부 생성 AI로 보내지 않습니다(코드 보호). 설정에서 끌 수 있어요.'));
      return;
    }
    var safePrompt = prompt;
    final found = PiiGuard.scan(prompt);
    if (found.isNotEmpty) {
      safePrompt = PiiGuard.mask(prompt);
      router.audit('pii_masked_media', modality, found);
      out(T.s('개인정보({0})는 가린 뒤 생성합니다.', [found.map((f) => f.kind).join(', ')]));
    }
    out(T.s('{0} 만드는 중… ("{1}")', [name, safePrompt]));
    final r = await media.generate(modality, safePrompt, onStatus: out);
    if (!r.ok) {
      out(r.text);
      return;
    }
    if (r.kind == 'url') {
      out(T.s('완성! {0}로 만들었어요:\n{1}', [r.provider, r.url]));
    } else if (r.kind == 'bytes') {
      final kb = ((r.bytes?.length ?? 0) / 1024).round();
      out(T.s('완성! {0}로 만들었어요 (약 {1}KB). 결과 화면에서 저장/다운로드할 수 있어요.', [r.provider, kb]));
    } else {
      out(r.text);
    }
  }

  // ───── 키 ─────
  /// 키 발급 링크: 누를 때만 확인, 깨졌으면 새 주소를 찾아 연다.
  Future<void> openKeyPage(Provider p) async {
    final url = await links.resolve(p);
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  /// 임의 URL 열기(키 만료 재발급 바로가기 등).
  Future<void> openUrl(String url) async {
    if (url.isEmpty) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  /// "Qwen 최신버전" 자동 연동: 직접 키로 연결. (로컬 모델 경로는 [AiFrame.localModelsReady]가 켜질 때까지 쉼)
  /// 로컬 모델은 각 PC에 설치해 쓴다(서버 호스팅 아님). 안드로이드는 허브 경유.
  Future<String> connectQwen() async {
    final hasKey = KeyStore.has('qwen');
    var ollamaRunning = false;
    List<String> ollamaModels = const [];
    if (!hasKey && !AiFrame.localModelsReady) {
      return T.s('{0}은 지금 API 키로 연결합니다. 키·모델에서 Qwen 키를 넣은 뒤 다시 눌러 주세요. (로컬 AI 모델은 추후 추가 예정)', [Qwen.label]);
    }
    final localOk = Qwen.localSupportedFor(settings);
    if (!hasKey && localOk) {
      final local = LocalAI(settings);
      final found = await local.detect();
      local.close();
      final oll = found.where((p) => p.id == 'local-ollama').toList();
      if (oll.isNotEmpty) {
        ollamaRunning = true;
        ollamaModels = oll.first.models;
      }
    }
    final plan = Qwen.plan(
        hasDirectKey: hasKey, ollamaRunning: ollamaRunning, ollamaModels: ollamaModels, localSupported: localOk);
    final prov = Qwen.providerFor(plan);
    if (prov != null) {
      await catalog.addProviders([prov]);
      settings.qwenInstalledTag = plan.model ?? settings.qwenInstalledTag;
      await settings.save();
      refresh();
    }
    switch (plan.mode) {
      case QwenMode.direct:
        return T.s('{0}을 직접 API 키로 연결했습니다.', [Qwen.label]);
      case QwenMode.ollama:
        return T.s('{0}을 이 PC의 Ollama로 연결했습니다. 키 없이 바로 쓸 수 있어요.', [Qwen.label]);
      case QwenMode.needPull:
        return T.s('Ollama는 실행 중이지만 Qwen 모델이 없습니다. 터미널에서 `ollama pull {0}` 후 다시 "Qwen 연동"을 눌러 주세요.', [plan.model]);
      case QwenMode.needOllama:
        return T.s('Ollama가 실행 중이 아닙니다. Ollama를 설치·실행하면 "Qwen 최신버전"이 자동 연결됩니다(ollama.com).');
      case QwenMode.unsupported:
        return T.s('휴대폰에서는 로컬 Qwen을 직접 돌릴 수 없어요. PC(허브)와 연결하면 PC의 Qwen을 그대로 쓸 수 있습니다.');
    }
  }

  /// 로컬(Ollama) Qwen을 쓰는 중이고 더 새 태그가 알려졌을 때만 알림(옵트인). 누르지 않으면 기존 버전 유지.
  bool get qwenConnected => catalog.byId('local-qwen') != null || catalog.byId('qwen') != null;
  bool get qwenUpdateAvailable =>
      catalog.byId('local-qwen') != null && Qwen.updateAvailable(settings.qwenInstalledTag, settings.qwenLatestTag);

  /// 테스트 주입점: 모델 내려받기(기본은 `ollama pull <tag>`). 성공하면 true.
  @visibleForTesting
  Future<bool> Function(String tag)? qwenPuller;

  Future<bool> _ollamaPull(String tag) async {
    try {
      final r = await Process.run('ollama', ['pull', tag], runInShell: true);
      return r.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// 사용자가 '업데이트'를 눌렀을 때만: 새 Qwen 모델을 받아 그 모델로 바꾼다. 실패하면 기존 그대로.
  Future<String> updateQwen() async {
    final tag = settings.qwenLatestTag.trim();
    if (!qwenUpdateAvailable) return T.s('이미 최신입니다.');
    if (!await (qwenPuller ?? _ollamaPull)(tag)) {
      return T.s('새 버전을 받지 못했습니다. 기존 버전을 그대로 씁니다. (Ollama 실행 여부와 디스크 공간을 확인해 주세요)');
    }
    final prov = Qwen.providerFor(QwenPlan(QwenMode.ollama, model: tag));
    await catalog.addProviders([prov!]);
    settings.model.remove('local-qwen');
    settings.qwenInstalledTag = tag;
    await settings.save();
    refresh();
    return T.s('{0}을 새 버전으로 바꿨습니다.', [Qwen.label]);
  }

  Future<String> saveKey(Provider p, String key) async {
    await KeyStore.put(p.id, key);
    await catalog.markSeen(p.id);
    notifyListeners();
    if (key.trim().isEmpty) return T.s('{0} 키를 지웠습니다', [p.name]);
    try {
      final r = await router.testKey(p);
      return T.s('{0} 연결 성공: {1}', [p.name, r]);
    } catch (e) {
      return T.s('{0} 키를 저장했지만 확인에 실패했습니다: {1}', [p.name, ErrorLog.redact('$e')]);
    }
  }

  // ───── 프로젝트 ─────
  Future<void> runProject(Project p, String prompt, {void Function(JobEvent)? sink}) async {
    if (cli.running >= settings.maxConcurrentJobs) {
      sink?.call(JobEvent(T.s('동시 실행 한도({0}개)에 걸려 대기합니다', [settings.maxConcurrentJobs]), kind: 'info'));
      while (cli.running >= settings.maxConcurrentJobs) {
        await Future<void>.delayed(const Duration(seconds: 3));
      }
    }
    if (!policy.canRunProjects) {
      // 관리 서버 허가가 없으면 프로젝트 실행(변경)마다 승인을 받는다
      sink?.call(JobEvent(T.s('관리자 승인을 요청했습니다 ({0})', [p.name]), kind: 'info'));
      final ok = await policy.requestAndWait('project_run', '${p.name}: ${prompt.length > 120 ? prompt.substring(0, 120) : prompt}',
          onStatus: (s) => sink?.call(JobEvent(s, kind: 'info')));
      if (!ok) {
        sink?.call(JobEvent(T.s('관리자가 승인하지 않아 실행하지 않았습니다'), kind: 'error'));
        return;
      }
    }
    final log = jobLog.putIfAbsent(p.name, () => []);
    final maxFix = settings.autoRecover ? settings.autoFixAttempts : 0;
    // v1.5.2: 작업마다 따로 떼어 둔 폴더(git worktree)에서 일한다. 새 폴더라 새 대화로 시작한다(긴 대화 다시 읽기 없음).
    final id = 't${DateTime.now().millisecondsSinceEpoch}';
    final wt = settings.useWorktree ? await Worktree.create(p.path, id, cmd: verifyCmd) : null;
    final work = wt == null ? p : (Project(p.name, wt.path, order: p.order));
    if (wt != null) sink?.call(JobEvent(T.s('따로 떼어 둔 작업 폴더에서 진행합니다(합격하면 원래 폴더에 합침)'), kind: 'info'));
    // 무료 먼저, 처음부터 어렵거나 위험한 일은 유료 코딩 AI로(v1.5.1 분류).
    final (frameOrder, _) = frameJobPlan();
    final freeOrder = [...?frameOrder?.where((c) => c.endsWith('@free'))];
    final paidOrder = frameOrder?.where((c) => !c.endsWith('@free')).toList();
    final plan = RoleClassifier.classify(prompt);
    final hard = plan.risky || plan.difficulty >= 3;
    final flow = flows.start(p.name, prompt)
      ..set('classify', FlowState.done, T.s('난이도 {0}{1}', [plan.difficulty, plan.risky ? T.s(' · 위험') : '']));
    notifyListeners();
    final hasFree = freeOrder.isNotEmpty && paidOrder != null && paidOrder.isNotEmpty && maxFix > 0;
    var attempt = 0;
    var curPrompt = prompt;
    var ok = false;
    var escalated = false;
    while (true) {
      final free = Escalation.useFree(attempt: attempt, hasFree: hasFree, hardFromStart: hard);
      if (hasFree && !free && !escalated && attempt > 0) {
        // 무료로 2번 막힘 → 유료로 승격(하루 상한 넘으면 관리자 승인)
        if (!await _allowPaidEscalation(p, sink)) break;
        escalated = true;
        final (stat, _) = wt == null ? ('', '') : await wt.changes(cmd: verifyCmd);
        final lastErr = log.where((e) => e.kind == 'error' || e.kind == 'out').map((e) => e.text).toList();
        curPrompt = Escalation.brief(task: prompt, changed: stat, error: lastErr.skip(lastErr.length > 30 ? lastErr.length - 30 : 0).join('\n'));
        sink?.call(JobEvent(T.s('무료 AI로 {0}번 막혀 유료 코딩 AI로 넘깁니다(짧은 지시서만 보냄)', [Escalation.freeTries]), kind: 'switch'));
      }
      final order = !hasFree ? null : (free ? freeOrder : paidOrder);
      flow
        ..set('assign', FlowState.done, !hasFree ? T.s('프레임 기본') : (free ? T.s('무료') : T.s('유료')))
        ..set('run', FlowState.active)
        ..set('check', FlowState.waiting)
        ..set('review', FlowState.waiting);
      notifyListeners();
      Checkpoint.save(p.path, id, {'task': prompt, 'attempt': attempt, 'stage': 'run', 'free': free, 'worktree': wt?.path});
      var v = await _consumeRun(work, curPrompt, sink, log, order: order);
      flow.set('run', v.kind == 'ok' ? FlowState.done : FlowState.failed, v.kind == 'ok' ? null : v.reason);
      if (v.kind == 'ok' && settings.verifyChecks) v = await _verify(work, wt, prompt, sink, id, flow: flow);
      if (v.kind == 'ok') {
        for (final st in ['check', 'review']) {
          if (flow.state[st] == FlowState.waiting) flow.set(st, FlowState.skipped);
        }
      }
      notifyListeners();
      if (v.kind == 'ok') {
        ok = true;
        break;
      }
      if (!v.retryable) break;
      if (attempt >= maxFix) {
        // 자가수리 상한 초과: 묻지 않고, 멈춘 뒤 '무엇이·왜 막혔는지' 사후 보고.
        if (attempt > 0) {
          sink?.call(JobEvent(
              T.s('자동 복구를 {0}회 시도했지만 계속 "{1}"(으)로 막혀 중단합니다. 원인: {1}', [attempt, v.reason]), kind: 'error'));
          router.auditLog.add({'at': DateTime.now().toIso8601String(), 'provider': p.name, 'action': 'auto_recover_gaveup', 'kinds': v.reason});
        }
        break;
      }
      attempt++;
      sink?.call(JobEvent(T.s('문제 감지({0}: {1}) → 원인 분석 후 접근을 바꿔 자동 재시도 {2}/{3}', [v.kind == 'looped' ? T.s('무한루프') : T.s('반복 실패'), v.reason, attempt, maxFix]), kind: 'info'));
      if (escalated) {
        curPrompt = '$curPrompt\n\n[다시 시도 $attempt/$maxFix] 직전 시도가 "${v.reason}"(으)로 막혔습니다. 원인을 고쳐 다시 검사하세요.';
        continue;
      }
      // 같은 지시를 되풀이하지 않는다: 원인 한 줄을 붙여 지시를 고친다.
      final fix = await _autoDiagnoseFix(p, log, v, rotate: !hasFree);
      curPrompt = '$prompt\n\n[자동 복구 $attempt/$maxFix] 직전 시도가 "${v.reason}"(으)로 막혔습니다. '
          '같은 방식을 반복하지 말고 접근을 바꿔 이어가세요: $fix';
    }
    if (wt != null) {
      if (ok && await wt.mergeBack('ROYALBOSS: ${prompt.length > 60 ? prompt.substring(0, 60) : prompt}', cmd: verifyCmd)) {
        sink?.call(JobEvent(T.s('검사를 통과해 원래 폴더에 합쳤습니다'), kind: 'info'));
      } else if (ok) {
        sink?.call(JobEvent(T.s('원래 폴더와 겹치는 변경이 있어 합치지 못했습니다. 결과는 {0} 에 남겨 두었습니다', [wt.path]), kind: 'error'));
      } else {
        await wt.discard(cmd: verifyCmd); // 실패하면 원래 폴더는 처음 그대로
        sink?.call(JobEvent(T.s('작업이 통과하지 못해 바뀐 내용을 버렸습니다. 원래 폴더는 그대로입니다'), kind: 'info'));
      }
    }
    if (ok || wt != null) Checkpoint.clear(p.path, id);
    await saveLocal();
  }

  /// 테스트 주입점: 프로젝트를 추가할 때 틀 파일을 만들지(기본 켬).
  bool autoProjectTemplates = true;

  /// 테스트 주입점: 검사·git 명령 실행기.
  CmdRunner verifyCmd = runCmd;

  /// 테스트 확인용: 각 시도에서 쓴 AI 순서(null = 프레임 기본).
  @visibleForTesting
  final runOrders = <List<String>?>[];

  /// 검사 4단. 실패하면 다시 시도할 수 있는 실패로 돌려준다.
  Future<_JobVerdict> _verify(Project work, Worktree? wt, String task, void Function(JobEvent)? sink, String id, {TaskFlow? flow}) async {
    final checks = Checks.detect(work.path);
    final res = await Checks.run(work.path, checks,
        cmd: verifyCmd,
        judge: wt == null ? null : () => _judge(task, wt),
        onStage: (s) {
          flow?.set(FlowBoard.stepOfCheck(s), FlowState.active);
          notifyListeners();
          Checkpoint.save(work.path == wt?.path ? wt!.repo : work.path, id, {'task': task, 'stage': s});
        });
    if (flow != null) {
      for (final st in ['check', 'review']) {
        final mine = res.where((r) => FlowBoard.stepOfCheck(r.stage) == st).toList();
        final failed = mine.where((r) => !r.ok).firstOrNull;
        flow.set(st, failed != null ? FlowState.failed : (mine.every((r) => r.skipped) ? FlowState.skipped : FlowState.done), failed?.detail);
      }
    }
    final bad = res.where((r) => !r.ok).toList();
    final done = res.where((r) => !r.skipped).map((r) => r.stage).join(', ');
    if (bad.isEmpty) {
      if (done.isNotEmpty) sink?.call(JobEvent(T.s('검사 통과: {0}', [done]), kind: 'info'));
      return _JobVerdict('ok', '', retryable: false);
    }
    final b = bad.first;
    sink?.call(JobEvent(T.s('검사 실패({0}): {1}', [b.stage, b.detail]), kind: 'error'));
    return _JobVerdict('failed', '${b.stage}: ${b.detail}', retryable: true);
  }

  /// 다른 계열 판정: 무료 쪽(다른 계열) AI가 요청과 바뀐 내용이 맞는지 PASS/FAIL. 판정할 AI가 없으면 null(건너뜀).
  Future<bool?> _judge(String task, Worktree wt) async {
    try {
      final (stat, diff) = await wt.changes(cmd: verifyCmd);
      if (stat.trim().isEmpty) return null;
      final q = 'You are a strict reviewer. Does this change do what the request asks? Answer PASS or FAIL on the first line.\n\n'
          'Request:\n${task.length > 1500 ? task.substring(0, 1500) : task}\n\nChanged files:\n$stat\n\nDiff (partial):\n${diff.length > 6000 ? diff.substring(0, 6000) : diff}';
      final r = await router.chat([ChatMessage('user', q)], strategy: frame.active ? 'frame:light' : 'auto:free');
      final first = r.text.trim().toUpperCase();
      if (first.startsWith('PASS')) return true;
      if (first.startsWith('FAIL')) return false;
      return null;
    } catch (_) {
      return null; // 코드 보호·AI 없음: 판정은 건너뛰고 다른 검사로 판단
    }
  }

  /// 무료→유료 승격 하루 상한. 넘으면 관리자 승인을 받는다.
  Future<bool> _allowPaidEscalation(Project p, void Function(JobEvent)? sink) async {
    final day = DateTime.now().toIso8601String().substring(0, 10);
    final raw = settings.getString('paidEscalations') ?? '';
    var n = raw.startsWith('$day:') ? int.tryParse(raw.substring(11)) ?? 0 : 0;
    if (settings.paidEscalationsPerDay > 0 && n >= settings.paidEscalationsPerDay) {
      sink?.call(JobEvent(T.s('오늘 유료 승격 상한({0}번)에 닿아 관리자 승인을 요청했습니다', [settings.paidEscalationsPerDay]), kind: 'info'));
      var approved = false;
      try {
        approved = await policy.requestAndWait('paid_escalation', p.name, onStatus: (s) => sink?.call(JobEvent(s, kind: 'info')));
      } catch (e) {
        sink?.call(JobEvent(ErrorLog.redact('$e'), kind: 'info')); // 관리 서버 없음 → 승인 못 받음
      }
      if (!approved) {
        sink?.call(JobEvent(T.s('유료 승격이 승인되지 않아 멈췄습니다'), kind: 'error'));
        return false;
      }
    }
    n++;
    await settings.setString('paidEscalations', '$day:$n');
    return true;
  }

  /// 테스트·확장용 주입점: 한 번의 프로젝트 실행 스트림(기본은 CLI 실행).
  Stream<JobEvent> Function(Project p, String prompt)? projectRunner;
  Stream<JobEvent> _runOnceStream(Project p, String prompt, {List<String>? order}) {
    runOrders.add(order);
    return (projectRunner ??
        (pp, s) {
          final (frameOrder, env) = frameJobPlan();
          return cli.run(pp, s, permission: settings.permissionMode, switchAt: settings.switchAtPercent, order: order ?? frameOrder, env: env);
        })(p, prompt);
  }

  /// 한 번 실행하며 무한루프·반복실패를 감지한다. done으로 끝나면 ok, 에러로 끝나면 failed,
  /// 같은 출력이 계속 반복되거나 이벤트가 폭주하면 looped(둘 다 자동 복구 대상).
  Future<_JobVerdict> _consumeRun(Project p, String prompt, void Function(JobEvent)? sink, List<JobEvent> log, {List<String>? order}) async {
    String? lastLine;
    var repeat = 0;
    var n = 0;
    var sawDone = false;
    var sawError = false;
    var errText = '';
    var looped = false;
    await for (final e in _runOnceStream(p, prompt, order: order)) {
      log.add(e);
      if (log.length > 2000) log.removeAt(0);
      sink?.call(e);
      notifyListeners();
      n++;
      if (e.kind == 'done') sawDone = true;
      if (e.kind == 'error') {
        sawError = true;
        errText = e.text;
      }
      if (e.kind == 'out') {
        if (e.text == lastLine) {
          repeat++;
        } else {
          repeat = 0;
          lastLine = e.text;
        }
        if (settings.loopRepeatLimit > 0 && repeat + 1 >= settings.loopRepeatLimit) {
          looped = true;
          break; // 스트림 구독 취소 = 작업 중단
        }
      }
      if (settings.maxJobEvents > 0 && n >= settings.maxJobEvents) {
        looped = true;
        break;
      }
    }
    if (looped) return _JobVerdict('looped', T.s('같은 출력/동작이 반복됨(진척 없음)'), retryable: true);
    if (sawError && !sawDone) {
      // 사용자가 직접 멈췄거나 보안 중단이면 자동 재시도하지 않는다.
      // 문구는 언어에 따라 달라지므로, 지금 언어의 같은 문구와 비교한다.
      final nonRetry = errText.contains(T.s('사용자가 작업을 멈췄습니다')) || errText.contains(T.s('보안: 디버거가 감지되어 실행을 멈췄습니다.'));
      return _JobVerdict('failed', errText, retryable: !nonRetry);
    }
    return _JobVerdict('ok', '', retryable: false);
  }

  /// 묻지 않고 스스로: 접근을 바꾼다(다음 AI가 먼저 오게 순서 회전) + 가능하면 원인 한 줄 분석.
  Future<String> _autoDiagnoseFix(Project p, List<JobEvent> log, _JobVerdict v, {bool rotate = true}) async {
    if (rotate && p.order.length > 1) p.order.add(p.order.removeAt(0)); // 다른 AI로 바꿔 접근 전환
    var note = T.s('다른 AI({0})로 바꾸고, 막혔던 단계를 건너뛰거나 더 작게 쪼개 진행합니다.', [p.order.first]);
    try {
      final recent = log.where((e) => e.kind == 'out' || e.kind == 'error').map((e) => e.text).toList();
      final tail = recent.skip(recent.length > 20 ? recent.length - 20 : 0).join('\n');
      final q = '다음은 막힌 작업 로그입니다. 원인과 "다음에 바꿀 접근"만 한국어 한 줄로 답하세요:\n$tail';
      final r = await router.chat([ChatMessage('user', q)], strategy: settings.getString('chatStrategy') ?? 'auto');
      final first = r.text.trim().split('\n').firstWhere((l) => l.trim().isNotEmpty, orElse: () => '');
      if (first.isNotEmpty) note = first.trim();
    } catch (_) {
      // AI를 못 쓰면 휴리스틱(순서 회전)만으로 재시도.
    }
    return note;
  }

  /// [templates]가 false면 틀 파일을 만들지 않는다(가져온 프로젝트 연결은 화면에서 먼저 묻는다).
  Project addProject(String path, {bool templates = true}) {
    final norm = path.replaceAll(RegExp(r'[\\/]+$'), '');
    for (final p in projects) {
      if (p.path.toLowerCase() == norm.toLowerCase()) return p;
    }
    final name = norm.split(RegExp(r'[\\/]')).last;
    final order = [
      for (final t in cliTools)
        if (cli.installed[t.id] ?? false) t.id,
    ];
    final p = Project(name, norm, order: order.isEmpty ? ['claude', 'gemini', 'codex'] : order);
    projects.add(p);
    // v1.5.4: 프로젝트 틀(GDD·TASKS·DECISIONS·BUGS·CHANGELOG·CLAUDE.md) — 없는 것만 만든다
    if (isHub && autoProjectTemplates && templates) {
      final made = ProjectTemplates.ensure(norm, name);
      if (made.isNotEmpty) say(T.s('프로젝트 틀을 만들었습니다: {0}', [made.join(', ')]));
    }
    saveLocal();
    notifyListeners();
    return p;
  }

  void removeProject(Project p) {
    projects.remove(p);
    saveLocal();
    notifyListeners();
  }

  // ───── 앱이 Claude를 제어 (리버스 커맨드) ─────
  // ROYALBOSS 앱 → Claude Code/Gemini/Codex 프로젝트: 가져오기 → 명령·실행·중지·상태.
  // 채팅·버튼·프로젝트 메뉴·원격(관리자)에서 모두 이 하나의 표면을 쓴다.

  /// 프로젝트 가져오기(폴더 import). 이미 있으면 그 프로젝트를 돌려준다.
  Project importProject(String path, {bool templates = true}) => addProject(path, templates: templates);

  Project? projectByName(String name) {
    final n = name.trim().toLowerCase();
    for (final p in projects) {
      if (p.name.toLowerCase() == n) return p;
    }
    return null;
  }

  /// 한 프로젝트의 상태(활성 CLI·실행 여부·최근 출력).
  Map<String, dynamic> projectStatus(Project p) {
    final log = jobLog[p.name] ?? const <JobEvent>[];
    final last = log.isEmpty ? null : log.last;
    return {
      'name': p.name,
      'path': p.path,
      'activeCli': p.activeCli,
      'order': p.order,
      'running': p.activeCli != null && cli.running > 0,
      'lastKind': last?.kind,
      'lastLine': last?.text,
      'logLines': log.length,
    };
  }

  /// 전체 제어 상태 요약.
  Map<String, dynamic> controlStatus() => {
        'projects': [for (final p in projects) projectStatus(p)],
        'runningJobs': cli.running,
        'locked': locked,
        'isHub': isHub,
      };

  /// 앱→Claude 리버스 커맨드 진입점. action: import|command|run|stop|status|list|remove.
  /// 휴대폰(비허브)에서는 실행 계열은 허브로 넘겨야 하므로 거절 사유를 돌려준다.
  Future<Map<String, dynamic>> controlProject(String action,
      {String? path, String? name, String? prompt, void Function(JobEvent)? sink}) async {
    final a = action.trim().toLowerCase();
    switch (a) {
      case 'import':
        if ((path ?? '').trim().isEmpty) return {'ok': false, 'error': T.s('경로가 필요합니다')};
        final p = importProject(path!.trim());
        return {'ok': true, 'action': 'import', 'project': projectStatus(p)};
      case 'list':
        return {'ok': true, 'action': 'list', ...controlStatus()};
      case 'status':
        if ((name ?? '').trim().isEmpty) return {'ok': true, 'action': 'status', ...controlStatus()};
        final p = projectByName(name!);
        if (p == null) return {'ok': false, 'error': T.s('프로젝트를 찾을 수 없습니다: {0}', [name])};
        return {'ok': true, 'action': 'status', 'project': projectStatus(p)};
      case 'stop':
        final n = cli.stopAll();
        notifyListeners();
        return {'ok': true, 'action': 'stop', 'stopped': n};
      case 'remove':
        final p = projectByName(name ?? '');
        if (p == null) return {'ok': false, 'error': T.s('프로젝트를 찾을 수 없습니다: {0}', [name])};
        removeProject(p);
        return {'ok': true, 'action': 'remove', 'name': p.name};
      case 'run':
      case 'command':
        if (!isHub) return {'ok': false, 'error': T.s('실행은 PC(허브)에서 합니다. 허브에 연결하면 여기서 보낸 명령이 PC에서 실행됩니다')};
        final p = projectByName(name ?? '');
        if (p == null) return {'ok': false, 'error': T.s('프로젝트를 찾을 수 없습니다: {0}', [name])};
        if ((prompt ?? '').trim().isEmpty) return {'ok': false, 'error': T.s('명령 내용이 필요합니다')};
        await runProject(p, prompt!.trim(), sink: sink);
        return {'ok': true, 'action': 'command', 'project': projectStatus(p)};
    }
    return {'ok': false, 'error': T.s('모르는 동작: {0}', [action])};
  }

  // ───── 기능 개선 요청 ─────
  /// 보내는 중(오프라인 대기) + 관리 서버가 돌려준 내 요청(상태·답변).
  List<Map<String, dynamic>> get feedbackPending =>
      (jsonDecode(settings.getString('feedback.pending') ?? '[]') as List).cast<Map>().map((m) => m.cast<String, dynamic>()).toList();
  List<Map<String, dynamic>> get feedbackServer =>
      (jsonDecode(settings.getString('feedback.server') ?? '[]') as List).cast<Map>().map((m) => m.cast<String, dynamic>()).toList();

  /// 보내기 전에 가드레일로 분류한다(수칙 4-3). 편의성 개선안만 허용.
  FeedbackGuardResult checkFeedback(String text) => FeedbackGuard.check(text);

  Future<String> sendFeedback(String text) async {
    final t = text.trim();
    if (t.isEmpty) return T.s('내용을 적어 주세요');
    final g = FeedbackGuard.check(t);
    if (!g.allowed) return g.reason; // 저장하지 않고 사유만 안내.
    await settings.setString('feedback.pending', jsonEncode([
      ...feedbackPending,
      {'text': t, 'created': DateTime.now().toIso8601String(), 'category': g.category}
    ]));
    notifyListeners();
    if (!policy.connected) return T.s('저장했습니다. 관리 서버에 연결되면 자동으로 보냅니다');
    await heartbeat?.flushFeedback();
    await heartbeat?.beat();
    notifyListeners();
    return feedbackPending.isEmpty ? T.s('관리자에게 보냈습니다') : T.s('저장했습니다. 연결되면 자동으로 보냅니다');
  }

  /// 새 빌드가 개선 요청을 반영하면 목록을 비운다(수칙 4-3: "빌드 후 목록은 모두 사라짐").
  /// appliedInVersion 보다 이전(또는 같은 버전) 요청을 지운다. 버전 비교 불가 시 전체 비움.
  Future<int> clearAppliedFeedback(String appliedInVersion) async {
    final before = feedbackPending.length + feedbackServer.length;
    await settings.setString('feedback.pending', '[]');
    await settings.setString('feedback.server', '[]');
    await settings.setString('feedback.appliedVersion', appliedInVersion);
    notifyListeners();
    return before;
  }

  // ───── 원격 명령 (관리 서버 → 이 기기) ─────
  Map<String, dynamic> _status() => {
        'version': appVersion,
        'build': appBuild,
        'frame': frame.label,
        'current': router.current?.name,
        'running': cli.running,
        'locked': locked,
      };

  /// 테스트용: start()를 돌리지 않고(타이머 없이) 실제와 같은 보고기를 만든다.
  @visibleForTesting
  Heartbeat heartbeatForTest() => Heartbeat(settings, policy, catalog, onCommand: _remoteCommand, status: _status);

  @visibleForTesting
  Future<String> remoteCommandForTest(String cmd, Map<String, dynamic> args) => _remoteCommand(cmd, args);

  Future<String> _remoteCommand(String cmd, Map<String, dynamic> args) async {
    switch (cmd) {
      case 'stop_jobs':
        return '작업 ${cli.stopAll()}개 중지';
      case 'project': // 앱→Claude 리버스 커맨드(가져오기/명령/실행/중지/상태)
        final r = await controlProject('${args['action'] ?? 'status'}',
            path: args['path'] as String?, name: args['name'] as String?, prompt: args['prompt'] as String?);
        return jsonEncode(r);
      case 'restart_app':
        if (isHub && Platform.isWindows) {
          await Process.start(Platform.resolvedExecutable, [], mode: ProcessStartMode.detached);
          Timer(const Duration(seconds: 1), () => exit(0));
          return '다시 시작합니다';
        }
        return '이 기기에서는 다시 시작을 지원하지 않습니다';
      case 'lock':
        locked = true;
        cli.stopAll();
        notifyListeners();
        return '잠금';
      case 'unlock':
        locked = false;
        notifyListeners();
        return T.s('잠금 해제');
      case 'sync':
        await policy.sync();
        notifyListeners();
        return '권한 동기화: ${policy.status}';
      case 'set':
        return applyRemoteSettings(args);
      case 'message':
        notice = '관리자: ${args['text']}';
        notifyListeners();
        return '표시함';
      case 'start_update':
        return updates.install(onStatus: (s) {
          notice = s;
          notifyListeners();
        });
    }
    throw StateError(T.s('모르는 명령 {0}', [cmd]));
  }

  /// 원격으로 바꿀 수 있는 설정만 허용 (개인정보 허용 목록은 여기로 못 바꿈 → 권한으로만).
  Future<String> applyRemoteSettings(Map<String, dynamic> a) async {
    const allowed = {'switchAtPercent', 'cpuLimitPercent', 'memLimitGb', 'maxConcurrentJobs', 'efficiencyMode', 'theme', 'lang', 'fontScale', 'cooldownSec'};
    final cur = settings.toJson();
    final changed = <String>[];
    for (final e in a.entries) {
      if (allowed.contains(e.key)) {
        cur[e.key] = e.value;
        changed.add(e.key);
      }
    }
    await settings.replaceFrom(cur);
    JobLimits.instance.configure(cpuPercent: settings.cpuLimitPercent, memGb: settings.memLimitGb);
    notifyListeners();
    return changed.isEmpty ? '바꿀 수 있는 설정이 없음' : '적용: ${changed.join(', ')}';
  }
}

/// "업데이트 검색" 버튼/명령: 최대 10분간 더 나은 무료 업체·조건을 찾아, 찾으면 바로 설치한다.
/// 허브/Admin 연결 시엔 관리자 스카우트(승인된 것만), 단독 사용 시엔 카탈로그 소스 갱신으로 찾는다.
class UpdateSearch extends ChangeNotifier {
  UpdateSearch(this.app);
  final AppState app;

  bool running = false;
  DateTime? startedAt;
  DateTime? endsAt;
  String status = '';
  final List<Provider> found = [];

  /// 테스트·확장 주입점: 찾은 업체 목록을 돌려준다. 기본은 카탈로그 소스 갱신.
  Future<List<Provider>> Function()? finder;

  Duration get remaining {
    if (!running || endsAt == null) return Duration.zero;
    final r = endsAt!.difference(DateTime.now());
    return r.isNegative ? Duration.zero : r;
  }

  Future<void> start({Duration budget = const Duration(minutes: 10)}) async {
    if (running) return;
    running = true;
    startedAt = DateTime.now();
    endsAt = startedAt!.add(budget);
    found.clear();
    status = T.s('더 나은 무료 업체·조건을 찾는 중… (최대 {0}분)', [budget.inMinutes]);
    notifyListeners();
    try {
      final before = app.catalog.providers.map((p) => p.id).toSet();
      final result = await (finder ?? _defaultFinder)().timeout(budget, onTimeout: () => <Provider>[]);
      final fresh = result.where((p) => !before.contains(p.id)).toList();
      if (fresh.isNotEmpty) {
        // '키 미등록' 탭에 새 업체 배지로 뜨도록 newIds에 등록(load()가 isNew를 세팅).
        final ni = (app.settings.getString('catalog.newIds') ?? '').split('\n').where((s) => s.isNotEmpty).toSet()
          ..addAll(fresh.map((p) => p.id));
        await app.settings.setString('catalog.newIds', ni.join('\n'));
        await app.catalog.addProviders(fresh); // 바로 설치(연결)
        found.addAll(fresh);
        status = T.s('새 업체 {0}곳을 찾아 설치했습니다: {1}', [fresh.length, fresh.map((p) => p.name).join(', ')]);
      } else {
        status = T.s('지금은 더 나은 새 업체가 없었습니다. 목록은 최신 상태예요.');
      }
    } catch (e) {
      status = T.s('검색 중 문제가 있었습니다: {0}', [ErrorLog.redact('$e')]);
    } finally {
      running = false;
      endsAt = DateTime.now();
      notifyListeners();
    }
  }

  void cancel() {
    if (!running) return;
    running = false;
    endsAt = DateTime.now();
    status = T.s('검색을 취소했습니다.');
    notifyListeners();
  }

  Future<List<Provider>> _defaultFinder() async {
    // 단독: 매일 갱신되는 무료 API 목록(카탈로그 소스)을 지금 다시 받아 신규 업체 반영.
    // (허브/Admin 연결 시엔 관리자 스카우트가 승인한 업체가 heartbeat로 들어온다.)
    await app.catalog.refresh();
    return app.catalog.providers.toList();
  }
}

/// 한 번의 작업 실행 판정. kind: ok | failed | looped. retryable이면 자가복구 대상.
class _JobVerdict {
  _JobVerdict(this.kind, this.reason, {required this.retryable});
  final String kind;
  final String reason;
  final bool retryable;
}
