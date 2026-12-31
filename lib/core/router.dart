import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'catalog.dart';
import 'keys.dart';
import 'frame.dart';
import 'roles.dart';
import 'models.dart';
import 'openclaw.dart';
import 'pii.dart';
import 'settings.dart';
import 'i18n.dart';

class RouteResult {
  RouteResult(this.text, this.provider, this.model, this.log, {this.masked = const [], this.toolCalls, this.ms = 0});
  final String text;
  /// 모델이 도구 호출을 했으면 OpenAI 형식 tool_calls 그대로.
  final List<dynamic>? toolCalls;
  final int ms;
  final Provider provider;
  final String model;
  final List<String> log;
  final List<PiiFinding> masked;
}

/// 분석 화면용 요청 기록.
class RequestRecord {
  RequestRecord(this.at, this.provider, this.model, this.ok, this.ms, this.tokens);
  Map<String, dynamic> toJson() => {'at': at.toIso8601String(), 'p': provider, 'm': model, 'ok': ok, 'ms': ms, 't': tokens};
  static RequestRecord fromJson(Map j) =>
      RequestRecord(DateTime.parse('${j['at']}'), '${j['p']}', '${j['m']}', j['ok'] == true, (j['ms'] as num).toInt(), (j['t'] as num).toInt());
  final DateTime at;
  final String provider, model;
  final bool ok;
  final int ms, tokens;
}

class Usage {
  int tokensToday = 0;
  int tokensMonth = 0;
  int requestsToday = 0;
  String day = '';
  String month = '';
  final List<DateTime> lastMinute = [];
  int? learnedRpm; // 업체가 헤더로 알려준 분당 요청 한도
  bool? healthy; // 주기 점검 결과
  DateTime? checkedAt;
  int get rpmNow {
    final cut = DateTime.now().subtract(const Duration(minutes: 1));
    lastMinute.removeWhere((t) => t.isBefore(cut));
    return lastMinute.length;
  }
  DateTime? cooldownUntil;
  double? remainingRatio; // 업체가 알려준 남은 비율 (0~1)
  String lastError = '';
  int consecutiveFailures = 0; // 서킷 브레이커용 연속 실패 횟수
  DateTime? circuitUntil; // 연속 실패로 일시 차단된 끝 시각
}

/// 품질 좋은 모델부터 쓰고, 한도가 떨어지기 "전에" 다음 업체로 넘긴다.
/// 넘어갈 때는 전체 대화 + 인계 메모를 보내 대화가 그대로 이어진다.
class LlmRouter {
  LlmRouter(this.catalog, this.settings);
  final Catalog catalog;
  final Settings settings;
  final Map<String, Usage> usage = {};
  String? lastProviderId;
  http.Client client = http.Client();
  final List<RequestRecord> records = [];
  /// 개인정보·코드 감사 로그: 언제·어느 업체로·어떤 종류를·어떻게 처리했는지(거버넌스/규제 대응).
  /// {at, provider, action(pii_masked|pii_consented|code_blocked), kinds}
  final List<Map<String, dynamic>> auditLog = [];
  final Map<String, RouteResult> _cache = {};
  bool cacheEnabled = true;
  DateTime? lastAt;
  void Function()? onRecord; // 기록 저장용
  /// 개인정보 차단이 켜져 있을 때 메이저3(Claude·ChatGPT·Gemini)로 원문을 보내려면
  /// 매번 사용자 동의를 받는다. UI가 이 콜백을 연결한다. 없으면(테스트/헤드리스) 거부=가림.
  Future<bool> Function(Provider provider, List<PiiFinding> found)? onPiiConsent;

  /// AI 프레임: 메이저 CLI(구독)로 대화하기. 앱(허브)이 CLI 실행기를 연결한다.
  /// cliReady(cli id) = 이 PC에 설치돼 쓸 수 있는가, onCliChat(cli id, 프롬프트) = 답 한 번 받기.
  bool Function(String cliId)? cliReady;
  Future<String> Function(String cliId, String prompt)? onCliChat;
  late final AiFrame frame = AiFrame(settings);

  // 키 풀: "<업체>\n<키>" → 그 키가 429에 걸려 잠시 쉬는 시각
  final Map<String, DateTime> _keyCooldown = {};
  // 폭주/루프 가드
  int _sessionRequests = 0;
  final List<DateTime> _globalMinute = [];
  // "답 별로예요" 누적 감점 (업체 id → 횟수)
  final Map<String, int> demerits = {};
  Duration retryBackoff = const Duration(milliseconds: 400); // 테스트에서 줄일 수 있게

  /// 새 작업 시작 시 세션 호출 수를 0으로 (루프 가드 기준).
  void resetSession() => _sessionRequests = 0;

  /// 사용자가 "답이 별로"라고 표시하면 그 업체를 잠시 비켜두고 신뢰도를 낮춘다.
  void penalize(String providerId, {Duration cooldown = const Duration(minutes: 10)}) {
    demerits[providerId] = (demerits[providerId] ?? 0) + 1;
    usageOf(providerId).cooldownUntil = DateTime.now().add(cooldown);
    _record(RequestRecord(DateTime.now(), providerId, T.s('사용자 평가'), false, 0, 0));
  }

  void _record(RequestRecord r) {
    records.add(r);
    if (records.length > 5000) records.removeAt(0);
    onRecord?.call();
  }

  /// 외부(미디어 생성 등) 경로에서도 같은 감사 로그를 남기도록 공개한다.
  void audit(String action, String providerId, [List<PiiFinding> kinds = const []]) =>
      _audit(action, providerId, kinds);

  void _audit(String action, String providerId, [List<PiiFinding> kinds = const []]) {
    auditLog.add({
      'at': DateTime.now().toIso8601String(),
      'provider': providerId,
      'action': action,
      'kinds': kinds.map((k) => k.kind).toList(),
    });
    if (auditLog.length > 2000) auditLog.removeAt(0);
    onRecord?.call();
  }

  /// 요청 시간 분포 (분석 화면): p50, p95 (ms)
  (int, int) percentiles([String? provider]) {
    final l = records.where((r) => r.ok && (provider == null || r.provider == provider)).map((r) => r.ms).toList()..sort();
    if (l.isEmpty) return (0, 0);
    int at(double q) => l[((l.length - 1) * q).round()];
    return (at(0.5), at(0.95));
  }

  double successRate(String provider) {
    final l = records.where((r) => r.provider == provider).toList();
    if (l.isEmpty) return 0.5;
    return l.where((r) => r.ok).length / l.length;
  }

  /// 신뢰도 점수 = 성공률에서 "답 별로예요" 누적 감점을 뺀 값(쿨다운이 풀려도 유지).
  /// 사용자가 계속 별로라고 표시한 업체는 auto:reliable 에서 꾸준히 뒤로 밀린다.
  double reliabilityScore(String provider) {
    final s = successRate(provider) - (demerits[provider] ?? 0) * 0.1;
    return s < 0 ? 0 : s;
  }

