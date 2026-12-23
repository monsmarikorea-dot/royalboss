/// 개인정보 차단기. 무료·외부 API로 나가는 글에서 개인정보를 찾아 가린다.
/// Claude Code, Gemini CLI, Codex CLI 로 가는 명령에는 적용하지 않는다.
class PiiFinding {
  PiiFinding(this.kind, this.count);
  final String kind;
  final int count;
}

class PiiGuard {
  static final Map<String, RegExp> _rules = {
    '주민등록번호': RegExp(r'\b\d{6}\s?-\s?[1-8]\d{6}\b'),
    '외국인등록번호': RegExp(r'\b\d{6}\s?-\s?[5-8]\d{6}\b'),
    '카드번호': RegExp(r'\b(?:\d{4}[\s-]?){3}\d{4}\b'),
    '전화번호': RegExp(r'(?:\+82[\s-]?|\b0)1[016789][\s-]?\d{3,4}[\s-]?\d{4}\b'),
    '유선전화': RegExp(r'\b0(?:2|[3-6][1-5])[\s-]?\d{3,4}[\s-]?\d{4}\b'),
    '이메일': RegExp(r'\b[\w.+-]+@[\w-]+\.[\w.-]+\b'),
    '계좌번호': RegExp(r'\b\d{2,6}-\d{2,6}-\d{2,8}\b'),
    '여권번호': RegExp(r'\b[MSROD]\d{8}\b'),
    'API 키': RegExp(r'\b(?:sk-[A-Za-z0-9_\-]{16,}|gsk_[A-Za-z0-9]{20,}|AIza[A-Za-z0-9_\-]{30,}|nvapi-[A-Za-z0-9_\-]{20,}|sk-ant-[A-Za-z0-9_\-]{20,})'),
    '운전면허번호': RegExp(r'\b\d{2}-\d{2}-\d{6}-\d{2}\b'),
    '비밀번호': RegExp(r'(?:비밀\s?번호|패스워드|암호|password|passwd|pwd)\s*(?:는|은|:|=)\s*\S+', caseSensitive: false),
    '주소': RegExp(r'[가-힣]{2,}(?:특별시|광역시|특별자치시|도|시)\s+[가-힣]{1,}(?:시|군|구)\s+[가-힣0-9]{1,}(?:로|길|동|읍|면)(?:\s?\d+(?:-\d+)?(?:번길)?)?(?:\s?\d+(?:-\d+)?)?'),
    'IP 주소': RegExp(r'\b(?:\d{1,3}\.){3}\d{1,3}\b'),
  };

  static List<PiiFinding> scan(String text) {
    final out = <PiiFinding>[];
    _rules.forEach((k, r) {
      final n = r.allMatches(text).length;
      if (n > 0) out.add(PiiFinding(k, n));
    });
    return out;
  }

  /// 찾은 개인정보를 [가림:종류] 로 바꾼다.
  static String mask(String text) {
    var t = text;
    _rules.forEach((k, r) => t = t.replaceAll(r, '[가림:$k]'));
    return t;
  }
}

/// 프로젝트 코드·개발 방식 감지기.
/// "프로젝트 코드 보호"가 켜져 있을 때, 코드/소스로 보이는 내용이 외부(클라우드) AI로
/// 나가지 않게 막는 데 쓴다. 평범한 대화는 걸리지 않도록 신호가 충분할 때만 true.
class CodeGuard {
  static final _fence = RegExp(r'```|~~~'); // 코드 블록
  static final _diff = RegExp(r'^[+-]{1,3}\s|\bdiff --git\b|@@ ', multiLine: true);
  static final _indicators = <RegExp>[
    RegExp(r'\b(import|#include|using|require|package|from)\b'),
    RegExp(r'\b(class|def|function|func|void|public|private|static|const|let|var|return|async|await|extends|implements|interface|struct|enum)\b'),
    RegExp(r'=>|::|->|&&|\|\||==|!=|\+=|;\s*$', multiLine: true),
    RegExp(r'[\w./\\-]+\.(dart|kts|gradle|py|js|ts|tsx|jsx|java|kt|cs|cpp|cc|hpp|h|go|rs|rb|php|swift|sql|ya?ml|json|sh|bat|ps1|xml|html|css)\b', caseSensitive: false),
    RegExp(r'[{}][\s\S]*[{}]'), // 중괄호 블록
    RegExp(r'^\s{2,}\S', multiLine: true), // 들여쓰기된 줄(코드 흔함)
  ];

  /// 코드 블록·diff 가 있거나, 코드 신호가 2가지 이상 겹치면 코드로 본다.
  static bool looksLikeProjectCode(String text) {
    if (_fence.hasMatch(text) || _diff.hasMatch(text)) return true;
    var hits = 0;
    for (final r in _indicators) {
      if (r.hasMatch(text)) hits++;
      if (hits >= 2) return true;
    }
    return false;
  }
}
