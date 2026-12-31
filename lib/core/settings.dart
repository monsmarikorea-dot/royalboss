import 'frame_menus.dart';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'i18n.dart';

/// 모든 설정. 바꿀 때마다 저장하고, 직전 정상본을 백업해 깨지면 자동 복구한다.
class Settings extends ChangeNotifier {
  Settings._(this._p);
  final SharedPreferences _p;

  static Future<Settings> load() async {
    final p = await SharedPreferences.getInstance();
    final s = Settings._(p);
    s._read();
    return s;
  }

  // 화면
  String lang = 'ko';
  int theme = 0;
  double fontScale = 1.0; // 0.85 ~ 1.45
  int background = 0;

  // 자동 전환
  int switchAtPercent = 90;
  Map<String, int> priority = {}; // 업체 id → 순서 (작을수록 먼저)
  Map<String, bool> enabled = {}; // 업체 id → 켜짐
  Map<String, int> dailyTokenBudget = {}; // 업체 id → 하루 토큰 예산 (0 = 제한 없음)
  Map<String, String> model = {}; // 업체 id → 사용할 모델
  Map<String, int> monthlyTokenBudget = {}; // 업체 id → 한 달 토큰 예산 (0 = 제한 없음)
  // 하드 상한: 전환이 아니라 "중지". 비용 폭주/도난키 거액 청구 방지 (경쟁앱 최대 불만).
  Map<String, int> dailyTokenHardCap = {}; // 업체 id → 하루 토큰 하드 상한 (0 = 없음)
  Map<String, int> monthlyTokenHardCap = {}; // 업체 id → 월 토큰 하드 상한 (0 = 없음)
  // 폭주/루프 가드: 한 작업이 무한 호출로 과금 폭주하는 것 방지.
  int maxRequestsPerSession = 0; // 0 = 제한 없음
  int maxRequestsPerMinute = 0; // 전체 분당 호출 상한, 0 = 제한 없음
  Map<String, int> rpmLimit = {}; // 업체 id → 분당 요청 수 상한 (0 = 업체가 알려준 값만)
  Map<String, List<String>> profiles = {}; // 이름 → 업체 순서 (auto:이름 으로 사용)
  int cooldownSec = 300;
  bool returnToPreferred = true;
  // 메인 채팅에서 쓸 AI: 사용자가 고르면 그 업체를 맨 앞에 쓴다('' = 능력/우선순위 자동).
  // 전환 모드: auto=토큰부족·장애 시 자동으로 다음 best AI로 넘김(기본), manual=고른 AI를 고정 선호.
  // (manual에서도 그 AI가 멈추면 작업이 안 끊기게 폴백은 유지 — 사용자 요구 '장애없이 진행'.)
  String selectedProvider = '';
  String switchMode = 'auto';
  int requestTimeoutSec = 90; // 한 번의 API 호출 제한 시간. 짧게 잡아야 폴백이 빠름(경쟁앱 "폴백 30초+" 불만 대응)
  int maxFallbackHops = 6; // 한 요청에서 실제로 시도할 업체 수 상한(죽은 업체 긴 사슬로 지연 폭주 방지). 0 = 무제한
  int maxOutputTokens = 0; // 요청당 출력 토큰 상한(0=없음). 한 호출이 과도하게 길어 비용 폭주하는 것 방지.
  // 작업 자가복구: 프로젝트 작업이 무한루프·반복실패에 걸리면 원인을 스스로 분석하고 접근을 바꿔 다시 진행.
  bool autoRecover = true; // 기본 켬. 끄면 실패해도 자동 재시도하지 않음.
  bool verifyChecks = true; // v1.5.2 작업 뒤 검사 4단(문법·테스트·판정·실행)
  bool useWorktree = true; // v1.5.2 작업마다 따로 떼어 둔 폴더(git worktree)에서 일하고 합격하면 합침
  int paidEscalationsPerDay = 10; // v1.5.2 무료→유료 승격 하루 상한. 넘으면 관리자 승인
  int autoFixAttempts = 3; // 자가수리(접근 바꿔 재시도) 최대 횟수. 넘기면 멈추고 사후 보고.
  int loopRepeatLimit = 6; // 같은 출력이 이만큼 연속 반복되면 무한루프로 보고 중단·복구. 0=끔.
  int maxJobEvents = 800; // 한 번의 작업에서 이벤트가 이 수를 넘으면 진척 없는 폭주로 보고 중단·복구. 0=끔.
  // FreeLLMAPI 강제 규칙: 이 보조 작업 종류들은 **무조건 무료 API 티어**로 돈다(프리미엄 토큰 절약).
  // 모든 프로젝트에 예외 없이 적용. 사용자 메인 대화·핵심 코딩은 해당 없음(프리미엄 가능).
  Set<String> forceFreeFor = {'backup', 'test', 'research', 'meeting', 'review', 'talk', 'music'};

