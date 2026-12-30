/// v1.5.3 대화 요약 보관함: 채팅 원문과 요약본을 "모델과 상관없는" 공통 형식으로 저장한다.
///
/// - 요약 모델은 채팅으로 언제든 바꾼다("요약 모델 qwen3.5:9b로 바꿔"). 바꿔도 원문·기존 요약본은 그대로 남는다.
/// - 요약본마다 만든 모델·날짜·덮은 범위를 기록한다.
/// - 규칙·결정 같은 문장은 요약하지 않고 "원문 고정 구역"에 그대로 둔다.
/// - 보내기 전 확인 4단계: ①잘림 확인 ②프로그램 대조 ③원문 고정 구역 붙이기 ④로컬 AI 대조(저사양은 ①~③만).
/// 여기는 계산·저장 형식만. 모델 호출은 [Summarizer] 콜백으로 받는다(테스트에서 가짜로 바꿈).
library;

import 'dart:convert';

import 'models.dart';

class ChatSummary {
  ChatSummary({required this.text, required this.model, required this.upTo, required this.covered, DateTime? at, this.checks = const []})
      : at = at ?? DateTime.now();
  final String text;
  final String model; // 만든 모델(예: local-ollama:gemma4:12b). 모델이 바뀌어도 그대로 남는다.
  final DateTime upTo; // 이 시각까지의 대화를 덮는다
  final int covered; // 덮은 메시지 수(누적)
  final DateTime at;
  final List<String> checks; // 통과한 확인 단계 기록

  Map<String, dynamic> toJson() =>
      {'text': text, 'model': model, 'upTo': upTo.toIso8601String(), 'covered': covered, 'at': at.toIso8601String(), 'checks': checks};
  static ChatSummary fromJson(Map j) => ChatSummary(
        text: '${j['text'] ?? ''}',
        model: '${j['model'] ?? ''}',
        upTo: DateTime.tryParse('${j['upTo']}') ?? DateTime.fromMillisecondsSinceEpoch(0),
        covered: (j['covered'] as num?)?.toInt() ?? 0,
        at: DateTime.tryParse('${j['at']}'),
        checks: [for (final c in (j['checks'] as List? ?? const [])) '$c'],
      );
}

/// 요약 모델 호출 결과. promptTokens는 모델이 실제로 읽은 토큰 수(잘림 확인용, 모르면 -1).
class SummarizeResult {
  const SummarizeResult(this.text, {this.promptTokens = -1});
  final String text;
  final int promptTokens;
}

typedef Summarizer = Future<SummarizeResult?> Function(String prompt, {required int ctx});

class ChatMemory {
  ChatMemory();

  final List<ChatSummary> summaries = [];
  static const maxSummaries = 50; // 오래된 요약본은 [archiveOverflow]로 파일 보관함에 넘긴다
  static const keepRecent = 12; // 요약하지 않고 그대로 보내는 최근 메시지 수
  static const summarizeAfter = 30; // 요약 안 된 메시지가 이만큼 쌓이면 한가할 때 요약

  ChatSummary? get latest => summaries.isEmpty ? null : summaries.last;

  String encode() => jsonEncode([for (final s in summaries) s.toJson()]);
  void decode(String? raw) {
    summaries.clear();
    if (raw == null || raw.isEmpty) return;
    try {
      summaries.addAll((jsonDecode(raw) as List).map((e) => ChatSummary.fromJson(e as Map)));
    } catch (_) {}
  }

  /// 넘친 오래된 요약본을 떼어 돌려준다(호출부가 파일에 덧붙임). 최신 요약본은 항상 남는다.
  List<ChatSummary> archiveOverflow() {
    if (summaries.length <= maxSummaries) return const [];
    final n = summaries.length - maxSummaries;
    final out = summaries.sublist(0, n);
    summaries.removeRange(0, n);
    return out;
  }

  // ───── 원문 고정 구역 ─────
  static final _rule = RegExp(
      r'규칙|반드시|금지|절대|꼭\s|항상|결정|확정|하지\s*마|말\s*것|필수|예외\s*없|\bmust\b|\bnever\b|\balways\b|\bdo not\b|\bdon.t\b',
      caseSensitive: false);

