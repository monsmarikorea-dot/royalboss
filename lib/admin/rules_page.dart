import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/rules.dart';
import 'admin_server.dart';

/// 관리자 메뉴 "규칙": 상위 규칙(ROYALBOSS 전체)과 하위 규칙(유료 3사 전용)을 따로 추가한다.
/// 추가할 때마다 중복 제거·정리가 프로그램으로 자동 실행되고(유료 토큰 0), 버전별로 되돌릴 수 있다.
class RulesPage extends StatefulWidget {
  const RulesPage(this.s, {super.key});
  final AdminServer s;
  @override
  State<RulesPage> createState() => _RulesPageState();
}

class _RulesPageState extends State<RulesPage> {
  AdminServer get s => widget.s;
  String kind = 'upper';
  final input = TextEditingController();
  String msg = '';

  Future<void> _run(Future<void> Function() f) async {
    try {
      await f();
    } on StateError catch (e) {
      msg = e.message;
    } catch (e) {
      msg = '$e';
    }
    if (mounted) setState(() {});
  }

  String _report(RuleTidy t) {
    final b = StringBuffer(T.s('정리 완료: 지금 {0}줄', [t.rules.length]));
    if (t.removed.isNotEmpty) b.write(T.s(' · 중복으로 지운 줄 {0}', [t.removed.length]));
    if (t.conflicts.isNotEmpty) b.write(T.s(' · 부딪히는 규칙 {0}건(아래에서 고르세요)', [t.conflicts.length]));
    if (!t.safe) b.write(T.s(' · 정리하면 숫자나 금지어가 빠져서 원문을 그대로 두었습니다'));
    return '$b';
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final small = th.textTheme.bodySmall;
    final rules = s.rulesOf(kind);
    final conflicts = s.ruleConflicts(kind);
    final versions = s.ruleVersions(kind);
    final cur = s.ruleCurrent(kind);
    final last = cur >= 0 && cur < versions.length ? versions[cur] : null;
    final prevIdx = (last?['from'] as num?)?.toInt() ?? -1;
    final prev = prevIdx >= 0 && prevIdx < versions.length ? [for (final r in versions[prevIdx]['rules'] as List) '$r'] : <String>[];
    final diff = RuleBook.diff(prev, rules).where((d) => d.$2 != ' ').toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      SegmentedButton<String>(
        segments: [
          ButtonSegment(value: 'upper', label: Text(T.s('상위 규칙 (ROYALBOSS 전체)'))),
          ButtonSegment(value: 'lower', label: Text(T.s('하위 규칙 (유료 3사 전용)'))),
        ],
        selected: {kind},
        onSelectionChanged: (v) => setState(() {
          kind = v.first;
          msg = '';
        }),
      ),
      const SizedBox(height: 8),
      Text(
          kind == 'upper'
              ? T.s('모든 사용자 PC의 ROYALBOSS가 지키는 규칙입니다. 하위 규칙과 부딪히면 상위 규칙이 우선합니다.')
              : T.s('ROYALBOSS가 유료 Claude·ChatGPT·Gemini를 부를 때만 앞에 붙는 규칙입니다.'),
          style: small),
      const SizedBox(height: 10),
      TextField(
        key: const Key('rules.input'),
        controller: input,
        minLines: 2,
        maxLines: 6,
        decoration: InputDecoration(labelText: T.s('추가할 규칙 (한 줄에 하나, 여러 줄 가능)'), border: const OutlineInputBorder()),
      ),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [
        FilledButton.icon(
          key: const Key('rules.add'),
          onPressed: () => _run(() async {
            final t = await s.addRules(kind, input.text);
            input.clear();
            msg = _report(t);
          }),
          icon: const Icon(Icons.playlist_add),
          label: Text(T.s('추가하고 자동 정리')),
        ),
      ]),
      if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(msg, key: const Key('rules.msg'))),
      const SizedBox(height: 16),
      Text(T.s('지금 규칙 ({0}줄)', [rules.length]), style: th.textTheme.titleMedium),
      if (rules.isEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(T.s('아직 규칙이 없습니다.'), style: small)),
      for (final r in rules)
        Card(
          child: ListTile(
            dense: true,
            title: Text(r),
            trailing: IconButton(
              tooltip: T.s('이 줄 빼기'),
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () => _run(() async => msg = _report(await s.removeRule(kind, r))),
            ),
          ),
        ),
      if (conflicts.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(T.s('부딪히는 규칙 ({0}건) — 자동으로 지우지 않습니다', [conflicts.length]), style: th.textTheme.titleMedium?.copyWith(color: Colors.orangeAccent)),
        for (final c in conflicts)
          Card(
            key: const Key('rules.conflict'),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.$3.startsWith('상위') ? T.s('상위 규칙과 부딪힘 → 상위 우선') : T.s('뜻이 부딪힐 수 있음'), style: small),
                Text('A: ${c.$1}'),
                Text('B: ${c.$2}'),
                Wrap(spacing: 8, children: [
                  if (c.$3.startsWith('상위'))
                    TextButton(onPressed: () => _run(() async => msg = _report(await s.removeRule(kind, c.$2))), child: Text(T.s('하위 규칙 빼기')))
                  else ...[
                    TextButton(onPressed: () => _run(() async => msg = _report(await s.removeRule(kind, c.$2))), child: Text(T.s('A 남기기'))),
                    TextButton(onPressed: () => _run(() async => msg = _report(await s.removeRule(kind, c.$1))), child: Text(T.s('B 남기기'))),
                  ],
                ]),
              ]),
            ),
          ),
      ],
      if (diff.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(T.s('이번 정리에서 바뀐 줄'), style: th.textTheme.titleMedium),
        for (final d in diff) Text('${d.$2} ${d.$1}', style: TextStyle(color: d.$2 == '+' ? const Color(0xFF3DDC84) : th.colorScheme.error)),
      ],
      const SizedBox(height: 16),
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(T.s('정리 기록 ({0}개 버전)', [versions.length])),
        children: [
          for (var i = versions.length - 1; i >= 0; i--)
            ListTile(
              dense: true,
              title: Text(T.s('{0}번 · {1} · {2}줄', [i + 1, '${versions[i]['at']}'.replaceFirst('T', ' ').split('.').first, (versions[i]['rules'] as List).length])),
              subtitle: Text('${versions[i]['why'] ?? ''}'),
              trailing: i == cur
                  ? Text(T.s('지금 버전'), style: small)
                  : TextButton(onPressed: () => _run(() async {
                        await s.revertRules(kind, i);
                        msg = T.s('{0}번 버전으로 되돌렸습니다', [i + 1]);
                      }), child: Text(T.s('되돌리기'))),
            ),
        ],
      ),
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(T.s('원문 보관 ({0}줄)', [s.ruleOriginals(kind).length])),
        children: [for (final o in s.ruleOriginals(kind)) ListTile(dense: true, title: Text(o))],
      ),
    ]);
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }
}
