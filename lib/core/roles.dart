import 'i18n.dart';

/// v1.5.1 역할 5칸. 총괄은 ROYALBOSS 자신이고, 나머지 네 칸에 일을 처음부터 나눠 맡긴다.
/// - local: PC의 로컬 AI(작업 분류, 긴 로그·문서 요약, 1차 오류 분석; 유료 토큰 0)
/// - free: 무료 실무(리서치, 데이터·문서 생성, 간단한 일)
/// - code: Claude Code 등 코딩 AI(코드 고치는 권한은 이 칸 하나). 위험한 일도 처음부터 여기로.
/// - review: 검수(작업한 모델과 다른 계열이 지시서·결과가 맞는지 판정)
enum TaskRole { local, free, code, review }

class TaskPlan {
  const TaskPlan(this.role, this.difficulty, {this.risky = false, this.reason = '', this.byLocalAi = false});
  final TaskRole role;

  /// 1 쉬움 · 2 보통 · 3 어려움
  final int difficulty;

  /// 지우기·배포·결제·비밀번호처럼 되돌리기 어렵거나 위험한 일.
  final bool risky;
  final String reason;

  /// 로컬 AI가 난이도를 다시 판정했는지(낱말 규칙으로 못 정한 경우만).
  final bool byLocalAi;

  /// 프레임 풀 이름: 코딩·위험은 메이저 먼저(heavy), 검수는 다른 계열 메이저 먼저(review), 나머지는 무료 먼저(light), 로컬은 로컬 AI 먼저.
  String get frameRole => switch (role) { TaskRole.local => 'local', TaskRole.free => 'light', TaskRole.review => 'review', TaskRole.code => 'heavy' };

  String get label => roleName(role);

  static String roleName(TaskRole r) => switch (r) {
        TaskRole.local => T.s('로컬 AI'),
        TaskRole.free => T.s('무료 실무'),
        TaskRole.code => T.s('코딩 AI'),
        TaskRole.review => T.s('검수'),
      };

  TaskPlan copyWith({TaskRole? role, int? difficulty, bool? byLocalAi, String? reason}) =>
      TaskPlan(role ?? this.role, difficulty ?? this.difficulty, risky: risky, reason: reason ?? this.reason, byLocalAi: byLocalAi ?? this.byLocalAi);

  @override
  String toString() => 'TaskPlan(${role.name}, $difficulty, risky: $risky, $reason)';
}

/// 요청을 처음부터 난이도·위험도로 나눈다. 먼저 프로그램(낱말 규칙, 토큰 0)으로 정하고,
/// 규칙으로 못 정한 애매한 요청만 로컬 AI에 난이도를 묻는다. 위험한 일은 어떤 경우에도 낮추지 않는다.
class RoleClassifier {
  static final _risky = RegExp(
      r'삭제|지워|지우기|초기화|포맷|배포|운영\s*서버|프로덕션|결제|환불|송금|비밀번호|비번|권한\s*(변경|부여)|키\s*(교체|변경)|강제\s*푸시|마이그레이션|'
      r'rm\s+-rf|drop\s+table|truncate|force[\s-]?push|\bdeploy|production|\bprod\b|payment|refund|password|credential|secret|migrat|delete|wipe|'
      r'削除|本番|決済|パスワード|删除|生产|支付|密码|lösch|produktiv|zahlung|passwort',
      caseSensitive: false);
  static final _code = RegExp(
      r'코드|코딩|구현|개발|빌드|버그|수정해|고쳐|리팩터|테스트|컴파일|함수|클래스|커밋|에러|오류\s*고|스크립트|'
      r'\bcode\b|implement|develop|build|bug|fix|refactor|test|compile|function|class|commit|script|'
      r'コード|実装|開発|バグ|修正|代码|实现|开发|修复|entwickl|beheb',
      caseSensitive: false);
  static final _review = RegExp(r'검수|검토해|리뷰|맞는지\s*확인|\breview\b|verify|レビュー|审查|prüf', caseSensitive: false);
  static final _local = RegExp(
      r'요약|로그|분류|오류\s*분석|원인\s*분석|정리해|summar|\blogs?\b|classif|triage|要約|ログ|分類|摘要|日志|分类|zusammenfass|protokoll',
      caseSensitive: false);
  static final _free = RegExp(
      r'리서치|조사해|찾아봐|검색|회의|토론|아이디어|브레인스토밍|의견|번역|설명해|알려줘|뭐야|무엇|어때|추천|비교|문서|글\s*써|작성해|이름|대사|이미지|'
      r'research|look up|search|meeting|discuss|brainstorm|idea|translat|explain|what is|recommend|compare|write|draft|name|image|'
      r'調査|会議|アイデア|翻訳|调研|会议|想法|翻译|recherch|idee|übersetz',
      caseSensitive: false);

  /// 낱말 규칙만으로 나누기(토큰 0). [hasLocal]이 false면 로컬 칸 일은 무료 실무로.
  /// 낱말로 못 정했으면 reason이 'unsure'.
  static TaskPlan classify(String text, {bool hasLocal = false}) {
    final t = text.trim();
    final long = t.length > 400;
    if (_risky.hasMatch(t)) return const TaskPlan(TaskRole.code, 3, risky: true, reason: 'risky');
    if (t.contains('```') || _code.hasMatch(t)) return TaskPlan(TaskRole.code, long ? 3 : 2, reason: 'code');
    if (_review.hasMatch(t)) return const TaskPlan(TaskRole.review, 2, reason: 'review');
    if (_local.hasMatch(t)) return TaskPlan(hasLocal ? TaskRole.local : TaskRole.free, 1, reason: 'local');
    if (_free.hasMatch(t)) return TaskPlan(TaskRole.free, long ? 2 : 1, reason: 'free');
    if (t.length <= 40) return const TaskPlan(TaskRole.free, 1, reason: 'short');
    return TaskPlan(TaskRole.free, long ? 2 : 1, reason: 'unsure');
  }

  /// 로컬 AI에 보낼 짧은 질문(대답은 숫자 하나).
  static String localPrompt(String text) {
    final t = text.length > 1200 ? text.substring(0, 1200) : text;
    return 'Rate how hard this request is for an AI assistant. Reply with ONE digit only: '
        '1 = easy chat/answer, 2 = normal writing or research, 3 = needs code changes or careful expert work.\n\nRequest:\n$t';
  }

  /// 로컬 AI 대답에서 1~3 숫자를 읽는다. 못 읽으면 null.
  static int? parseDifficulty(String? reply) {
    final m = RegExp(r'[123]').firstMatch(reply ?? '');
    return m == null ? null : int.parse(m.group(0)!);
  }

  /// 애매한 요청('unsure')만 로컬 AI 판정으로 고친다. 로컬 AI가 3이라고 하면 처음부터 코딩 AI로.
  /// 로컬 AI가 없거나 실패하면 규칙 결과를 그대로 쓴다(일은 멈추지 않음).
  static Future<TaskPlan> refine(TaskPlan plan, String text, Future<String?> Function(String prompt)? askLocal) async {
    if (plan.reason != 'unsure' || askLocal == null) return plan;
    int? d;
    try {
      d = parseDifficulty(await askLocal(localPrompt(text)));
    } catch (_) {
      d = null;
    }
    if (d == null) return plan;
    return plan.copyWith(role: d >= 3 ? TaskRole.code : TaskRole.free, difficulty: d, byLocalAi: true, reason: 'local-ai');
  }
}