  /// 사용자 말 가운데 규칙·결정 문장은 요약하지 않고 원문 그대로 둔다(최근 것 우선, 최대 [max]자).
  static List<String> pinned(List<ChatMessage> msgs, {int max = 3000}) {
    final out = <String>[];
    var len = 0;
    for (final m in msgs.reversed) {
      if (m.system || m.role != 'user') continue;
      final t = m.content.trim();
      if (t.isEmpty || !_rule.hasMatch(t)) continue;
      final line = t.length > 600 ? t.substring(0, 600) : t;
      if (out.contains(line)) continue;
      if (len + line.length > max) break;
      out.insert(0, line);
      len += line.length;
    }
    return out;
  }

  // ───── 확인 ①: 잘림 ─────
  /// 한국어·영어 섞인 글의 토큰 어림(글자 2.5개 ≈ 1토큰).
  static int estimateTokens(String s) => (s.length / 2.5).ceil();

  /// 모델이 읽은 토큰이 보낸 양보다 크게 적거나 문맥 한계에 붙었으면 잘린 것.
  static bool truncated(String prompt, int promptTokens, int ctx) {
    if (promptTokens < 0) return false;
    if (promptTokens >= ctx - 16) return true;
    return promptTokens < estimateTokens(prompt) * 0.5;
  }

  /// 문맥에 맞게 메시지를 나눈다(문맥의 55%만 입력으로).
  static List<List<ChatMessage>> chunks(List<ChatMessage> msgs, int ctx) {
    final limit = (ctx * 0.55).floor();
    final out = <List<ChatMessage>>[];
    var cur = <ChatMessage>[];
    var n = 0;
    for (final m in msgs) {
      final t = estimateTokens(m.content) + 4;
      if (cur.isNotEmpty && n + t > limit) {
        out.add(cur);
        cur = [];
        n = 0;
      }
      cur.add(m);
      n += t;
    }
    if (cur.isNotEmpty) out.add(cur);
    return out;
  }

  // ───── 확인 ②: 프로그램 대조 ─────
  static final _facts = RegExp(
      r'''(?:https?://\S+)|(?:[A-Za-z]:\\[^\s"'<>|]+)|(?:\b\d{4}[-./]\d{1,2}[-./]\d{1,2}\b)|(?:\bv?\d+\.\d+(?:\.\d+)?\b)|(?:\d{1,2}:\d{2})|(?:"[^"\n]{2,40}")|(?:\b\d+(?:[.,]\d+)?\s?(?:GB|MB|%|원|달러|토큰|tok)\b)''');

  /// 원문에서 숫자·날짜·경로·주소·버전·따옴표 말을 뽑아, 요약에 빠진 것을 돌려준다.
  static List<String> missingFacts(String source, String summary) {
    final norm = summary.replaceAll(RegExp(r'\s+'), ' ');
    final seen = <String>{};
    final out = <String>[];
    for (final m in _facts.allMatches(source)) {
      final f = m.group(0)!.trim().replaceAll(RegExp(r'[.,)]+$'), '');
      if (f.length < 3 || !seen.add(f)) continue;
      if (!norm.contains(f.replaceAll(RegExp(r'\s+'), ' '))) out.add(f);
    }
    return out;
  }

  static String _render(List<ChatMessage> msgs) =>
      msgs.map((m) => '${m.role == 'user' ? 'U' : 'A'}: ${m.content.trim()}').join('\n');

  static String prompt(String previous, List<ChatMessage> msgs) => [
        '다음 대화를 이어 쓸 수 있게 한국어로 요약하라. 결정·요구·숫자·날짜·경로·이름은 빠짐없이 그대로 적고, 인사·잡담은 버려라. 목록으로 짧게.',
        if (previous.isNotEmpty) '[지난 요약]\n$previous',
        '[새 대화]\n${_render(msgs)}',
      ].join('\n\n');