  /// 모델/업체 라이브 3축 점수 (0~100): 신뢰성·속도·지능.
  /// FreeLLMAPI의 Reliability/Speed/Intelligence 라이브 점수와 동등 + 실트래픽 기반.
  ///  - reliability: reliabilityScore(성공률−감점) ×100
  ///  - speed: p50 지연을 0~100으로(≤300ms=100, ≥8000ms=0, 기록 없으면 품질 기반 추정)
  ///  - intelligence: provider.quality(0~100)
  ({int reliability, int speed, int intelligence}) scores(Provider p) {
    final rel = (reliabilityScore(p.id) * 100).round().clamp(0, 100);
    final (p50, _) = percentiles(p.id);
    final int speed;
    if (p50 <= 0) {
      speed = (p.quality * 0.8).round().clamp(0, 100); // 기록 없으면 보수적 추정
    } else if (p50 <= 300) {
      speed = 100;
    } else if (p50 >= 8000) {
      speed = 0;
    } else {
      speed = (100 - (p50 - 300) * 100 / (8000 - 300)).round().clamp(0, 100);
    }
    return (reliability: rel, speed: speed, intelligence: p.quality.clamp(0, 100));
  }

  /// 작업 종류에 따른 전략. FreeLLMAPI 강제 규칙: settings.forceFreeFor 에 든 종류
  /// (백업·테스트·리서치·회의·리뷰/톡 답변·뮤직 등)는 요청이 뭐든 **무조건 무료 티어**로 돈다.
  /// 그 밖(메인 대화·핵심 코딩)은 [fallback] 전략 그대로.
  /// 프레임을 골랐으면 그 종류는 프레임의 Free AI 쪽(light)으로 간다(동반이 없으면 메이저만).
  String strategyFor(String taskKind, {String fallback = 'auto'}) =>
      settings.forceFreeFor.contains(taskKind) ? (frame.active ? 'frame:light' : 'auto:free') : fallback;

  /// 'task:<종류>' 형태의 모델 지정을 강제 규칙으로 바꾼다(외부 도구·게이트웨이가 작업 종류를 넘길 때).
  String resolveStrategy(String requested) {
    if (requested.startsWith('task:')) return strategyFor(requested.substring(5));
    if (requested.startsWith('auto:task:')) return strategyFor(requested.substring(10));
    return requested;
  }

  /// 라우팅 전략: auto(품질 우선), auto:fast(빠른 업체 우선), auto:free(무료만), auto:<업체id>(그 업체만)
  List<Provider> ordered(String strategy) {
    // 대화(텍스트) 라우팅: 텍스트 종목 업체끼리만. (이미지·음악 등 미디어는 mediaOrdered로 따로.)
    // AI 프레임을 골랐으면 기본 전략은 프레임을 따른다: auto→메이저 쪽(heavy), auto:free→Free AI 쪽(light).
    if (frame.active) {
      if (strategy == 'auto') strategy = 'frame:heavy';
      if (strategy == 'auto:free') strategy = 'frame:light';
    }
    if (strategy.startsWith('frame:')) return _frameOrdered(strategy.substring(6));
    var c = candidates().where((p) => p.modality == 'text').toList();
    if (strategy == 'auto:fast') {
      int avg(Provider p) {
        final r = records.where((x) => x.provider == p.id && x.ok).map((x) => x.ms).toList();
        return r.isEmpty ? 5000 : r.reduce((a, b) => a + b) ~/ r.length;
      }
      c.sort((a, b) => avg(a).compareTo(avg(b)));
    } else if (strategy == 'auto:free') {
      c = c.where((p) => p.tier != Tier.premium).toList();
    } else if (strategy == 'auto:smart') {
      c.sort((a, b) => b.quality.compareTo(a.quality)); // 순수 품질 순
    } else if (strategy == 'auto:reliable') {
      c.sort((a, b) => reliabilityScore(b.id).compareTo(reliabilityScore(a.id))); // 성공률 − 감점 순
    } else if (strategy.startsWith('auto:') && settings.profiles.containsKey(strategy.substring(5))) {
      // 이름 붙인 폴백 체인 (예: auto:코딩 → [claude, chatgpt, groq])
      final order = settings.profiles[strategy.substring(5)]!;
      c = [for (final id in order) ...c.where((p) => p.id == id)];
    } else if (strategy.startsWith('auto:')) {
      final id = strategy.substring(5);
      final only = c.where((p) => p.id == id).toList();
      if (only.isNotEmpty) c = only;
    }
    // 사용자가 메인 채팅에서 고른 AI가 있으면 맨 앞에 쓴다(수동/자동 둘 다).
    // 그래도 그 AI가 멈추면 뒤의 업체로 자동 인계되어 작업이 끊기지 않는다.
    if (strategy == 'auto' && settings.selectedProvider.isNotEmpty) {
      final i = c.indexWhere((p) => p.id == settings.selectedProvider);
      if (i > 0) c.insert(0, c.removeAt(i));
    }
    // 고정 세션: "원래 우선 AI로 돌아가기"를 끈 경우, 30분 안에는 마지막으로 답한 업체를 계속 쓴다
    if (strategy == 'auto' && settings.selectedProvider.isEmpty && !settings.returnToPreferred && lastProviderId != null && lastAt != null &&
        DateTime.now().difference(lastAt!) < const Duration(minutes: 30)) {
      final i = c.indexWhere((p) => p.id == lastProviderId);
      if (i > 0) c.insert(0, c.removeAt(i));
    }
    return c;
  }

  /// 예산 경계용 '오늘' — 사용자 지역 시간대(settings.tzOffsetMinutes) 자정 기준.
  String _localDay() =>
      DateTime.now().toUtc().add(Duration(minutes: settings.tzOffsetMinutes)).toIso8601String().substring(0, 10);

  Usage usageOf(String id) {
    final u = usage.putIfAbsent(id, Usage.new);
    final today = _localDay();
    if (u.day != today) {
      u
        ..day = today
        ..tokensToday = 0
        ..requestsToday = 0;
    }
    if (u.month != today.substring(0, 7)) {
      u
        ..month = today.substring(0, 7)
        ..tokensMonth = 0;
    }
    return u;
  }

  bool hasCredential(Provider p) {
    if (p.kind == ApiKind.cli) return cliReady?.call(p.id.substring(4)) ?? false;
    return !p.needsKey || KeyStore.has(p.id);
  }

  /// 프레임 전략의 시도 순서: 프레임이 정한 풀(업체 id · '@direct') 순서 그대로.
  /// '@direct' = 내장 무료 키·모델(프리미엄·프레임 관리 업체·로컬 제외) 전체.
  /// 마지막 요청을 어느 역할 칸에 맡겼는지(상단 프레임 바에 표시).
  TaskPlan? lastPlan;

  /// v1.5.6 세션별 AI 배정을 분류 결과에 덧씌운다(AppState가 채움).
  TaskPlan Function(TaskPlan plan, String text)? planOverride;

  /// 테스트 주입점: 로컬 AI에 짧은 질문을 보내고 대답을 받는다.
  Future<String?> Function(String prompt)? askLocal;

  /// 지금 쓸 수 있는 로컬 AI(텍스트) 하나. 없으면 null.
  /// v1.5.8: OpenClaw가 최상위 지휘로 골라져 있으면 OpenClaw가 먼저 판단한다.
  Provider? localTextProvider() {
    final all = candidates().where((p) => p.modality == 'text' && _isLocal(p) && skipReason(p) == null).toList();
    return all.where((p) => p.id == OpenClaw.id).firstOrNull ?? all.firstOrNull;
  }

  /// OpenClaw가 지휘로 골라져 있고 지금 살아 있을 때만 OpenClaw에 일을 준다.
  /// 멈추거나 없으면 바로 기존 로컬 AI 총괄로 이어받는다(단일 장애점 금지).
  bool openclawUp = true;
  bool get openclawCommands => settings.commander == 'openclaw' && openclawUp;