  // 서킷 브레이커: 한 업체가 연속으로 실패하면 재시도 폭주를 막기 위해 잠시 완전히 비켜둔다.
  int circuitFailThreshold = 4; // 연속 실패 n회면 일시 차단
  int circuitOpenSec = 600; // 일시 차단 유지 시간(초)

  // 개인정보·코드 보호
  bool blockPii = true; // 개인정보 차단 켜짐: 로컬·관리자승인 업체 외에는 전부 가림. 끄면 메이저3(Claude·ChatGPT·Gemini)만 허용.
  bool protectProjectCode = true; // 프로젝트 코드·개발방식을 외부(클라우드) AI로 안 보냄. 로컬·관리자승인 업체만 허용.

  // 해외/글로벌
  String dataRegion = 'any'; // 데이터 레지던시: 'any'면 제한 없음. 'kr'/'eu'/'us'/'jp'/'cn' 이면 그 지역(+global) 업체만 사용.
  int tzOffsetMinutes = DateTime.now().timeZoneOffset.inMinutes; // 예산 '하루/한 달' 경계를 사용자 지역 자정에 맞춤(기본=기기 시간대).

  // 프로젝트·자원 (윈도우)
  int cpuLimitPercent = 50; // 0 = 끄기
  int memLimitGb = 0; // 0 = 끄기
  int maxConcurrentJobs = 2;
  bool efficiencyMode = true;
  String permissionMode = 'acceptEdits';
  List<String> projectRoots = [];

  // 연결
  bool allowLan = false;
  String hubUrl = ''; // 안드로이드: 허브 주소
  String hubToken = '';
  String adminUrl = ''; // 관리 서버 주소
  String account = '';
  String accountToken = '';
  // 관리 서버 자동 찾기 (IP가 바뀌어도 재연결)
  String adminServerId = ''; // 처음 연결한 관리 서버의 고유 ID (가짜 서버 차단용)
  String adminKey = ''; // 관리 서버 확인용 공유 키 (HMAC)
  List<String> adminKnownUrls = []; // 최근에 성공한 주소들
  String adminRendezvous = ''; // 관리 서버가 현재 공개 주소를 올려두는 고정 위치 (선택)
  String hubServerId = '';
  // 관리자 PC 신원 검증(안티-스푸핑): 조직 루트 공개키를 핀닝해 둔다.
  // 가짜 관리자 PC가 보내는 업데이트·명령을 서명 검증으로 막는다. 원격으로는 못 바꾼다.
  String adminRootKey = ''; // 핀닝된 루트 공개키 (base64url). 비면 아직 신뢰 기준점 없음.
  List<String> adminRevoked = []; // 폐기된 관리자 PC(adminId) 목록

  // 그룹 가입(구글 로그인). 허브/서버가 그룹을 운영하면 '허용'되기 전엔 채팅 잠금.
  String googleEmail = ''; // 로그인한 구글 계정(신원)
  String groupNameWanted = ''; // 이용 신청한 그룹 이름
  String memberStatus = ''; // ''|none|pending|allowed|blocked (서버가 알려줌)
  String groupId = ''; // 허용된 그룹 ID — IP/PC 변경에도 이 그룹 서버로 자동 재접속·업데이트 타깃
  bool groupGateEnabled = false; // 이 서버가 그룹 인증을 요구하는가(연결 시 서버가 알려줌)