  /// 요약 하나를 만든다. 실패하면 null(기존 요약본은 그대로).
  /// [localCheck]가 있으면 ④ 로컬 AI 대조까지 한다(개인정보 때문에 로컬 모델만 넘긴다).
  static Future<ChatSummary?> build({
    required List<ChatMessage> all,
    required ChatSummary? previous,
    required String model,
    required int ctx,
    required Summarizer run,
    Future<String?> Function(String source, String summary)? localCheck,
  }) async {
    final convo = all.where((m) => !m.system).toList();
    final start = previous == null ? 0 : convo.indexWhere((m) => m.at.isAfter(previous.upTo));
    if (start < 0) return null;
    final end = convo.length - keepRecent;
    if (end - start < 1) return null;
    final part = convo.sublist(start, end);
    final checks = <String>[];
    var text = previous?.text ?? '';
    for (final c in chunks(part, ctx)) {
      final p = prompt(text, c);
      var r = await run(p, ctx: ctx);
      if (r == null || r.text.trim().isEmpty) return null;
      // ① 잘림: 잘렸으면 반으로 나눠 다시(한 번만)
      if (truncated(p, r.promptTokens, ctx)) {
        if (c.length < 2) return null;
        final half = c.length ~/ 2;
        var t2 = text;
        for (final h in [c.sublist(0, half), c.sublist(half)]) {
          final p2 = prompt(t2, h);
          final r2 = await run(p2, ctx: ctx);
          if (r2 == null || r2.text.trim().isEmpty || truncated(p2, r2.promptTokens, ctx)) return null;
          t2 = r2.text.trim();
        }
        r = SummarizeResult(t2);
        if (!checks.contains('split')) checks.add('split');
      }
      text = r.text.trim();
    }
    checks.add('length');
    // ② 프로그램 대조: 빠진 숫자·날짜·경로는 그대로 덧붙인다(토큰 0)
    final src = _render(part);
    final miss = missingFacts(src, text);
    if (miss.isNotEmpty) text = '$text\n[빠진 항목 원문] ${miss.take(40).join(' · ')}';
    checks.add('facts');
    // ③ 원문 고정 구역은 저장하지 않고 쓸 때마다 원문에서 붙인다([context]) → 요약 모델이 바뀌어도 원문 그대로.
    checks.add('pinned');
    // ④ 로컬 AI 대조
    if (localCheck != null) {
      final extra = await localCheck(src, text);
      if (extra != null && extra.trim().isNotEmpty && !RegExp(r'^\s*(OK|없음|이상\s*없음)\s*$', caseSensitive: false).hasMatch(extra)) {
        text = '$text\n[대조 보충] ${extra.trim()}';
      }
      checks.add('local');
    }
    return ChatSummary(
        text: text, model: model, upTo: part.last.at, covered: (previous?.covered ?? 0) + part.length, checks: checks);
  }

  /// 요약할 때가 됐는가(요약 안 된 대화가 [summarizeAfter]+[keepRecent] 넘음).
  bool due(List<ChatMessage> all) {
    final convo = all.where((m) => !m.system);
    final s = latest;
    final fresh = s == null ? convo.length : convo.where((m) => m.at.isAfter(s.upTo)).length;
    return fresh >= summarizeAfter + keepRecent;
  }

  /// AI에게 보낼 대화: [요약 + 원문 고정 구역] + 요약 뒤의 대화. 요약이 없으면 그대로.
  List<ChatMessage> context(List<ChatMessage> hist) {
    final s = latest;
    if (s == null) return hist;
    final rest = hist.where((m) => m.at.isAfter(s.upTo)).toList();
    if (rest.length == hist.length) return hist;
    final pins = pinned(hist.where((m) => !m.at.isAfter(s.upTo)).toList());
    final head = StringBuffer('[이전 대화 요약]\n${s.text}');
    if (pins.isNotEmpty) head.write('\n\n[원문 그대로 지킬 말]\n${pins.map((p) => '- $p').join('\n')}');
    return [ChatMessage('system', head.toString()), ...rest];
  }
}