  /// 로컬 칸에 드는 업체. OpenClaw는 최상위 지휘로 골랐을 때만 든다.
  bool _isLocal(Provider p) => p.id.startsWith('local-') && (p.id != OpenClaw.id || openclawCommands);

  /// PC 안에서 끝나는 업체(개인정보·코드 허용). OpenClaw는 두뇌가 PC 안 모델일 때만.
  bool _onDevice(Provider p) => p.id.startsWith('local-') && (p.id != OpenClaw.id || settings.openclawBrainLocal);

  /// OpenClaw가 실패하면 다음 로컬 AI에게 묻는다.
  Future<String?> _askLocalChain(String prompt) async {
    final all = candidates().where((p) => p.modality == 'text' && _isLocal(p) && skipReason(p) == null).toList()
      ..sort((a, b) => (a.id == OpenClaw.id ? 0 : 1).compareTo(b.id == OpenClaw.id ? 0 : 1));
    for (final p in all.take(2)) {
      try {
        final r = await _askLocal(p, prompt);
        if (r != null && r.trim().isNotEmpty) return r;
      } catch (_) {}
    }
    return null;
  }

  Future<String?> _askLocal(Provider p, String prompt) async {
    // OpenClaw는 에이전트 한 번을 돌리므로 모델 직접 호출보다 느리다.
    final wait = Duration(seconds: p.id == OpenClaw.id ? 25 : 8);
    final r = await chat([ChatMessage('user', prompt)], strategy: 'auto:${p.id}').timeout(wait);
    return r.text;
  }

  List<Provider> _frameOrdered(String role) {
    final all = candidates(frame: true).where((p) => p.modality == 'text').toList();
    final out = <Provider>[];
    // 로컬 칸: PC의 로컬 AI 먼저(토큰 0), 안 되면 무료 쪽으로 이어 간다.
    // v1.5.8: OpenClaw가 최상위 지휘면 맨 앞(그 두뇌인 로컬 모델은 그 다음).
    if (role == 'local') {
      out.addAll(all.where((p) => p.id == OpenClaw.id && openclawCommands));
      out.addAll(all.where((p) => _isLocal(p) && !out.contains(p)));
    }
    // 검수 칸: 작업한 메인과 다른 계열의 메이저 AI가 먼저 본다(연결된 것만).
    if (role == 'review' && frame.isMajor) {
      for (final e in AiFrame.providersOf.entries) {
        if (e.key != frame.main) out.addAll(all.where((p) => e.value.contains(p.id) && !out.contains(p)));
      }
    }
    for (final sel in frame.pool(role == 'light' || role == 'local' ? 'light' : 'heavy')) {
      if (sel == '@direct') {
        out.addAll(all.where((p) => p.tier != Tier.premium && !AiFrame.managed(p.id) && !p.id.startsWith('local-') && !out.contains(p)));
      } else {
        out.addAll(all.where((p) => p.id == sel && !out.contains(p)));
      }
    }
    return out;
  }

  /// 시도 순서: 사용자 우선순위 → 등급(유료 > 키 넣은 무료 > 키 없는 무료) → 품질.
  /// 프레임 관리 업체(CLI·FreeLLMapi)는 [frame]일 때만 넣는다 — 예전 자동 라우팅은 그대로.
  List<Provider> candidates({bool frame = false}) {
    final list = catalog.providers
        .where((p) => (frame || !AiFrame.managed(p.id)) && settings.isEnabled(p.id) && hasCredential(p))
        .toList();
    int tierRank(Provider p) => p.tier.index;
    list.sort((a, b) {
      final pa = settings.priorityOf(a.id, 1000 + tierRank(a) * 100 - a.quality);
      final pb = settings.priorityOf(b.id, 1000 + tierRank(b) * 100 - b.quality);
      return pa.compareTo(pb);
    });
    return list;
  }

  /// 지금 쓸 수 있는지 (한도 임박·쿨다운이면 건너뜀).
  /// 하루·월 하드 상한에 걸렸는지. 건너뛴 이유 문구는 언어에 따라 달라지므로 값으로 판단한다.
  bool hardCapReached(Provider p) {
    final u = usageOf(p.id);
    final hc = settings.dailyTokenHardCap[p.id] ?? 0;
    final mhc = settings.monthlyTokenHardCap[p.id] ?? 0;
    return (hc > 0 && u.tokensToday >= hc) || (mhc > 0 && u.tokensMonth >= mhc);
  }

  String? skipReason(Provider p) {
    final u = usageOf(p.id);
    if (u.circuitUntil != null && DateTime.now().isBefore(u.circuitUntil!)) return T.s('일시 차단(연속 실패)');
    if (u.cooldownUntil != null && DateTime.now().isBefore(u.cooldownUntil!)) return T.s('쿨다운');
    // 데이터 레지던시(해외로 데이터 안 나가게): 지역이 정해진 업체는 그 지역이 허용 지역과 같거나 글로벌일 때만.
    final dr = settings.dataRegion;
    if (dr != 'any' && dr.isNotEmpty && p.region.isNotEmpty && p.region != dr && p.region != 'global') {
      return T.s('데이터 지역 제한({0})', [dr]);
    }
    final th = settings.switchAtPercent / 100.0;
    final budget = settings.dailyTokenBudget[p.id] ?? 0;
    if (budget > 0 && u.tokensToday >= budget * th) return T.s('하루 예산 {0}% 도달', [settings.switchAtPercent]);
    if (u.remainingRatio != null && u.remainingRatio! < (1 - th)) return T.s('남은 한도 {0}%', [(u.remainingRatio! * 100).round()]);
    final mb = settings.monthlyTokenBudget[p.id] ?? 0;
    if (mb > 0 && u.tokensMonth >= mb * th) return T.s('월 예산 {0}% 도달', [settings.switchAtPercent]);
    final rpm = (settings.rpmLimit[p.id] ?? 0) > 0 ? settings.rpmLimit[p.id]! : (u.learnedRpm ?? 0);
    if (rpm > 0 && u.rpmNow >= rpm * th) return T.s('분당 요청 {0}/{1}', [u.rpmNow, rpm]);
    // 하드 상한: 전환이 아니라 완전 중지 (비용 폭주 방지).
    final hc = settings.dailyTokenHardCap[p.id] ?? 0;
    if (hc > 0 && u.tokensToday >= hc) return T.s('하루 하드 상한 도달(중지)');
    final mhc = settings.monthlyTokenHardCap[p.id] ?? 0;
    if (mhc > 0 && u.tokensMonth >= mhc) return T.s('월 하드 상한 도달(중지)');
    return null;
  }

  /// 지금 대화에 실제로 쓰이는 순서(프레임을 골랐으면 프레임 순서).
  List<Provider> get activeOrder => ordered('auto');

  Provider? get current {
    for (final p in activeOrder) {
      if (skipReason(p) == null) return p;
    }
    return null;
  }

  Provider? nextAfter(Provider? p) {
    final c = activeOrder.where((x) => skipReason(x) == null).toList();
    final i = p == null ? -1 : c.indexOf(p);
    return i + 1 < c.length ? c[i + 1] : null;
  }

  /// 특정 종목(이미지·음악·영상·3d·애니)에서 시도할 업체 순서.
  /// 쓸 수 있는 업체(한도/쿨다운 없음)를 앞에, 막힌 업체는 뒤에 — 페일오버는 이 목록 안에서만.
  List<Provider> mediaOrdered(String modality) {
    final c = candidates().where((p) => p.modality == modality).toList();
    final usable = c.where((p) => skipReason(p) == null).toList();
    final blocked = c.where((p) => skipReason(p) != null).toList();
    return [...usable, ...blocked];
  }

