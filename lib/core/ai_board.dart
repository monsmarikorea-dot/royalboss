import 'dart:convert';

import 'i18n.dart';
import 'openclaw.dart';
import 'roles.dart';

/// v1.5.6 상단 "AI 지휘판": 지금 어떤 규칙·설정으로 어느 AI를 쓰는지 한눈에 보이는 구조.
///
///   로컬 AI(총괄) ─┬─ 유료: Claude Code · Codex · Gemini   (상위 규칙 + 하위 규칙)
///   둘째 로컬 AI   └─ 무료: FreeLLMapi · 키 연결 업체       (상위 규칙)
///
/// 화면 없이 입력만으로 만드는 순수 로직이라 단위 테스트로 고정한다.
enum BoardTier { top, paid, free }

enum NodeState { on, idle, off }

class BoardNode {
  const BoardNode({
    required this.id,
    required this.name,
    required this.tier,
    required this.role,
    required this.state,
    this.active = false,
    this.rules = 0,
    this.detail = '',
    this.commander = false,
  });
  final String id;
  final String name;
  final BoardTier tier;
  final String role;
  final NodeState state;

  /// 방금 일을 맡은 AI(불이 들어옴).
  final bool active;

  /// 이 AI에 적용되는 규칙 수.
  final int rules;
  final String detail;

  /// v1.5.8 지금 맨 위에서 지휘하는 칸(OpenClaw 또는 로컬 AI 하나).
  final bool commander;
}

/// 지휘판을 그리는 데 필요한 값만 모은 입력(AppState에서 채움).
class BoardInput {
  const BoardInput({
    this.localMain,
    this.localSecond,
    this.localUp = false,
    this.cli = const {},
    this.freeLlmApi = false,
    this.directKeys = 0,
    this.upperRules = 0,
    this.lowerRules = 0,
    this.lastRole,
    this.lastProvider = '',
    this.openclaw = OpenClawState.missing,
    this.openclawCommands = false,
    this.openclawBrain = '',
  });

  /// 총괄 로컬 모델 이름(없으면 아직 설치 전).
  final String? localMain;
  final String? localSecond;
  final bool localUp;

  /// claude/codex/gemini → (설치됨, 로그인됨)
  final Map<String, (bool, bool)> cli;
  final bool freeLlmApi;
  final int directKeys;
  final int upperRules;
  final int lowerRules;
  final TaskRole? lastRole;
  final String lastProvider;

  /// v1.5.8 OpenClaw 게이트웨이 상태·최상위 지휘 여부·두뇌 모델.
  final OpenClawState openclaw;
  final bool openclawCommands;
  final String openclawBrain;
}

class AiBoard {
  static const paidIds = ['claude', 'codex', 'gemini'];
  static const paidNames = {'claude': 'Claude Code', 'codex': 'Codex', 'gemini': 'Gemini'};