  // API 키 만료 관리 — 업체ID→만료일(ISO-8601). 키 값 자체는 보안저장소에만, 날짜는 비밀 아님.
  Map<String, String> keyExpiry = {};

  // Qwen 최신버전 — 설치된 모델 태그 / 최신으로 알려진 태그(옵트인 업데이트 알림용).
  String memberKey = ''; // 가입 때 서버가 준 상태 확인용 키(구글 재로그인 없이 폴링)
  String deviceId = ''; // 이 기기의 고정 ID(구글 없이 신청할 때 신원). 처음 신청 때 한 번 생성
  bool googleRequired = false; // 서버가 구글 로그인을 요구하는가(서버가 알려줌)
  String authVia = ''; // 접속 토큰을 받은 경로: ''(비밀번호 계정) | google(그룹 허용)
  String qwenInstalledTag = '';
  String qwenLatestTag = '';

  // 업데이트
  String updateSource = r'D:\TEMP\APP\version.json';

  // 안정성
  bool autoRestart = true;
  bool selfCheck = true;

  // 추론(생각) 강도: off=업체 기본값, low/medium/high/max.
  // 켜면 추론형 모델에 맞는 파라미터를 업체별로 넣는다
  // (Anthropic thinking.effort, OpenAI reasoning_effort). 기본은 off(안전).
  String thinkingEffort = 'off';

  // 구조화 출력(JSON) 모드: 켜면 OpenAI 계열에 response_format=json_object를 넣는다.
  // 기본 off(안전). 호출자가 extra로 직접 지정하면 그 값이 우선.
  bool jsonMode = false;

  // 오프라인/로컬 AI (LM Studio·llama.cpp 등) 자동 연결.
  // 로컬 모델은 PC(허브)에서만 돌리므로 안드로이드에서는 기본 꺼짐.
  // (폰 사양상 로컬 구동 불가 — 플래그 하나로만 뒤집음.)
  bool localAiOnAndroid = false;

  // v1.5.3 로컬 AI 센터
  bool localWithApp = true; // ROYALBOSS를 켜면 로컬 AI도 켜고, 끄면 함께 끈다
  int localMaxRamPercent = 60; // 로컬 AI가 쓸 시스템 메모리 최대(전체 대비 %)
  int localMaxVramPercent = 90; // 로컬 AI가 쓸 그래픽 메모리 최대(%)
  List<String> localPriority = []; // 메모리를 먼저 받을 순서(모델 태그). 비면 요약 모델 하나만
  // v1.5.8 최상위 지휘: ''=로컬 AI가 총괄, 'openclaw'=OpenClaw가 맨 위에서 지휘
  String commander = '';
  int openclawPort = 18789;
  bool openclawBrainLocal = false; // OpenClaw 두뇌가 PC 안 모델일 때만 개인정보·코드를 넘긴다
  String summaryModel = ''; // 요약 저장·정리·사용 모델(''= 자동: 설치된 추천 모델). 바꿔도 기존 요약·채팅 유지

  // 개인정보: 관리 서버가 허용한 업체 id 목록 (서버 승인으로만 바뀜)
  List<String> piiAllowed = [];

  /// 관리자가 이 계정에 정해 준 프레임별 열린 메뉴(오프라인에서도 유지). 비어 있으면 전부 열림.
  Map<String, List<String>> frameMenus = {};

  // ───── AI 프레임 (상단 프레임 바) ─────
  // 슬롯1(메인): ''(미선택=기존 자동 라우팅) | claude | gemini | openai | free
  String frameMain = '';
  // 슬롯2(동반 Free AI): '' | freellmapi | direct(Free API 켰을 때만)
  String frameCompanion = '';
  // FreeLLMAPI 서버 주소(데스크톱 앱 31415, 서버/도커 3001). 통합 키는 보안저장소('freellmapi').
  String freeLlmApiUrl = 'http://127.0.0.1:31415';
  // Free API(내장 키·모델 직결). 기본 꺼짐. FreeLLMapi를 비활성화해야 켤 수 있다.
  bool freeApiEnabled = false;

