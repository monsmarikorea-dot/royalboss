import 'settings.dart';

/// AI 프레임: 상단 프레임 바에서 고르는 "지금 어떤 AI 구성으로 개발하는가".
///
///  - 슬롯1(메인): 메이저 3사(Claude Code · Gemini · OpenAI) 중 하나, 또는 Free AI.
///  - 슬롯2(동반 Free AI): 메이저를 골랐을 때만 — FreeLLMapi · Ollama · (Free API 켰으면) 직결 키.
///
/// 규칙(사용자 요구 2026-12-22):
///  1. 메이저 + 동반 Free AI → 개발 대부분은 메이저, 리서치·회의·토론·아이디어·간단한 일은 Free AI.
///     동반을 고르지 않으면 메이저만 쓴다.
///  2. 메인이 Free AI면 FreeLLMapi + Ollama를 함께 쓰고 동반 슬롯은 꺼진다.
///     FreeLLMapi가 바닥나고 이 PC에 Ollama가 없으면 관리자 서버의 Ollama로 넘어간다.
///  3. Free API(내장 키·모델 직결)는 기본 꺼짐. FreeLLMapi나 Ollama를 비활성화해야 켤 수 있고,
///     켜면 좌측에 키·모델 메뉴가 보이며 그 키들이 메이저와 직결로 같이 일한다.
///  4. 메인을 아직 고르지 않았으면(빈 값) 예전 자동 라우팅 그대로 동작한다(첫 실행에서도 대화가 됨).
///
/// 이 클래스는 설정만 읽는 순수 로직이다(화면·네트워크 없음) — 규칙을 단위 테스트로 고정한다.
class AiFrame {
  AiFrame(this.settings);
  final Settings settings;

  static const majors = ['claude', 'gemini', 'openai'];
  static const mains = [...majors, 'free'];
  static const companions = ['freellmapi', 'ollama', 'direct'];

  /// 프레임 선택지 → 화면 이름(브랜드명이라 번역하지 않는다).
  static const names = {
    'claude': 'Claude Code',
    'gemini': 'Gemini',
    'openai': 'OpenAI',
    'free': 'Free AI',
    'freellmapi': 'FreeLLMapi',
    'ollama': 'Ollama',
    'direct': 'Free API',
  };

  /// 메이저 → 연동 CLI id (lib/hub/cli.dart 의 cliTools).
  static const cliOf = {'claude': 'claude', 'gemini': 'gemini', 'openai': 'codex'};

  /// 메이저 → 라우터 업체 id (CLI 구독 먼저, 그다음 API 키 직결).
  static const providersOf = {
    'claude': ['cli-claude', 'claude'],
    'gemini': ['cli-gemini', 'gemini'],
    'openai': ['cli-codex', 'chatgpt'],
  };

  /// 프레임이 직접 관리하는 업체 id — 키·모델 화면과 예전 자동 라우팅에는 나오지 않는다.
  static bool managed(String providerId) =>
      providerId.startsWith('cli-') || providerId == 'freellmapi' || providerId == 'admin-ollama';

  String get main => mains.contains(settings.frameMain) ? settings.frameMain : '';
  bool get active => main.isNotEmpty;
  bool get isMajor => majors.contains(main);
  bool get isFree => main == 'free';

  /// 동반 슬롯을 고를 수 있는가 — 메이저를 골랐을 때만.
  bool get companionSelectable => isMajor;

  /// Free API를 켤 수 있는 상태인가 — FreeLLMapi나 Ollama 중 하나라도 비활성화했을 때.
  bool get freeApiCanEnable => !settings.freeLlmApiEnabled || !settings.ollamaEnabled;

  /// Free API가 실제로 켜져 있는가(조건이 깨지면 저장값과 상관없이 꺼진 것으로 본다).
  bool get freeApiActive => settings.freeApiEnabled && freeApiCanEnable;

  /// 좌측 키·모델 메뉴를 보일지.
  bool get keysMenuVisible => freeApiActive;

  /// 동반 선택지가 지금 고를 수 있는 상태인지.
  bool companionAvailable(String c) => switch (c) {
        'freellmapi' => settings.freeLlmApiEnabled,
        'ollama' => settings.ollamaEnabled,
        'direct' => freeApiActive,
        _ => false,
      };