  static List<BoardNode> build(BoardInput i) {
    final lp = i.lastProvider.toLowerCase();
    bool hit(String id) => lp.isNotEmpty && lp.contains(id);
    final oc = i.openclawCommands;
    final nodes = <BoardNode>[
      // v1.5.8: 로컬 모델 고르는 줄 맨 앞 = OpenClaw. 고르면 최상위 지휘, 로컬 모델은 그 아래 두뇌·요약.
      BoardNode(
        id: 'openclaw',
        name: 'OpenClaw',
        tier: BoardTier.top,
        role: oc
            ? T.s('최상위 지휘 · 일 나누기 (두뇌: {0})', [i.openclawBrain.isEmpty ? '?' : i.openclawBrain])
            : T.s('누르면 최상위 지휘로 쓸 수 있어요'),
        state: switch (i.openclaw) {
          OpenClawState.up => oc ? NodeState.on : NodeState.idle,
          OpenClawState.missing => NodeState.off,
          _ => NodeState.idle,
        },
        active: oc && lp == OpenClaw.id,
        rules: i.upperRules,
        detail: i.openclaw.name,
        commander: oc,
      ),
      BoardNode(
        id: 'local',
        name: i.localMain ?? T.s('로컬 AI 설치 전'),
        tier: BoardTier.top,
        role: oc ? T.s('OpenClaw 아래 · 대화 요약 · 쉬운 일') : T.s('총괄 · 일 나누기 · 대화 요약'),
        commander: !oc,
        state: i.localMain == null ? NodeState.off : (i.localUp ? NodeState.on : NodeState.idle),
        active: (i.lastRole == TaskRole.local || lp.startsWith('local-')) && lp != OpenClaw.id,
        rules: i.upperRules,
      ),
      if (i.localSecond != null)
        BoardNode(
          id: 'local2',
          name: i.localSecond!,
          tier: BoardTier.top,
          role: T.s('둘째 로컬 AI · 요약·가져오기'),
          state: i.localUp ? NodeState.on : NodeState.idle,
          rules: i.upperRules,
        ),
      for (final id in paidIds)
        BoardNode(
          id: id,
          name: paidNames[id]!,
          tier: BoardTier.paid,
          role: id == 'claude' ? T.s('코드 수정 · 어려운 일') : T.s('검수 · 어려운 일'),
          state: !(i.cli[id]?.$1 ?? false) ? NodeState.off : ((i.cli[id]?.$2 ?? false) ? NodeState.on : NodeState.idle),
          active: (i.lastRole == TaskRole.code || i.lastRole == TaskRole.review) && hit(id),
          // 하위 규칙(규칙지킴이)은 유료 3사에만 붙는다.
          rules: i.upperRules + i.lowerRules,
        ),
      BoardNode(
        id: 'freellmapi',
        name: 'FreeLLMapi',
        tier: BoardTier.free,
        role: T.s('리서치 · 문구 · 이미지 · 간단한 일'),
        state: i.freeLlmApi ? NodeState.on : NodeState.off,
        active: i.lastRole == TaskRole.free && (hit('freellmapi') || i.directKeys == 0),
        rules: i.upperRules,
      ),
      if (i.directKeys > 0)
        BoardNode(
          id: 'direct',
          name: 'Free API',
          tier: BoardTier.free,
          role: T.s('키 연결 업체 {0}곳', [i.directKeys]),
          state: NodeState.on,
          active: i.lastRole == TaskRole.free && !hit('freellmapi'),
          rules: i.upperRules,
        ),
    ];
    return nodes;
  }

  /// 지금 맨 위에서 지휘하는 칸.
  static BoardNode commander(List<BoardNode> nodes) => nodes.firstWhere((n) => n.commander, orElse: () => nodes.first);

  /// 접었을 때 한 줄: "지금: X · 규칙 N · 연결 a/b".
  static String summary(List<BoardNode> nodes) {
    final act = nodes.where((n) => n.active).map((n) => n.name).firstOrNull;
    final on = nodes.where((n) => n.state == NodeState.on).length;
    final rules = nodes.map((n) => n.rules).fold<int>(0, (a, b) => a > b ? a : b);
    return T.s('지금: {0} · 규칙 {1}개 · 연결 {2}/{3}', [act ?? T.s('대기'), rules, on, nodes.length]);
  }
}

/// 세션별 AI 배정(자동/수동). 수동이면 종류마다 로컬·무료·유료 중 하나를 고른다.
/// 위험한 일(지우기·배포·결제 등)은 어떤 배정에서도 유료 코딩 AI에서 내리지 않는다.
class SessionAssign {
  SessionAssign({this.auto = true, Map<String, String>? targets}) : targets = {...defaults, ...?targets};

  static const kinds = ['plan', 'image', 'codeEasy', 'codeHard', 'research'];
  static const choices = ['local', 'free', 'paid'];
  static const defaults = {'plan': 'paid', 'image': 'free', 'codeEasy': 'local', 'codeHard': 'paid', 'research': 'free'};

  final bool auto;
  final Map<String, String> targets;

  static String kindName(String k) => switch (k) {
        'plan' => T.s('기획·중요한 일'),
        'image' => T.s('이미지'),
        'codeEasy' => T.s('쉬운 코딩'),
        'codeHard' => T.s('어려운 코딩'),
        _ => T.s('리서치·문구'),
      };

  static String choiceName(String c) => switch (c) { 'local' => T.s('로컬 AI'), 'free' => T.s('무료 AI'), _ => T.s('유료 AI') };

  static final _plan = RegExp(r'기획|설계|구조\s*잡|방향|plan|design|architect|企画|設計|策划|设计|entwurf|planung', caseSensitive: false);
  static final _image = RegExp(r'이미지|그림|사진|로고|아이콘|image|picture|logo|icon|画像|图片|bild', caseSensitive: false);

  /// 요청 글과 자동 분류 결과로 종류를 고른다.
  static String kindOf(TaskPlan p, String text) {
    if (_image.hasMatch(text)) return 'image';
    if (_plan.hasMatch(text)) return 'plan';
    if (p.role == TaskRole.code || p.role == TaskRole.review) return p.difficulty >= 2 ? 'codeHard' : 'codeEasy';
    return 'research';
  }

