/// 개인정보 차단기. 무료·외부 API로 나가는 글에서 개인정보를 찾아 가린다.
/// Claude Code, Gemini CLI, Codex CLI 로 가는 명령에는 적용하지 않는다.
class PiiFinding {
  PiiFinding(this.kind, this.count);
  final String kind;
  final int count;
}

class PiiGuard {
  // 숫자 사이 구분자: 공백·점·하이픈·가운뎃점. 앞뒤가 숫자면 다른 수의 일부이므로 잡지 않는다.
  static const _sep = r'[\s.\-·]?';
  static const _nb = r'(?<!\d)'; // 앞이 숫자가 아님
  static const _na = r'(?!\d)'; // 뒤가 숫자가 아님
  static const _region = '서울|부산|대구|인천|광주|대전|울산|세종|경기|강원|충북|충남|전북|전남|경북|경남|제주|충청|전라|경상';

  static final Map<String, RegExp> _rules = {
    'API 키': RegExp(
        r'(?:sk-ant-[A-Za-z0-9_\-]{20,}|sk-[A-Za-z0-9_\-]{16,}|gsk_[A-Za-z0-9]{20,}|AIza[A-Za-z0-9_\-]{30,}|nvapi-[A-Za-z0-9_\-]{20,}'
        r'|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|hf_[A-Za-z0-9]{20,}|xox[abprs]-[A-Za-z0-9\-]{10,}|AKIA[0-9A-Z]{16}'
        r'|eyJ[A-Za-z0-9_\-]{8,}\.[A-Za-z0-9_\-]{8,}\.[A-Za-z0-9_\-]{6,}|Bearer\s+[A-Za-z0-9._\-]{16,}'
        r'|(?:api[_\- ]?key|access[_\- ]?token|secret(?:[_\- ]?key)?|token)\s*[:=]\s*\S{8,})',
        caseSensitive: false),
    '주민등록번호': RegExp('$_nb\\d{2}(?:0[1-9]|1[0-2])(?:0[1-9]|[12]\\d|3[01])\\s?[\\-.·\\s]?\\s?[1-8][\\d*]{6}$_na'),
    '카드번호': RegExp('$_nb(?:3[47]\\d{2}$_sep\\d{6}$_sep\\d{5}|(?:\\d{4}$_sep){3}\\d{1,4})$_na'),
    '전화번호': RegExp('(?:\\+?82$_sep\\(?0?|$_nb\\(?0)1[016789]\\)?$_sep\\d{3,4}$_sep\\d{4}$_na'),
    '유선전화': RegExp('$_nb\\(?0(?:2|[3-6][1-5]|70|50\\d?)\\)?$_sep\\d{3,4}$_sep\\d{4}$_na'),
    '이메일': RegExp(r'(?<![\w.+\-가-힣])[\w.+\-가-힣]+@[\w\-가-힣]+(?:\.[\w\-가-힣]+)+|(?<![\w.+\-])[\w.+\-]+\s+(?:at|골뱅이)\s+[\w\-]+\s+(?:dot|점)\s+[a-z]{2,}\b', caseSensitive: false),
    '운전면허번호': RegExp('$_nb\\d{2}-\\d{2}-\\d{6}-\\d{2}$_na'),
    '계좌번호': RegExp('$_nb\\d{2,6}-\\d{2,6}-\\d{2,8}(?:-\\d{1,4})?$_na|(?:은행|뱅크|농협|수협|신협|우체국|새마을금고|증권|계좌)[^\\d\\n]{0,12}\\d[\\d\\- ]{8,18}\\d'),
    '여권번호': RegExp(r'\b[A-Z](?:\d{8}|\d{3}[A-Z]\d{4})\b'),
    '차량번호': RegExp('$_nb\\d{2,3}[가-힣]\\s?\\d{4}$_na'),
    '생년월일': RegExp(r'(?:19|20)\d{2}\s*년\s*\d{1,2}\s*월\s*\d{1,2}\s*일\s*생|(?:생년월일|생일|date of birth|dob)[^\d\n]{0,8}\d[\d.\-/년월일 ]{4,12}', caseSensitive: false),
    '비밀번호': RegExp(
        r'(?:비밀\s?번호|비번|패스워드|암호|핀\s?번호|password|passwd|pwd|passcode)(?:\s*(?:는|은|:|=|is)\s*|\s+)(?=[^\s가-힣]*[A-Za-z0-9])[^\s가-힣]{4,}',
        caseSensitive: false),
    '주소': RegExp('(?:(?:$_region)[가-힣]*\\s+)?(?<![가-힣])[가-힣]{1,}(?:시|군|구)\\s+(?:[가-힣]{1,}(?:시|군|구)\\s+)?[가-힣0-9]{1,}(?:로|길|동|읍|면|리|가)\\s?\\d+(?:-\\d+)?(?:번길\\s?\\d+(?:-\\d+)?)?'
        '(?:[,\\s]+[가-힣A-Za-z0-9]*\\s?\\d+동)?(?:\\s?\\d+호)?|$_nb\\d{1,4}동\\s?\\d{1,4}호'),
    'IP 주소': RegExp('$_nb(?:\\d{1,3}\\.){3}\\d{1,3}$_na'),
    // 위 형식에 안 맞아도 10자리 이상 숫자 덩어리는 식별번호(계좌·주민·보험증 등)일 수 있어 가린다.
    '식별번호': RegExp('$_nb\\d{10,}$_na|$_nb\\d-\\d{10}$_na'),
  };