  /// 종목별 사용 가능한(쓸 수 있는) 업체 수 — "같은 종목 2개 이상" 점검·표시용.
  int usableCount(String modality) =>
      candidates().where((p) => p.modality == modality && skipReason(p) == null).length;

  /// 업체가 개인정보를 받아도 되는지. 관리 서버가 허용했고 **메이저 3사 직결일 때만**.
  /// 강제 규칙(12/23): 개인정보는 어떤 경우에도 무료 AI로 넘기지 않는다 — 관리자 허용으로도 못 푼다.
  bool piiAllowed(Provider p) => settings.piiAllowed.contains(p.id) && isMajor3(p);

  /// 관리 서버가 승인한 업체(코드 보호용). 개인정보에는 [piiAllowed]만 쓴다.
  bool _adminApproved(Provider p) => settings.piiAllowed.contains(p.id);

  /// 개인정보 원문이 그대로 가도 되는 곳: 내 기기 안, 내 구독 CLI, 관리자가 허용한 메이저.
  bool _piiSafe(Provider p) => _onDevice(p) || p.kind == ApiKind.cli || piiAllowed(p);

  /// 믿을 수 있는 업체: 내 기기에서 도는 로컬 AI, 또는 관리 서버가 승인한 업체.
  /// 이들에게는 개인정보·코드가 그대로 가도 된다(기기 안 또는 승인됨).
  /// 내 구독으로 도는 코딩 CLI(Claude Code·Gemini CLI·Codex CLI)도 여기에 든다(개인정보·코드 허용 대상).
  bool _codeSafe(Provider p) => _onDevice(p) || p.kind == ApiKind.cli || _adminApproved(p);

  /// 메이저 3개사(Claude·ChatGPT·Gemini) 직결인지. 개인정보 차단을 꺼도 이 3곳만 허용,
  /// 켜면 이 3곳도 매번 동의를 받아야 원문이 나간다.
  bool isMajor3(Provider p) {
    if (p.id == 'claude' || p.id == 'chatgpt' || p.id == 'gemini') return true;
    final h = Uri.tryParse(p.baseUrl)?.host.toLowerCase() ?? '';
    return h == 'api.anthropic.com' ||
        h == 'api.openai.com' ||
        h.contains('generativelanguage.googleapis.com') ||
        h.contains('aiplatform.googleapis.com');
  }

  /// 하위 AI 한 곳의 오늘 남은 토큰(예산·하드상한 중 가장 빡빡한 기준). 제한 없으면 null.
  int? remainingTokensToday(Provider p) {
    final limits = [settings.dailyTokenBudget[p.id] ?? 0, settings.dailyTokenHardCap[p.id] ?? 0]
        .where((x) => x > 0);
    if (limits.isEmpty) return null;
    final lim = limits.reduce((a, b) => a < b ? a : b);
    return (lim - usageOf(p.id).tokensToday).clamp(0, lim);
  }

  /// 모든 하위 AI의 남은 토큰 현황. 컨트롤 타워가 전체 여력을 보고
  /// 토큰 부족으로 프로젝트가 멈추지 않도록 한다(제한 미설정은 null=무제한).
  Map<String, int?> remainingTokensAll() => {for (final p in candidates()) p.id: remainingTokensToday(p)};

  /// 각 업체의 현재 사용 가능 상태(라이브 상태 화면용 — FreeLLMAPI 상태점 방식).
  /// status: available(🟢) · degraded(🟡 한도임박/최근실패) · paused(⏸ 쿨다운/서킷/예산/지역) · down(🔴 헬스 실패)
  List<Map<String, dynamic>> statusSummary() {
    final out = <Map<String, dynamic>>[];
    for (final p in candidates()) {
      final u = usageOf(p.id);
      final skip = skipReason(p);
      final String status;
      if (u.healthy == false) {
        status = 'down';
      } else if (skip != null) {
        status = 'paused';
      } else if ((u.remainingRatio != null && u.remainingRatio! < 0.2) || u.consecutiveFailures > 0) {
        status = 'degraded';
      } else {
        status = 'available';
      }
      out.add({
        'id': p.id,
        'name': p.name,
        'modality': p.modality,
        'free': !p.needsKey || p.tier != Tier.premium,
        'status': status,
        'reason': skip,
        'remainingRatio': u.remainingRatio,
        'remainingTokens': remainingTokensToday(p),
        'tokensToday': u.tokensToday,
        'checkedAt': u.checkedAt?.toIso8601String(),
        'resetAt': dailyBudgetResetAt().toIso8601String(),
        'p95ms': percentiles(p.id).$2,
      });
    }
    return out;
  }

  /// 종목(모달리티)별 사용 가능/전체 업체 수 — "같은 종목 여러 개" 여력 표시용.
  /// 종목 내 사용 가능 수가 2 미만이면 UI가 "업데이트 검색"으로 보강을 권할 수 있다.
  List<Map<String, dynamic>> modalitySummary() {
    final mods = <String>{for (final p in candidates()) p.modality};
    const order = ['text', 'image', 'music', 'video', '3d', 'animation'];
    final sorted = [...order.where(mods.contains), ...mods.where((m) => !order.contains(m))];
    return [
      for (final m in sorted)
        {
          'modality': m,
          'total': candidates().where((p) => p.modality == m).length,
          'usable': usableCount(m),
        }
    ];
  }

  /// 하루 예산이 초기화되는 시각(사용자 지역 자정). UI 카운트다운용.
  DateTime dailyBudgetResetAt() {
    final off = Duration(minutes: settings.tzOffsetMinutes);
    final local = DateTime.now().toUtc().add(off);
    final nextLocalMidnight = DateTime.utc(local.year, local.month, local.day).add(const Duration(days: 1));
    return nextLocalMidnight.subtract(off); // UTC 기준 시각으로 환산해 돌려줌
  }