  /// 실제로 적용되는 동반 Free AI ('' = 없음).
  String get companion {
    if (!companionSelectable) return '';
    final c = settings.frameCompanion;
    return companionAvailable(c) ? c : '';
  }

  /// 상단에 항상 보이는 한 줄 요약. 미선택이면 빈 문자열.
  String get label {
    if (!active) return '';
    if (isFree) {
      final parts = [
        if (settings.freeLlmApiEnabled) names['freellmapi']!,
        if (settings.ollamaEnabled) names['ollama']!,
        if (freeApiActive) names['direct']!,
      ];
      return parts.isEmpty ? names['free']! : '${names['free']} (${parts.join(' + ')})';
    }
    final c = companion;
    return c.isEmpty ? names[main]! : '${names[main]} + ${names[c]}';
  }

  List<String> _companionPool(String c) => switch (c) {
        'freellmapi' => const ['freellmapi'],
        'ollama' => const ['local-ollama', 'admin-ollama'],
        'direct' => const ['@direct'],
        _ => const [],
      };

  /// 역할별 업체 선택 순서. 값은 업체 id 또는 '@direct'(내장 무료 키·모델 전체).
  /// role: heavy(개발·메인 작업) | light(리서치·회의·토론·아이디어·간단한 일)
  List<String> pool(String role) {
    if (!active) return const [];
    if (isFree) {
      return [
        'freellmapi',
        'local-ollama',
        if (freeApiActive) '@direct',
        'admin-ollama', // FreeLLMapi가 바닥났고 이 PC에 Ollama가 없을 때의 마지막 보루
      ];
    }
    final major = providersOf[main]!;
    final free = _companionPool(companion);
    if (free.isEmpty) return major; // 동반 없음 → 메이저만
    return role == 'light' ? [...free, ...major] : [...major, ...free];
  }

  static final _lightWords = RegExp(
      r'리서치|조사해|찾아봐|검색|회의|토론|토의|아이디어|브레인스토밍|의견|요약|번역|정리해|설명해|알려줘|뭐야|무엇|어때|추천|비교|'
      r'research|look up|search|meeting|discuss|debate|brainstorm|idea|summar|translat|explain|what is|recommend|compare|'
      r'調査|会議|討論|アイデア|要約|翻訳|调研|会议|讨论|想法|摘要|翻译|recherch|besprech|diskut|idee|zusammenfass|übersetz',
      caseSensitive: false);
  static final _heavyWords = RegExp(
      r'코드|코딩|구현|개발|빌드|버그|수정해|고쳐|리팩터|테스트|배포|컴파일|함수|클래스|커밋|에러|오류|스크립트|'
      r'\bcode\b|implement|develop|build|bug|fix|refactor|test|deploy|compile|function|class|commit|error|script|'
      r'コード|実装|開発|バグ|修正|代码|实现|开发|修复|entwickl|fehler|beheb',
      caseSensitive: false);

  /// 메시지가 어느 역할인지. 개발 낱말이 있으면 heavy가 이긴다.
  /// 그 밖에 가벼운 낱말이 있거나, 코드가 없는 짧은 한마디면 light.
  static String classify(String text) {
    final t = text.trim();
    if (t.contains('```') || _heavyWords.hasMatch(t)) return 'heavy';
    if (_lightWords.hasMatch(t)) return 'light';
    return t.length <= 40 ? 'light' : 'heavy';
  }

  // ───── 바꾸기 (불변식 유지) ─────

  void selectMain(String id) {
    settings.frameMain = mains.contains(id) ? id : '';
  }

  /// 같은 것을 다시 누르면 해제.
  void selectCompanion(String id) {
    if (!companionSelectable) return;
    settings.frameCompanion = (settings.frameCompanion == id || !companions.contains(id)) ? '' : id;
  }

  /// Free API 켜기/끄기. 켤 수 없는 상태면 false.
  bool setFreeApi(bool on) {
    if (on && !freeApiCanEnable) return false;
    settings.freeApiEnabled = on;
    return true;
  }
}