  /// 전각 숫자·기호를 반각으로 바꾼다(０１０－… 같은 표기로 빠져나가지 못하게).
  static String normalize(String text) {
    if (!text.runes.any((r) => r >= 0xFF01 && r <= 0xFF5E)) return text;
    return String.fromCharCodes(text.runes.map((r) => r >= 0xFF01 && r <= 0xFF5E ? r - 0xFEE0 : r));
  }

  static List<PiiFinding> scan(String text) {
    var t = normalize(text);
    final out = <PiiFinding>[];
    // 앞 규칙이 잡은 부분은 지우고 다음 규칙을 본다(같은 숫자를 두 종류로 세지 않게).
    _rules.forEach((k, r) {
      final n = r.allMatches(t).length;
      if (n > 0) {
        out.add(PiiFinding(k, n));
        t = t.replaceAll(r, ' [x] ');
      }
    });
    return out;
  }

  // 내용이 아니라 형식을 정하는 값(가리면 요청이 깨진다).
  static const _structural = {'role', 'type', 'id', 'tool_call_id', 'call_id', 'name', 'detail', 'media_type', 'mime_type'};

  /// 중첩된 요청 조각(여러 부분으로 된 내용·도구 호출 인자 등) 안의 글자를 모두 모은다(검사용).
  static String flatten(Object? v) {
    final b = StringBuffer();
    void walk(Object? x, [String key = '']) {
      if (x is String) {
        if (!_structural.contains(key) && !x.startsWith('data:')) b.writeln(x);
      } else if (x is Map) {
        x.forEach((k, val) => walk(val, '$k'));
      } else if (x is List) {
        for (final e in x) {
          walk(e, key);
        }
      }
    }

    walk(v);
    return b.toString();
  }

  /// 중첩된 요청 조각 안의 모든 글자를 가린다(형식 값과 첨부 데이터는 그대로).
  static Object? maskDeep(Object? v, [String key = '']) {
    if (v is String) return _structural.contains(key) || v.startsWith('data:') ? v : mask(v);
    if (v is Map) return <String, dynamic>{for (final e in v.entries) '${e.key}': maskDeep(e.value, '${e.key}')};
    if (v is List) return [for (final e in v) maskDeep(e, key)];
    return v;
  }

  /// 찾은 개인정보를 [가림:종류] 로 바꾼다.
  static String mask(String text) {
    var t = normalize(text);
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