  /// Fusion: 여러 모델에 동시에 묻고, 가장 좋은 모델이 답을 하나로 합친다.
  Future<RouteResult> fusion(List<ChatMessage> history, {int panel = 3}) async {
    final ps = candidates().where((p) => skipReason(p) == null).take(panel).toList();
    final drafts = await Future.wait(ps.map((p) async {
      try {
        return await chat(history, strategy: 'auto:${p.id}');
      } catch (_) {
        return null;
      }
    }));
    final ok = drafts.whereType<RouteResult>().toList();
    if (ok.isEmpty) return chat(history);
    if (ok.length == 1) return ok.first;
    final judge = [
      ...history,
      ChatMessage('user', '아래는 같은 질문에 대한 여러 AI의 초안입니다. 가장 정확하고 완성도 높은 하나의 답으로 합쳐 주세요.\n\n'
          '${ok.map((r) => '### ${r.provider.name}/${r.model}\n${r.text}').join('\n\n')}'),
    ];
    final r = await chat(judge);
    return RouteResult(r.text, r.provider, 'fusion(${ok.map((e) => e.provider.name).join('+')})', [...r.log], masked: r.masked);
  }

  Future<RouteResult> chat(List<ChatMessage> history, {String strategy = 'auto', Map<String, dynamic>? extra}) async {
    strategy = resolveStrategy(strategy); // 'task:<종류>' → FreeLLMAPI 강제 규칙(무료 티어) 적용
    // AI 프레임: 기본 전략이면 마지막 사용자 말이 개발(heavy)인지 가벼운 일(light)인지에 따라 풀을 고른다.
    if (frame.active && strategy == 'auto') {
      final lastUser = history.lastWhere((m) => m.role == 'user' && !m.system, orElse: () => ChatMessage('user', ''));
      // v1.5.1: 처음부터 난이도·위험도로 나눠 맡긴다(규칙 먼저, 애매한 것만 로컬 AI).
      final local = localTextProvider();
      var plan = RoleClassifier.classify(lastUser.content, hasLocal: local != null);
      plan = await RoleClassifier.refine(plan, lastUser.content, local == null ? null : (askLocal ?? (q) => _askLocalChain(q)));
      // v1.5.6: 이 세션의 AI 배정(자동/수동). 위험한 일은 SessionAssign이 낮추지 않는다.
      if (planOverride != null) plan = planOverride!(plan, lastUser.content);
      lastPlan = plan;
      strategy = 'frame:${plan.frameRole}';
    }
    if (strategy == 'fusion' && extra == null) return fusion(history);
    final cacheKey = jsonEncode([strategy, extra, for (final m in history) if (!m.system) [m.role, m.content]]);
    if (cacheEnabled && _cache.containsKey(cacheKey)) return _cache[cacheKey]!;
    // 폭주/루프 가드: 한 작업이 무한 호출로 과금 폭주하는 것을 막는다.
    _globalMinute.removeWhere((t) => t.isBefore(DateTime.now().subtract(const Duration(minutes: 1))));
    if (settings.maxRequestsPerMinute > 0 && _globalMinute.length >= settings.maxRequestsPerMinute) {
      throw BudgetError(T.s('분당 호출 상한({0})에 도달해 멈췄습니다. 잠시 후 다시 시도하세요.', [settings.maxRequestsPerMinute]));
    }
    if (settings.maxRequestsPerSession > 0 && _sessionRequests >= settings.maxRequestsPerSession) {
      throw BudgetError(T.s('세션 호출 상한({0})에 도달해 멈췄습니다(루프 방지). 새 작업으로 초기화하세요.', [settings.maxRequestsPerSession]));
    }
    final log = <String>[];
    var hardCapped = false;
    var codeBlocked = false;
    // 프로젝트 코드·개발 방식이 들어있는 대화인지 한 번만 검사.
    final hasCode = settings.protectProjectCode &&
        history.where((m) => !m.system).any((m) => CodeGuard.looksLikeProjectCode(m.content));
    var hops = 0; // 실제로 시도한 업체 수 (건너뛴 업체는 세지 않음)
    for (final p in ordered(strategy)) {
      final why = skipReason(p);
      if (why != null) {
        if (hardCapReached(p)) hardCapped = true; // 문구가 아니라 값으로 판단(언어 무관)
        log.add(T.s('{0}: 건너뜀 ({1})', [p.name, why]));
        continue;
      }
      // 코드 보호: 코드가 들어있으면 로컬·관리자승인 업체 외에는 보내지 않는다(건너뜀).
      if (hasCode && !_codeSafe(p)) {
        if (!codeBlocked) _audit('code_blocked', p.id);
        codeBlocked = true;
        log.add(T.s('{0}: 건너뜀 (코드 보호 — 외부 AI 차단)', [p.name]));
        continue;
      }
      // 죽은 업체로 이어진 긴 폴백 사슬이 지연을 폭주시키지 않도록 시도 횟수를 제한.
      if (settings.maxFallbackHops > 0 && hops >= settings.maxFallbackHops) {
        log.add(T.s('폴백 상한({0}개 업체 시도)에 도달해 멈췄습니다.', [settings.maxFallbackHops]));
        break;
      }
      hops++;
      // 개인정보 차단.
      // - 로컬/관리자승인 업체: 믿을 수 있으므로 원문 그대로.
      // - 그 외: 메이저3는 (차단 끔→원문 / 차단 켬→매번 동의받아야 원문), 나머지는 항상 가림.
      var msgs = history.where((m) => !m.system).toList();
      final masked = <PiiFinding>[];
      if (!_piiSafe(p)) {
        final found = <PiiFinding>[];
        for (final m in msgs) {
          // 여러 부분으로 된 내용·도구 호출 인자처럼 원본(raw)에만 있는 글자도 함께 본다.
          found.addAll(PiiGuard.scan(m.raw == null ? m.content : '${m.content}\n${PiiGuard.flatten(m.raw)}'));
        }
        var allowRaw = false;
        if (found.isNotEmpty && isMajor3(p)) {
          if (!settings.blockPii) {
            allowRaw = true; // 차단 꺼짐 + 메이저3 → 그대로
          } else {
            allowRaw = (await onPiiConsent?.call(p, found)) ?? false; // 차단 켬 → 매번 동의
            log.add(T.s('{0}: 개인정보 동의 {1}', [p.name, allowRaw ? T.s('승인 → 원문 전송') : T.s('없음 → 가림')]));
          }
        }
        // OpenClaw(두뇌가 클라우드)에는 개인정보가 든 대화를 가려서도 보내지 않는다(다음 AI로).
        if (found.isNotEmpty && p.id == OpenClaw.id) {
          _audit('pii_skipped', p.id, found);
          log.add(T.s('{0}: 건너뜀 (개인정보 — 두뇌가 PC 밖 모델)', [p.name]));
          continue;
        }
        if (!allowRaw) {
          masked.addAll(found);
          msgs = msgs.map((m) => ChatMessage(m.role, PiiGuard.mask(m.content), via: m.via, at: m.at,
              raw: m.raw == null ? null : (PiiGuard.maskDeep(m.raw) as Map).cast<String, dynamic>())).toList();
        }
        if (found.isNotEmpty) _audit(allowRaw ? 'pii_consented' : 'pii_masked', p.id, found);
      }
      // 다른 업체로 넘어왔으면 인계 메모
      String? handoff;
      final prev = history.lastWhere((m) => m.role == 'assistant' && m.via != null,
          orElse: () => ChatMessage('assistant', ''));
      if (prev.via != null && prev.via!.isNotEmpty && !prev.via!.startsWith(p.name)) {
        handoff = '[ROYALBOSS 인계] 이 대화는 ${prev.via}에서 이어받은 것입니다. '
            '앞의 대화 내용을 그대로 이어서 사용자의 작업을 계속하세요. 처음부터 다시 묻거나 시작하지 마세요. '
            '가장 최근 사용자 메시지가 가장 중요한 지시입니다.';
      }
      var model = await _modelFor(p);
      var modelRetried = false;
      while (true) {
        final sw = Stopwatch()..start();
        final before = usageOf(p.id).tokensToday;
        try {
          _sessionRequests++;
          _globalMinute.add(DateTime.now());
          final u0 = usageOf(p.id)
            ..lastMinute.add(DateTime.now())
            ..requestsToday += 1;
          final (text, tools) = await _call(p, model, _trim(msgs), handoff, extra);
          lastProviderId = p.id;
          lastAt = DateTime.now();
          // 감사 기록: 최상위 지휘(OpenClaw)에 무엇을 맡겼는지(내용은 남기지 않고 종류만).
          if (p.id == OpenClaw.id) _audit('openclaw_task', p.id, masked);
          usageOf(p.id)
            ..consecutiveFailures = 0
            ..circuitUntil = null; // 성공하면 서킷 복구
          log.add(T.s('{0}/{1}: 성공', [p.name, model]));
          _record(RequestRecord(DateTime.now(), p.id, model, true, sw.elapsedMilliseconds, u0.tokensToday - before));
          final res = RouteResult(text, p, model, log, masked: masked, toolCalls: tools, ms: sw.elapsedMilliseconds);
          if (cacheEnabled) {
            _cache[cacheKey] = res;
            if (_cache.length > 200) _cache.remove(_cache.keys.first);
          }
          return res;
        } on _ApiError catch (e) {
          _record(RequestRecord(DateTime.now(), p.id, model, false, sw.elapsedMilliseconds, 0));
          final u = usageOf(p.id)..lastError = e.message;
          // 죽은 모델(404/400): 같은 업체의 다른 모델로 한 번 자동 교체 재시도
          if ((e.status == 404 || e.status == 400) && !modelRetried) {
            modelRetried = true;
            final alt = await _repickModel(p, model);
            if (alt != null && alt != model) {
              settings.model[p.id] = alt;
              await settings.save();
              log.add(T.s('{0}: 모델 교체 재시도 ({1}→{2})', [p.name, model, alt]));
              model = alt;
              continue;
            }
          }
          if (e.status == 429 || e.status == 402 || e.status >= 500 || e.status == 0) {
            u.cooldownUntil = DateTime.now().add(Duration(seconds: e.status == 429 ? settings.cooldownSec : 60));
          } else if (e.status == 401 || e.status == 403) {
            u.cooldownUntil = DateTime.now().add(const Duration(hours: 6));
          } else if (e.status == 404 || e.status == 400) {
            settings.model.remove(p.id); // 다음엔 다시 고름
            u.cooldownUntil = DateTime.now().add(const Duration(minutes: 5));
          }
          log.add(T.s('{0}/{1}: 실패 {2} {3}', [p.name, model, e.status, e.message]));
          // 서킷 브레이커: 연속 실패가 임계에 닿으면 재시도 폭주를 막기 위해 일시 차단.
          u.consecutiveFailures++;
          if (u.consecutiveFailures >= settings.circuitFailThreshold) {
            u.circuitUntil = DateTime.now().add(Duration(seconds: settings.circuitOpenSec));
            log.add(T.s('{0}: 연속 {1}회 실패 → {2}초 일시 차단(서킷)', [p.name, u.consecutiveFailures, settings.circuitOpenSec]));
          }
          break; // 다음 업체로
        }
      }
    }
    if (codeBlocked) {
      throw NoProviderError(T.s('프로젝트 코드·개발 방식은 외부 AI로 보내지 않도록 보호 중입니다(설정에서 끌 수 있음). 로컬 AI(LM Studio 등)를 연결하거나, 관리 서버가 승인한 업체를 쓰거나, "코드 보호 꺼"라고 하세요.\n{0}', [log.join('\n')]));
    }
    if (hardCapped) {
      throw BudgetError(T.s('예산 하드 상한에 걸려 사용 가능한 AI를 모두 멈췄습니다. 설정에서 상한을 조정하거나 내일 다시 시도하세요.\n{0}', [log.join('\n')]));
    }
    if (strategy.startsWith('frame:')) {
      throw NoProviderError(T.s('선택한 AI 프레임({0})에 지금 쓸 수 있는 AI가 없습니다. 상단 프레임 바에서 반짝이는 연결 아이콘을 눌러 연결하거나 다른 프레임을 고르세요.\n{1}', [frame.label, log.join('\n')]));
    }
    throw NoProviderError(T.s('사용 가능한 AI가 없습니다.\n{0}', [log.join('\n')]));
  }

  /// 죽은 모델 대체용: 현재 모델을 빼고 다시 가장 좋은 모델을 고른다.
  Future<String?> _repickModel(Provider p, String current) async {
    try {
      final ids = (await listModels(p)).where((m) => m != current).toList();
      if (ids.isEmpty) return null;
      return pickBest(ids);
    } catch (_) {
      return null;
    }
  }

  /// 문맥이 너무 길면 오래된 메시지부터 줄인다 (대략 글자 수 기준).
  /// 프롬프트 압축: 시스템 지시는 항상 남기고, 바로 반복된 같은 메시지는 하나로,
  /// 길면 오래된 대화부터 줄이되 앞부분 요약 안내를 남긴다.
  List<ChatMessage> _trim(List<ChatMessage> m, {int maxChars = 60000}) {
    final sys = m.where((x) => x.role == 'system').toList();
    final conv = <ChatMessage>[];
    for (final x in m.where((x) => x.role != 'system')) {
      if (conv.isNotEmpty && conv.last.role == x.role && conv.last.content == x.content && x.raw == null) continue;
      conv.add(x);
    }
    var total = sys.fold<int>(0, (a, x) => a + x.content.length);
    final out = <ChatMessage>[];
    for (final x in conv.reversed) {
      total += x.content.length;
      if (total > maxChars && out.isNotEmpty) break;
      out.insert(0, x);
    }
    final dropped = conv.length - out.length;
    return [
      ...sys,
      if (dropped > 0) ChatMessage('system', '(앞선 대화 $dropped개는 길이 제한으로 생략되었습니다. 남은 대화를 기준으로 이어가세요.)'),
      ...out,
    ];
  }

  /// 업체마다 가장 품질 좋은 모델을 고른다 (/models 조회 후 이름 규칙으로 순위).
  Future<String> _modelFor(Provider p) async {
    if (p.kind == ApiKind.cli) return T.s('구독');
    final chosen = settings.model[p.id];
    if (chosen != null && chosen.isNotEmpty) return chosen;
    if (p.models.isNotEmpty && p.tier != Tier.premium) return p.models.first;
    try {
      final ids = await listModels(p);
      if (ids.isNotEmpty) {
        final best = pickBest(ids);
        settings.model[p.id] = best;
        await settings.save();
        return best;
      }
    } catch (_) {}
    if (p.models.isNotEmpty) return p.models.first;
    return switch (p.id) { 'chatgpt' => 'gpt-5', 'gemini' => 'gemini-2.5-pro', _ => 'auto' };
  }

  static String pickBest(List<String> ids) {
    int score(String id) {
      final s = id.toLowerCase();
      var v = 0;
      final num = RegExp(r'(\d+)(?:[.\-](\d+))?').firstMatch(s);
      if (num != null) v += int.parse(num.group(1)!) * 100 + int.parse(num.group(2) ?? '0').clamp(0, 99);
      if (s.contains('opus') || s.contains('pro') || s.contains('ultra')) v += 50;
      if (s.contains('sonnet')) v += 30;
      for (final bad in ['mini', 'nano', 'lite', 'flash', 'haiku', 'tts', 'audio', 'image', 'embed', 'whisper', 'realtime', 'search', 'transcribe', 'moderation', 'preview', 'instruct', 'vision', 'dall']) {
        if (s.contains(bad)) v -= 80;
      }
      return v;
    }

    final chat = ids.where((i) => !RegExp(r'embed|tts|whisper|dall|moderation|image|audio|transcribe', caseSensitive: false).hasMatch(i)).toList();
    final pool = chat.isEmpty ? ids : chat;
    pool.sort((a, b) => score(b).compareTo(score(a)));
    return pool.first;
  }

  /// 지금 쓸 키: 쿨다운 안 걸린 첫 키, 전부 쉬는 중이면 가장 먼저 풀리는 키.
  String _activeKey(Provider p) {
    final keys = KeyStore.keysFor(p.id);
    if (keys.isEmpty) return p.anonKey ?? '';
    final now = DateTime.now();
    for (final k in keys) {
      final c = _keyCooldown['${p.id}\n$k'];
      if (c == null || now.isAfter(c)) return k;
    }
    keys.sort((a, b) => (_keyCooldown['${p.id}\n$a'] ?? now).compareTo(_keyCooldown['${p.id}\n$b'] ?? now));
    return keys.first;
  }

  void _coolKey(Provider p, String key, Duration d) => _keyCooldown['${p.id}\n$key'] = DateTime.now().add(d);

  bool _hasOtherKey(Provider p, String current) {
    final now = DateTime.now();
    return KeyStore.keysFor(p.id)
        .any((k) => k != current && (_keyCooldown['${p.id}\n$k'] == null || now.isAfter(_keyCooldown['${p.id}\n$k']!)));
  }

  Map<String, String> _headers(Provider p, [String? key]) {
    key ??= _activeKey(p);
    if (p.kind == ApiKind.anthropic) {
      return {'x-api-key': key, 'anthropic-version': '2023-06-01', 'content-type': 'application/json'};
    }
    return {
      'content-type': 'application/json',
      if (key.isNotEmpty) 'authorization': 'Bearer $key',
      'http-referer': 'https://royalboss.app',
      'x-title': 'ROYALBOSS',
    };
  }

  Future<List<String>> listModels(Provider p) async {
    final r = await client.get(Uri.parse('${p.baseUrl}/models'), headers: _headers(p)).timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) throw _ApiError(r.statusCode, 'models');
    final j = jsonDecode(utf8.decode(r.bodyBytes));
    final data = (j is Map ? j['data'] : j) as List? ?? [];
    return data.map((e) => (e is Map ? e['id'] : e).toString()).toList();
  }