  /// 자동이면 분류 그대로(기획만 사용자가 고른 곳으로), 수동이면 고른 곳으로 바꾼다.
  TaskPlan apply(TaskPlan p, String text) {
    if (p.risky) return p;
    final k = kindOf(p, text);
    if (auto && k != 'plan') return p;
    final to = switch (targets[k]) { 'local' => TaskRole.local, 'free' => TaskRole.free, _ => null };
    if (to == null) {
      // 유료로: 코딩·검수는 그대로, 그 밖은 코딩 AI 칸으로.
      return (p.role == TaskRole.code || p.role == TaskRole.review) ? p : p.copyWith(role: TaskRole.code, reason: 'assign:$k');
    }
    return p.copyWith(role: to, reason: 'assign:$k');
  }

  String encode() => jsonEncode({'auto': auto, 'targets': targets});
  static SessionAssign decode(String? raw) {
    if (raw == null || raw.isEmpty) return SessionAssign();
    try {
      final j = (jsonDecode(raw) as Map).cast<String, dynamic>();
      return SessionAssign(auto: j['auto'] != false, targets: ((j['targets'] as Map?) ?? {}).map((k, v) => MapEntry('$k', '$v')));
    } catch (_) {
      return SessionAssign();
    }
  }
}

/// v1.5.7 지휘판 "가지고 놀기": 일 종류 패를 끌어 로컬·무료·유료 칸에 놓으면
/// 바로 이 세션 배정이 바뀌고, 유료 AI 몫과 아끼는 비율(추정)이 바로 보인다.
class AssignPlay {
  /// 보통 개발 세션에서 종류별 일의 비중(추정). 합 1.0.
  static const weights = {'plan': 0.15, 'image': 0.10, 'codeEasy': 0.25, 'codeHard': 0.30, 'research': 0.20};

  /// 유료 토큰 1에 대한 상대 비용(추정): 로컬 0, 무료 0, 유료 1.
  static double _cost(String choice) => choice == 'paid' ? 1.0 : 0.0;

  /// 자동 배정에서 실제로 쓰이는 칸(자동이면 기획만 고른 곳, 나머지는 기본 분류).
  static Map<String, String> effective(SessionAssign a) =>
      {for (final k in SessionAssign.kinds) k: (a.auto && k != 'plan') ? SessionAssign.defaults[k]! : a.targets[k]!};

  /// 모두 유료 AI로 했을 때 대비 유료 몫(0~1).
  static double paidShare(SessionAssign a) {
    final e = effective(a);
    return weights.entries.fold<double>(0, (s, w) => s + w.value * _cost(e[w.key]!));
  }

  /// 모두 유료 AI로 했을 때 대비 아끼는 비율(%) — 추정.
  static int savedPercent(SessionAssign a) => ((1 - paidShare(a)) * 100).round();

  /// 패 하나를 다른 칸으로 옮긴 결과. 옮기면 수동 배정이 된다(기획만 옮기면 자동 유지).
  static SessionAssign move(SessionAssign a, String kind, String to) {
    if (!SessionAssign.kinds.contains(kind) || !SessionAssign.choices.contains(to)) return a;
    final base = effective(a);
    return SessionAssign(auto: a.auto && kind == 'plan', targets: {...(a.auto ? base : a.targets), kind: to});
  }

  /// 미리 만든 묶음.
  static const presets = {
    'save': {'plan': 'paid', 'image': 'free', 'codeEasy': 'local', 'codeHard': 'free', 'research': 'free'},
    'balance': SessionAssign.defaults,
    'quality': {'plan': 'paid', 'image': 'free', 'codeEasy': 'paid', 'codeHard': 'paid', 'research': 'paid'},
  };

  static String presetName(String p) => switch (p) { 'save' => T.s('아껴 쓰기'), 'quality' => T.s('품질 우선'), _ => T.s('균형(기본)') };

  static SessionAssign preset(String p) => p == 'balance'
      ? SessionAssign()
      : SessionAssign(auto: false, targets: Map<String, String>.from(presets[p] ?? SessionAssign.defaults));

  /// 지금 배정이 어느 묶음과 같은지(없으면 null).
  static String? presetOf(SessionAssign a) {
    final e = effective(a);
    for (final p in presets.keys) {
      final m = effective(preset(p));
      if (SessionAssign.kinds.every((k) => m[k] == e[k])) return p;
    }
    return null;
  }
}
