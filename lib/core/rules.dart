import 'dart:convert';

import 'package:crypto/crypto.dart';

/// 상위 규칙(ROYALBOSS 전체)·하위 규칙(유료 3사 전용) 자동 정리.
///
/// 프로그램만으로 정리한다(유료 토큰 0): 글자·뜻이 같은 줄은 하나로, 거의 같은 줄은 숫자·금지어를
/// 잃지 않을 때만 하나로 합친다. 뜻이 부딪히는 줄은 지우지 않고 관리자에게 보여 준다.
/// 원문은 따로 늘 보관하고(서버), 정리본이 원문의 숫자·금지어를 빠뜨리면 정리를 적용하지 않는다.
class RuleTidy {
  RuleTidy(this.rules, this.removed, this.conflicts, {this.safe = true});
  final List<String> rules;
  /// (지운 줄, 이유, 남긴 줄)
  final List<(String, String, String)> removed;
  /// (줄 A, 줄 B, 설명) — A가 상위 규칙이면 설명에 "상위 우선".
  final List<(String, String, String)> conflicts;
  /// 정리본이 원문의 숫자·금지어를 모두 지녔는가(아니면 원문을 그대로 쓴다).
  final bool safe;
}

class RuleBook {
  /// 붙여 넣은 글을 규칙 줄로 나눈다(글머리표·번호 떼기, 빈 줄 버리기).
  static List<String> split(String text) => [
        for (final l in text.split(RegExp(r'\r?\n')))
          if (l.replaceFirst(RegExp(r'^\s*(?:[-*•·]|\d+[.)]|\(\d+\))\s*'), '').trim() case final t when t.isNotEmpty) t,
      ];

  /// 비교용: 대소문자·띄어쓰기·문장부호를 무시한다.
  static String norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[\s\p{P}\p{S}]+', unicode: true), '');

  static Set<String> _grams(String s) {
    final n = norm(s);
    if (n.length < 2) return {n};
    return {for (var i = 0; i < n.length - 1; i++) n.substring(i, i + 2)};
  }

  /// 두 줄이 얼마나 같은 글자로 이뤄졌나(0~1).
  static double similarity(String a, String b) {
    final x = _grams(a), y = _grams(b);
    if (x.isEmpty || y.isEmpty) return 0;
    return x.intersection(y).length / x.union(y).length;
  }

  static final _num = RegExp(r'\d+(?:[.,:]\d+)*');
  static Set<String> numbers(String s) => {for (final m in _num.allMatches(s)) m.group(0)!};

  // 금지·부정 표현(한·영). 이 말이 있는 줄과 없는 줄이 비슷한 대상을 말하면 서로 부딪힐 수 있다.
  static final _neg = RegExp(r'(말\s*것|말아|마라|마세요|금지|않|안\s*(?:함|한다|된다|됨)|하지\s*마|못\s*하|없이|never|don.?t|do not|must not|forbid|no\s)', caseSensitive: false);
  static final _forbid = RegExp(r'(금지|절대|반드시|무조건|필수|예외\s*없|never|always|must)', caseSensitive: false);
  static bool negative(String s) => _neg.hasMatch(s);
  static Set<String> strongWords(String s) => {for (final m in _forbid.allMatches(s)) m.group(0)!.replaceAll(' ', '')};

  /// B를 지우고 A만 남겨도 되는가: B의 숫자·강한 말(금지·필수 등)이 A에 다 있어야 한다.
  static bool covers(String a, String b) => numbers(a).containsAll(numbers(b)) && strongWords(a).containsAll(strongWords(b)) && negative(a) == negative(b);

  /// 정리. [higher]는 상위 규칙(하위 규칙을 정리할 때 부딪힘 확인용, 상위가 우선).
  static RuleTidy tidy(List<String> input, {List<String> higher = const [], double near = 0.8, double related = 0.45}) {
    final out = <String>[];
    final removed = <(String, String, String)>[];
    for (final r0 in input) {
      final r = r0.trim();
      if (r.isEmpty) continue;
      final n = norm(r);
      final same = out.where((k) => norm(k) == n).firstOrNull;
      if (same != null) {
        removed.add((r, '같은 규칙', same));
        continue;
      }
      // 거의 같은 줄: 숫자·강한 말을 잃지 않는 쪽 하나만 남긴다(긴 쪽 우선).
      var merged = false;
      for (var i = 0; i < out.length; i++) {
        final k = out[i];
        if (similarity(k, r) < near) continue;
        if (covers(k, r) && k.length >= r.length) {
          removed.add((r, '거의 같은 규칙', k));
          merged = true;
        } else if (covers(r, k)) {
          removed.add((k, '거의 같은 규칙', r));
          out[i] = r;
          merged = true;
        }
        if (merged) break;
      }
      if (!merged) out.add(r);
    }
    final conflicts = <(String, String, String)>[];
    for (var i = 0; i < out.length; i++) {
      for (var j = i + 1; j < out.length; j++) {
        if (_clash(out[i], out[j], related)) conflicts.add((out[i], out[j], '뜻이 부딪힐 수 있음'));
      }
      for (final h in higher) {
        if (_clash(h, out[i], related)) conflicts.add((h, out[i], '상위 규칙과 부딪힘 → 상위 우선'));
      }
    }
    // 마지막 확인: 원문의 숫자·강한 말이 정리본 어딘가에 남아 있는가.
    final allNums = {for (final r in input) ...numbers(r)};
    final allStrong = {for (final r in input) ...strongWords(r)};
    final keptNums = {for (final r in out) ...numbers(r)};
    final keptStrong = {for (final r in out) ...strongWords(r)};
    final safe = keptNums.containsAll(allNums) && keptStrong.containsAll(allStrong);
    if (!safe) {
      final orig = [for (final r in input) if (r.trim().isNotEmpty) r.trim()];
      return RuleTidy(orig, const [], conflicts, safe: false);
    }
    return RuleTidy(out, removed, conflicts);
  }

  static bool _clash(String a, String b, double related) => negative(a) != negative(b) && similarity(a, b) >= related;

  /// 정리 전후 차이(한 화면 표시용): (줄, '+' 새로 / '-' 빠짐 / ' ' 그대로).
  static List<(String, String)> diff(List<String> before, List<String> after) => [
        for (final b in before) (b, after.contains(b) ? ' ' : '-'),
        for (final a in after)
          if (!before.contains(a)) (a, '+'),
      ];

  /// 배포용 버전 값(규칙 내용이 같으면 같다).
  static String version(List<String> upper, List<String> lower) =>
      sha256.convert(utf8.encode(jsonEncode([upper, lower]))).toString().substring(0, 12);

  /// 유료 AI에 붙이는 머리말. 규칙이 없으면 빈 문자열(토큰을 쓰지 않는다).
  static String preamble(List<String> upper, List<String> lower) {
    if (upper.isEmpty && lower.isEmpty) return '';
    final b = StringBuffer('[ROYALBOSS 규칙 — 반드시 지킬 것. 상위 규칙이 하위 규칙보다 우선]\n');
    for (final r in upper) {
      b.writeln('- $r');
    }
    if (lower.isNotEmpty) {
      b.writeln('[하위 규칙(유료 AI 전용)]');
      for (final r in lower) {
        b.writeln('- $r');
      }
    }
    return '$b\n';
  }
}