  /// 키 확인용 짧은 테스트.
  /// 주기적 키 상태 점검: 키가 있는(또는 키 없는) 켜진 업체의 모델 목록을 가볍게 확인.
  Future<void> healthCheck() async {
    for (final p in candidates().where((p) => p.kind != ApiKind.cli)) {
      final u = usageOf(p.id);
      try {
        await listModels(p);
        u.healthy = true;
      } catch (_) {
        u.healthy = false;
      }
      u.checkedAt = DateTime.now();
    }
  }

  Future<String> testKey(Provider p) async {
    final ids = await listModels(p);
    return T.s('{0}개 모델 확인', [ids.length]);
  }

  /// 임베딩·이미지 등 다른 OpenAI 호환 기능은 지원하는 업체로 그대로 전달 (실패 시 다음 업체).
  Future<(int, String, String)> passThrough(String path, Map<String, dynamic> body) async {
    for (final p in candidates().where((p) => p.kind == ApiKind.openai && skipReason(p) == null)) {
      try {
        final r = await client
            .post(Uri.parse('${p.baseUrl}$path'), headers: _headers(p), body: jsonEncode(body))
            .timeout(const Duration(minutes: 3));
        if (r.statusCode == 200) return (200, utf8.decode(r.bodyBytes), '${p.name}/${body['model'] ?? ''}');
      } catch (_) {}
    }
    return (503, jsonEncode({'error': {'message': T.s('이 기능을 처리할 업체가 없습니다')}}), '');
  }