  bool get freeLlmApiEnabled => enabled['freellmapi'] ?? true;
  set freeLlmApiEnabled(bool v) => enabled['freellmapi'] = v;

  int crashCount = 0;

  Map<String, dynamic> toJson() => {
        'lang': lang, 'theme': theme, 'fontScale': fontScale, 'background': background,
        'switchAtPercent': switchAtPercent, 'priority': priority, 'enabled': enabled,
        'dailyTokenBudget': dailyTokenBudget, 'model': model, 'monthlyTokenBudget': monthlyTokenBudget,
        'dailyTokenHardCap': dailyTokenHardCap, 'monthlyTokenHardCap': monthlyTokenHardCap,
        'maxRequestsPerSession': maxRequestsPerSession, 'maxRequestsPerMinute': maxRequestsPerMinute,
        'rpmLimit': rpmLimit, 'profiles': profiles, 'cooldownSec': cooldownSec,
        'requestTimeoutSec': requestTimeoutSec, 'maxFallbackHops': maxFallbackHops,
        'autoRecover': autoRecover, 'autoFixAttempts': autoFixAttempts,
        'verifyChecks': verifyChecks, 'useWorktree': useWorktree, 'paidEscalationsPerDay': paidEscalationsPerDay,
        'loopRepeatLimit': loopRepeatLimit, 'maxJobEvents': maxJobEvents,
        'forceFreeFor': forceFreeFor.toList(),
        'maxOutputTokens': maxOutputTokens, 'circuitFailThreshold': circuitFailThreshold, 'circuitOpenSec': circuitOpenSec,
        'dataRegion': dataRegion, 'tzOffsetMinutes': tzOffsetMinutes,
        'blockPii': blockPii, 'protectProjectCode': protectProjectCode,
        'returnToPreferred': returnToPreferred, 'selectedProvider': selectedProvider, 'switchMode': switchMode, 'cpuLimitPercent': cpuLimitPercent,
        'memLimitGb': memLimitGb, 'maxConcurrentJobs': maxConcurrentJobs,
        'efficiencyMode': efficiencyMode, 'permissionMode': permissionMode,
        'projectRoots': projectRoots, 'allowLan': allowLan, 'hubUrl': hubUrl,
        'hubToken': hubToken, 'adminUrl': adminUrl, 'account': account,
        'accountToken': accountToken, 'adminServerId': adminServerId, 'adminKey': adminKey,
        'adminKnownUrls': adminKnownUrls, 'adminRendezvous': adminRendezvous, 'hubServerId': hubServerId,
        'adminRootKey': adminRootKey, 'adminRevoked': adminRevoked,
        'googleEmail': googleEmail, 'groupNameWanted': groupNameWanted,
        'memberStatus': memberStatus, 'groupGateEnabled': groupGateEnabled, 'groupId': groupId,
        'keyExpiry': keyExpiry, 'authVia': authVia, 'deviceId': deviceId, 'googleRequired': googleRequired, 'memberKey': memberKey, 'qwenInstalledTag': qwenInstalledTag, 'qwenLatestTag': qwenLatestTag,
        'updateSource': updateSource,
        'autoRestart': autoRestart, 'selfCheck': selfCheck, 'piiAllowed': piiAllowed, 'frameMenus': frameMenus,
        'localAiOnAndroid': localAiOnAndroid, 'thinkingEffort': thinkingEffort, 'jsonMode': jsonMode,
        'frameMain': frameMain, 'frameCompanion': frameCompanion, 'freeLlmApiUrl': freeLlmApiUrl,
        'freeApiEnabled': freeApiEnabled,
        'localWithApp': localWithApp, 'localMaxRamPercent': localMaxRamPercent, 'localMaxVramPercent': localMaxVramPercent,
        'localPriority': localPriority, 'summaryModel': summaryModel,
        'commander': commander, 'openclawPort': openclawPort, 'openclawBrainLocal': openclawBrainLocal,
      };