  /// 요청 본문을 만든다 (업체 종류별). 테스트가 네트워크 없이 검증할 수 있게 공개.
  Map<String, dynamic> requestBody(Provider p, String model, List<ChatMessage> msgs, String? handoff, [Map<String, dynamic>? extra]) {
    final Map<String, dynamic> body;
    if (p.kind == ApiKind.anthropic) {
      // 시스템 지시는 Anthropic의 system 칸으로 (대화 줄에 섞으면 사용자 말로 오해함)
      final sys = [if (handoff != null) handoff, ...msgs.where((m) => m.role == 'system').map((m) => m.content)].join('\n\n');
      body = {
        'model': model,
        'max_tokens': (extra?['max_tokens'] as num?)?.toInt() ?? 4096,
        // 프롬프트 캐싱: 긴 시스템 지시는 캐시 블록으로 보내 반복 호출 비용을 줄인다
        // (cache_control 위치가 틀리면 캐시 읽기 0·쓰기 1.25배 과금 — 경쟁앱 불만).
        if (sys.isNotEmpty)
          'system': sys.length > 1000
              ? [
                  {'type': 'text', 'text': sys, 'cache_control': {'type': 'ephemeral'}}
                ]
              : sys,
        if (extra?['temperature'] != null) 'temperature': extra!['temperature'],
        'messages': [
          for (final m in msgs.where((m) => m.role != 'system')) {'role': m.role == 'assistant' ? 'assistant' : 'user', 'content': m.content}
        ],
      };
    } else {
      // 도구 호출·구조화 출력·온도 등은 그대로 전달
      const pass = ['tools', 'tool_choice', 'response_format', 'temperature', 'top_p', 'max_tokens', 'stop', 'seed'];
      body = {
        'model': model,
        'messages': [
          if (handoff != null) {'role': 'system', 'content': handoff},
          for (final m in msgs) m.raw == null ? {'role': m.role, 'content': m.content} : {...m.raw!, 'content': m.raw!['content'] is String ? m.content : m.raw!['content']},
        ],
        for (final k in pass)
          if (extra?[k] != null) k: extra![k],
      };
    }
    // 요청당 출력 토큰 상한(비용 폭주 방지). 호출자가 직접 지정하지 않았을 때만.
    if (settings.maxOutputTokens > 0 && extra?['max_tokens'] == null) {
      body['max_tokens'] = settings.maxOutputTokens;
    }
    _applyThinking(p, body, extra);
    _applyJson(p, body);
    return body;
  }

  /// 구조화 출력(JSON) 모드. OpenAI 계열만. settings.jsonMode가 켜져 있고
  /// 호출자가 response_format을 직접 안 줬을 때만. OpenAI는 메시지에 'json'이
  /// 없으면 400을 내므로, 없으면 짧은 시스템 지시를 앞에 넣어 준다.
  void _applyJson(Provider p, Map<String, dynamic> body) {
    if (!settings.jsonMode) return;
    if (p.kind == ApiKind.anthropic || p.baseUrl.contains('googleapis')) return;
    if (body.containsKey('response_format')) return;
    body['response_format'] = {'type': 'json_object'};
    final msgs = body['messages'] as List;
    final hasJson = msgs.any((m) => '${(m as Map)['content']}'.toLowerCase().contains('json'));
    if (!hasJson) {
      body['messages'] = <Map<String, dynamic>>[
        {'role': 'system', 'content': '항상 올바른 JSON으로만 답하세요. (Respond only with valid JSON.)'},
        ...msgs.cast<Map>().map((m) => m.cast<String, dynamic>()),
      ];
    }
  }

  /// 추론(생각) 강도를 업체별 파라미터로 넣는다 (settings.thinkingEffort, off면 아무것도 안 함).
  /// 최신 트렌드: Anthropic 적응형 thinking(effort), OpenAI reasoning_effort.
  /// 호출자가 extra로 직접 지정하면 그 값을 우선한다.
  void _applyThinking(Provider p, Map<String, dynamic> body, Map<String, dynamic>? extra) {
    final e = (extra?['thinkingEffort'] as String?) ?? settings.thinkingEffort;
    if (e.isEmpty || e == 'off') return;
    if (p.kind == ApiKind.anthropic) {
      body['thinking'] = {'type': 'adaptive', 'effort': e == 'max' ? 'max' : e};
    } else if (!p.baseUrl.contains('googleapis')) {
      // OpenAI 계열은 low/medium/high. max는 high로.
      body['reasoning_effort'] = e == 'max' ? 'high' : e;
    }
    // Gemini(OpenAI 호환)는 thinking이 실험적이라 지금은 넣지 않음(400 방지).
  }

  /// 메이저 CLI(구독)로 답 한 번 받기. 한도·오류는 다른 업체와 같은 방식으로 다음 AI에 인계된다.
  Future<(String, List<dynamic>?)> _callCli(Provider p, List<ChatMessage> msgs, String? handoff) async {
    final ask = onCliChat;
    if (ask == null) throw _ApiError(0, T.s('이 기기에서는 CLI를 실행할 수 없습니다'));
    String text;
    try {
      text = await ask(p.id.substring(4), cliPrompt(msgs, handoff))
          .timeout(Duration(seconds: settings.requestTimeoutSec * 2), onTimeout: () => throw _ApiError(0, T.s('시간 초과')));
    } on _ApiError {
      rethrow;
    } catch (e) {
      final m = '$e';
      throw _ApiError(RegExp(r'limit|quota|429|credits', caseSensitive: false).hasMatch(m) ? 429 : 0, m.length > 200 ? m.substring(0, 200) : m);
    }
    if (text.trim().isEmpty) throw _ApiError(0, T.s('빈 응답(내용 없음) — 다음 AI로 인계'));
    return (text.trim(), null);
  }

  Future<(String, List<dynamic>?)> _call(Provider p, String model, List<ChatMessage> msgs, String? handoff, [Map<String, dynamic>? extra]) async {
    if (p.kind == ApiKind.cli) return _callCli(p, msgs, handoff);
    final body = requestBody(p, model, msgs, handoff, extra);
    final payload = jsonEncode(body);
    final path = p.kind == ApiKind.anthropic ? '/messages' : '/chat/completions';

    // 429는 키 풀 로테이션으로, 503은 지수 백오프로 재시도 (리셋까지 Retry-After 존중).
    var attempt = 0;
    while (true) {
      final key = _activeKey(p);
      final r = await client
          .post(Uri.parse('${p.baseUrl}$path'), headers: _headers(p, key), body: payload)
          .timeout(Duration(seconds: settings.requestTimeoutSec), onTimeout: () => throw _ApiError(0, T.s('시간 초과')));
      _readLimits(p, r.headers);
      final text = utf8.decode(r.bodyBytes);
      if (r.statusCode == 200) {
        final parsed = _parse(p, text);
        // "자신있게 빈 응답": 200인데 내용도 도구호출도 없으면 작업이 멈춘 것 → 실패로 보고
        // 다음(가장 잘하는) AI로 자동 인계되게 한다. (LiteLLM 'visible stream failures' 참고)
        if (parsed.$1.trim().isEmpty && (parsed.$2 == null || parsed.$2!.isEmpty)) {
          throw _ApiError(0, T.s('빈 응답(내용 없음) — 다음 AI로 인계'));
        }
        return parsed;
      }
      var msg = text.length > 200 ? text.substring(0, 200) : text;
      try {
        final j = jsonDecode(text);
        msg = (j['error']?['message'] ?? j['error'] ?? msg).toString();
      } catch (_) {}
      final retryAfter = int.tryParse(r.headers['retry-after'] ?? '');
      if (r.statusCode == 429) {
        _coolKey(p, key, Duration(seconds: (retryAfter ?? settings.cooldownSec).clamp(1, 3600).toInt()));
        if (_hasOtherKey(p, key) && attempt < 4) {
          attempt++;
          continue; // 같은 업체의 다른 키로 바로 재시도
        }
        throw _ApiError(429, msg);
      }
      if (r.statusCode == 503 && attempt < 2) {
        attempt++;
        await Future<void>.delayed(retryAfter != null && retryAfter <= 5 ? Duration(seconds: retryAfter) : retryBackoff * (1 << attempt));
        continue;
      }
      throw _ApiError(r.statusCode, msg);
    }
  }

  (String, List<dynamic>?) _parse(Provider p, String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    final u = usageOf(p.id);
    if (p.kind == ApiKind.anthropic) {
      final usage = j['usage'] as Map? ?? {};
      final t = ((usage['input_tokens'] ?? 0) as num).toInt() + ((usage['output_tokens'] ?? 0) as num).toInt();
      u
        ..tokensToday += t
        ..tokensMonth += t;
      return (((j['content'] as List?) ?? []).where((c) => c['type'] == 'text').map((c) => c['text']).join(), null);
    }
    final t = ((j['usage']?['total_tokens'] ?? 0) as num).toInt();
    u
      ..tokensToday += t
      ..tokensMonth += t;
    final msg = j['choices']?[0]?['message'] as Map?;
    return ((msg?['content'] ?? '').toString(), msg?['tool_calls'] as List?);
  }

  /// 응답 헤더로 남은 한도를 미리 본다.
  void _readLimits(Provider p, Map<String, String> h) {
    double? ratio(String remK, String limK) {
      final rem = double.tryParse(h[remK] ?? '');
      final lim = double.tryParse(h[limK] ?? '');
      if (rem == null || lim == null || lim <= 0) return null;
      return rem / lim;
    }

    final r = ratio('anthropic-ratelimit-tokens-remaining', 'anthropic-ratelimit-tokens-limit') ??
        ratio('x-ratelimit-remaining-tokens', 'x-ratelimit-limit-tokens') ??
        ratio('x-ratelimit-remaining-requests', 'x-ratelimit-limit-requests');
    final u = usageOf(p.id);
    u.remainingRatio = r;
    final lr = int.tryParse(h['x-ratelimit-limit-requests'] ?? '');
    if (lr != null && lr > 0 && lr < 100000) u.learnedRpm = lr; // 업체가 알려준 분당 한도 학습
    if (r != null && r < (1 - settings.switchAtPercent / 100.0)) {
      // 한도 임박: 초기화될 때까지 잠시 비켜둔다.
      u.cooldownUntil = DateTime.now().add(const Duration(seconds: 60));
    }
  }
}

/// 대화 기록 → CLI에 한 번에 넘길 프롬프트(가장 최근 사용자 말이 맨 끝).
String cliPrompt(List<ChatMessage> msgs, [String? handoff]) {
  final b = StringBuffer();
  if (handoff != null) b.writeln(handoff);
  final prior = msgs.length > 1 ? msgs.sublist(0, msgs.length - 1) : const <ChatMessage>[];
  if (prior.isNotEmpty) {
    b.writeln('[이전 대화]');
    for (final m in prior) {
      b.writeln('${m.role == 'user' ? 'User' : 'Assistant'}: ${m.content}');
    }
    b.writeln('[지금 요청]');
  }
  if (msgs.isNotEmpty) b.write(msgs.last.content);
  return b.toString();
}

class NoProviderError implements Exception {
  NoProviderError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// 예산 하드 상한·루프 가드로 "중지"된 경우 (NoProviderError의 한 종류라
/// 503으로 처리하는 곳은 그대로 잡힌다).
class BudgetError extends NoProviderError {
  BudgetError(super.message);
}

class _ApiError implements Exception {
  _ApiError(this.status, this.message);
  final int status;
  final String message;
}