  void _apply(Map<String, dynamic> j) {
    lang = j['lang'] as String? ?? lang;
    theme = j['theme'] as int? ?? theme;
    fontScale = (j['fontScale'] as num?)?.toDouble() ?? fontScale;
    background = j['background'] as int? ?? background;
    switchAtPercent = j['switchAtPercent'] as int? ?? switchAtPercent;
    priority = (j['priority'] as Map?)?.cast<String, int>() ?? priority;
    enabled = (j['enabled'] as Map?)?.cast<String, bool>() ?? enabled;
    dailyTokenBudget = (j['dailyTokenBudget'] as Map?)?.cast<String, int>() ?? dailyTokenBudget;
    model = (j['model'] as Map?)?.cast<String, String>() ?? model;
    monthlyTokenBudget = (j['monthlyTokenBudget'] as Map?)?.cast<String, int>() ?? monthlyTokenBudget;
    dailyTokenHardCap = (j['dailyTokenHardCap'] as Map?)?.cast<String, int>() ?? dailyTokenHardCap;
    monthlyTokenHardCap = (j['monthlyTokenHardCap'] as Map?)?.cast<String, int>() ?? monthlyTokenHardCap;
    maxRequestsPerSession = j['maxRequestsPerSession'] as int? ?? maxRequestsPerSession;
    maxRequestsPerMinute = j['maxRequestsPerMinute'] as int? ?? maxRequestsPerMinute;
    rpmLimit = (j['rpmLimit'] as Map?)?.cast<String, int>() ?? rpmLimit;
    profiles = (j['profiles'] as Map?)?.map((k, v) => MapEntry('$k', (v as List).cast<String>())) ?? profiles;
    cooldownSec = j['cooldownSec'] as int? ?? cooldownSec;
    requestTimeoutSec = j['requestTimeoutSec'] as int? ?? requestTimeoutSec;
    maxFallbackHops = j['maxFallbackHops'] as int? ?? maxFallbackHops;
    autoRecover = j['autoRecover'] as bool? ?? autoRecover;
    verifyChecks = j['verifyChecks'] as bool? ?? verifyChecks;
    useWorktree = j['useWorktree'] as bool? ?? useWorktree;
    paidEscalationsPerDay = j['paidEscalationsPerDay'] as int? ?? paidEscalationsPerDay;
    autoFixAttempts = j['autoFixAttempts'] as int? ?? autoFixAttempts;
    loopRepeatLimit = j['loopRepeatLimit'] as int? ?? loopRepeatLimit;
    maxJobEvents = j['maxJobEvents'] as int? ?? maxJobEvents;
    if (j['forceFreeFor'] is List) forceFreeFor = (j['forceFreeFor'] as List).map((e) => '$e').toSet();
    maxOutputTokens = j['maxOutputTokens'] as int? ?? maxOutputTokens;
    circuitFailThreshold = j['circuitFailThreshold'] as int? ?? circuitFailThreshold;
    circuitOpenSec = j['circuitOpenSec'] as int? ?? circuitOpenSec;
    dataRegion = j['dataRegion'] as String? ?? dataRegion;
    tzOffsetMinutes = j['tzOffsetMinutes'] as int? ?? tzOffsetMinutes;
    blockPii = j['blockPii'] as bool? ?? blockPii;
    protectProjectCode = j['protectProjectCode'] as bool? ?? protectProjectCode;
    returnToPreferred = j['returnToPreferred'] as bool? ?? returnToPreferred;
    selectedProvider = j['selectedProvider'] as String? ?? selectedProvider;
    switchMode = j['switchMode'] as String? ?? switchMode;
    cpuLimitPercent = j['cpuLimitPercent'] as int? ?? cpuLimitPercent;
    memLimitGb = j['memLimitGb'] as int? ?? memLimitGb;
    maxConcurrentJobs = j['maxConcurrentJobs'] as int? ?? maxConcurrentJobs;
    efficiencyMode = j['efficiencyMode'] as bool? ?? efficiencyMode;
    permissionMode = j['permissionMode'] as String? ?? permissionMode;
    projectRoots = (j['projectRoots'] as List?)?.cast<String>() ?? projectRoots;
    allowLan = j['allowLan'] as bool? ?? allowLan;
    hubUrl = j['hubUrl'] as String? ?? hubUrl;
    hubToken = j['hubToken'] as String? ?? hubToken;
    adminUrl = j['adminUrl'] as String? ?? adminUrl;
    account = j['account'] as String? ?? account;
    accountToken = j['accountToken'] as String? ?? accountToken;
    adminServerId = j['adminServerId'] as String? ?? adminServerId;
    adminKey = j['adminKey'] as String? ?? adminKey;
    adminKnownUrls = (j['adminKnownUrls'] as List?)?.cast<String>() ?? adminKnownUrls;
    adminRendezvous = j['adminRendezvous'] as String? ?? adminRendezvous;
    hubServerId = j['hubServerId'] as String? ?? hubServerId;
    adminRootKey = j['adminRootKey'] as String? ?? adminRootKey;
    googleEmail = j['googleEmail'] as String? ?? googleEmail;
    groupNameWanted = j['groupNameWanted'] as String? ?? groupNameWanted;
    memberStatus = j['memberStatus'] as String? ?? memberStatus;
    groupGateEnabled = j['groupGateEnabled'] as bool? ?? groupGateEnabled;
    groupId = j['groupId'] as String? ?? groupId;
    final ke = j['keyExpiry'];
    if (ke is Map) keyExpiry = ke.map((k, v) => MapEntry('$k', '$v'));
    authVia = j['authVia'] as String? ?? authVia;
    deviceId = j['deviceId'] as String? ?? deviceId;
    googleRequired = j['googleRequired'] as bool? ?? googleRequired;
    memberKey = j['memberKey'] as String? ?? memberKey;
    qwenInstalledTag = j['qwenInstalledTag'] as String? ?? qwenInstalledTag;
    qwenLatestTag = j['qwenLatestTag'] as String? ?? qwenLatestTag;
    adminRevoked = (j['adminRevoked'] as List?)?.cast<String>() ?? adminRevoked;
    updateSource = j['updateSource'] as String? ?? updateSource;
    autoRestart = j['autoRestart'] as bool? ?? autoRestart;
    selfCheck = j['selfCheck'] as bool? ?? selfCheck;
    piiAllowed = (j['piiAllowed'] as List?)?.cast<String>() ?? piiAllowed;
    frameMenus = j['frameMenus'] is Map ? FrameMenus.clean(j['frameMenus']) : frameMenus;
    localAiOnAndroid = j['localAiOnAndroid'] as bool? ?? localAiOnAndroid;
    localWithApp = j['localWithApp'] as bool? ?? localWithApp;
    localMaxRamPercent = j['localMaxRamPercent'] as int? ?? localMaxRamPercent;
    localMaxVramPercent = j['localMaxVramPercent'] as int? ?? localMaxVramPercent;
    localPriority = (j['localPriority'] as List?)?.cast<String>() ?? localPriority;
    summaryModel = j['summaryModel'] as String? ?? summaryModel;
    commander = j['commander'] as String? ?? commander;
    openclawPort = j['openclawPort'] as int? ?? openclawPort;
    openclawBrainLocal = j['openclawBrainLocal'] as bool? ?? openclawBrainLocal;
    thinkingEffort = j['thinkingEffort'] as String? ?? thinkingEffort;
    jsonMode = j['jsonMode'] as bool? ?? jsonMode;
    frameMain = j['frameMain'] as String? ?? frameMain;
    frameCompanion = j['frameCompanion'] as String? ?? frameCompanion;
    freeLlmApiUrl = j['freeLlmApiUrl'] as String? ?? freeLlmApiUrl;
    freeApiEnabled = j['freeApiEnabled'] as bool? ?? freeApiEnabled;
  }

  void _read() {
    crashCount = _p.getInt('crashCount') ?? 0;
    for (final key in ['settings', 'settings.backup']) {
      final raw = _p.getString(key);
      if (raw == null) continue;
      try {
        _apply(jsonDecode(raw) as Map<String, dynamic>);
        T.lang = lang;
        return;
      } catch (_) {
        // 깨진 설정 → 다음(백업)으로
      }
    }
    T.lang = lang;
  }

  /// 안전 모드: 시작 중 2번 연속 꺼졌으면 기본 화면으로.
  bool get safeMode => crashCount >= 2;
  Future<void> markStarting() async => _p.setInt('crashCount', crashCount + 1);
  Future<void> markStarted() async => _p.setInt('crashCount', 0);

  Future<void> save() async {
    final old = _p.getString('settings');
    if (old != null) await _p.setString('settings.backup', old);
    await _p.setString('settings', jsonEncode(toJson()));
    T.lang = lang;
    notifyListeners();
  }

  /// 원격 설정 적용: 형식이 틀린 값은 무시하고 기존 값을 지킨다.
  /// 신뢰 기준점(루트 공개키)과 폐기목록은 원격 설정으로 바꿀 수 없다(가짜 서버가
  /// 자기 루트 키를 심지 못하게). 이 둘은 로그인/서명된 경로로만 바뀐다.
  Future<void> replaceFrom(Map<String, dynamic> j) async {
    final before = toJson();
    final pinnedRoot = adminRootKey, pinnedRevoked = adminRevoked;
    try {
      _apply(j);
    } catch (_) {
      _apply(before);
    }
    adminRootKey = pinnedRoot;
    adminRevoked = pinnedRevoked;
    fontScale = fontScale.clamp(0.85, 1.45);
    theme = theme.clamp(0, 19);
    switchAtPercent = switchAtPercent.clamp(50, 99);
    cpuLimitPercent = cpuLimitPercent.clamp(0, 100);
    localMaxRamPercent = localMaxRamPercent.clamp(10, 90);
    localMaxVramPercent = localMaxVramPercent.clamp(10, 100);
    maxConcurrentJobs = maxConcurrentJobs.clamp(1, 8);
    if (maxRequestsPerSession < 0) maxRequestsPerSession = 0;
    if (maxRequestsPerMinute < 0) maxRequestsPerMinute = 0;
    requestTimeoutSec = requestTimeoutSec.clamp(10, 600);
    if (maxFallbackHops < 0) maxFallbackHops = 0;
    if (maxOutputTokens < 0) maxOutputTokens = 0;
    autoFixAttempts = autoFixAttempts.clamp(0, 10);
    if (loopRepeatLimit < 0) loopRepeatLimit = 0;
    if (maxJobEvents < 0) maxJobEvents = 0;
    circuitFailThreshold = circuitFailThreshold.clamp(1, 100);
    circuitOpenSec = circuitOpenSec.clamp(10, 86400);
    tzOffsetMinutes = tzOffsetMinutes.clamp(-720, 840); // UTC-12 ~ UTC+14
    if (dataRegion.isEmpty) dataRegion = 'any';
    if (switchMode != 'manual') switchMode = 'auto';
    if (!const {'', 'claude', 'gemini', 'openai', 'free'}.contains(frameMain)) frameMain = '';
    if (!const {'', 'freellmapi', 'direct'}.contains(frameCompanion)) frameCompanion = '';
    await save();
  }

  /// 사용자가 전환 순서를 직접 정한다(드래그 메뉴 등): 받은 순서대로 priority 번호를 매긴다.
  /// 능력그래프 자동순위 위에 사용자 지정이 우선한다.
  void setProviderOrder(List<String> ids) {
    for (final (i, id) in ids.indexed) {
      priority[id] = i;
    }
  }

  int priorityOf(String id, int fallback) => priority[id] ?? fallback;
  bool isEnabled(String id) => enabled[id] ?? true;

  String? getString(String k) => _p.getString(k);
  Future<void> setString(String k, String v) => _p.setString(k, v);

  // ───── 관리자가 내려 준 상위·하위 규칙(설정 저장소에 그대로, AI가 바꾸지 못하게 앱만 쓴다) ─────
  String get rulesVersion => _p.getString('rules.version') ?? '';
  List<String> get rulesUpper => _p.getStringList('rules.upper') ?? const [];
  List<String> get rulesLower => _p.getStringList('rules.lower') ?? const [];
  void setRules(String version, List<String> upper, List<String> lower) {
    _p.setString('rules.version', version);
    _p.setStringList('rules.upper', upper);
    _p.setStringList('rules.lower', lower);
  }
}
