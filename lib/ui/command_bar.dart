import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/ai_board.dart';
import '../core/i18n.dart';
import '../core/savings.dart';
import 'frame_bar.dart';

/// v1.5.6 상단 "AI 지휘판".
///
/// 펼침: [최상위 줄: 로컬 AI(총괄)·둘째 로컬 AI · 규칙 수 · 이 세션 아낀 토큰 · 지휘판 · 접기]
///       [그 아래 줄: 기존 프레임 바 = 유료(Claude Code·Gemini·OpenAI)와 무료(FreeLLMapi·Free API)]
///       [지휘판을 열면: 로컬 AI → 유료·무료로 이어지는 연결 그림, AI마다 역할·규칙·상태, 누르면 그 자리에서 변경]
/// 접힘(설정이 끝난 뒤에만): 한 줄로 지금 일하는 AI · 규칙 수 · 아낀 토큰 + 5번 메뉴(토큰 표시·AI 배정) + 펼치기.
/// 위로 밀면 접히고 아래로 밀면 펼쳐진다.
class CommandBar extends StatefulWidget {
  const CommandBar(this.app, {super.key, required this.blink, this.onUpdate});
  final AppState app;
  final AnimationController blink;
  final VoidCallback? onUpdate;

  @override
  State<CommandBar> createState() => _CommandBarState();
}

class _CommandBarState extends State<CommandBar> {
  AppState get app => widget.app;
  bool showBoard = false;

  static const top = Color(0xFF17388F); // 최상위 줄: 프레임 바(로열 블루)보다 한 단계 짙게
  static const onBand = Colors.white;

  bool get folded => app.setupDone && app.settings.getString('top.folded') == '1';
  bool get showSavings => app.settings.getString('top.savings') != '0';

  Future<void> _fold(bool v) async {
    if (!app.setupDone) return;
    await app.settings.setString('top.folded', v ? '1' : '0');
    setState(() => showBoard = false);
  }

  Color _dot(NodeState s) => switch (s) {
        NodeState.on => const Color(0xFF3DDC84),
        NodeState.idle => const Color(0xFFFFD166),
        NodeState.off => const Color(0xFF9AA5B1),
      };

  String _stateName(NodeState s) => switch (s) { NodeState.on => T.s('동작 중'), NodeState.idle => T.s('대기'), NodeState.off => T.s('연결 안 됨') };

  @override
  Widget build(BuildContext context) {
    final nodes = AiBoard.build(app.boardInput());
    final drag = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v < -200) _fold(true);
        if (v > 200) _fold(false);
      },
      child: folded ? _foldedBar(nodes) : _topRow(nodes),
    );
    if (folded) return drag;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      drag,
      FrameBar(app, blink: widget.blink, compact: false, onUpdate: widget.onUpdate),
      if (showBoard) _board(nodes),
    ]);
  }

  // ───── 최상위 줄 ─────
  Widget _topRow(List<BoardNode> nodes) {
    final fs = app.settings.fontScale;
    final locals = nodes.where((n) => n.tier == BoardTier.top).toList();
    final r = app.savings();
    return Material(
      color: top,
      child: Padding(
        key: const Key('cmd.top'),
        padding: const EdgeInsets.fromLTRB(12, 5, 8, 5),
        child: Row(children: [
          Text(T.s('최상위'), style: TextStyle(color: onBand.withValues(alpha: 0.7), fontSize: 11 * fs, fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final n in locals) Padding(padding: const EdgeInsets.only(right: 6), child: _chip(n, dense: true)),
                Icon(Icons.subdirectory_arrow_right, size: 16, color: onBand.withValues(alpha: 0.6)),
                const SizedBox(width: 4),
                Text(T.s('그 아래 유료·무료 AI에게 나눠 줌'), style: TextStyle(color: onBand.withValues(alpha: 0.75), fontSize: 11 * fs)),
                const SizedBox(width: 12),
                _rulesBadge(),
              ]),
            ),
          ),
          if (showSavings)
            Tooltip(
              message: T.s('이번 달 아낀 토큰(추정) {0} · 로컬·무료가 처리한 비율 {1}%', [Savings.short(r.saved), (r.ratio * 100).round()]),
              child: Text(T.s('이 세션 아낀 토큰 {0}', [Savings.short(app.sessionSaved)]),
                  key: const Key('cmd.sessionSaved'), style: TextStyle(color: onBand, fontSize: 11.5 * fs, fontWeight: FontWeight.w700)),
            ),
          const SizedBox(width: 6),
          TextButton.icon(
            key: const Key('cmd.board'),
            style: TextButton.styleFrom(foregroundColor: onBand, visualDensity: VisualDensity.compact),
            onPressed: () => setState(() => showBoard = !showBoard),
            icon: Icon(showBoard ? Icons.account_tree : Icons.account_tree_outlined, size: 16),
            label: Text(T.s('지휘판'), style: TextStyle(fontSize: 12 * fs)),
          ),
          Tooltip(
            message: app.setupDone ? T.s('위로 접기 (위로 밀어도 접혀요)') : T.s('첫 설정이 끝나면 접을 수 있어요'),
            child: IconButton(
              key: const Key('cmd.fold'),
              visualDensity: VisualDensity.compact,
              color: onBand,
              disabledColor: onBand.withValues(alpha: 0.35),
              icon: const Icon(Icons.keyboard_arrow_up, size: 20),
              onPressed: app.setupDone ? () => _fold(true) : null,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _rulesBadge() {
    final up = app.settings.rulesUpper.length, low = app.settings.rulesLower.length;
    return Tooltip(
      message: T.s('상위 규칙 {0}개는 모든 AI에, 하위 규칙 {1}개는 유료 3사에만 붙어요', [up, low]),
      child: InkWell(
        key: const Key('cmd.rules'),
        onTap: () => _rulesDialog(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(border: Border.all(color: onBand.withValues(alpha: 0.5)), borderRadius: BorderRadius.circular(10)),
          child: Text(T.s('규칙 상위 {0} · 하위 {1}', [up, low]), style: const TextStyle(color: onBand, fontSize: 11)),
        ),
      ),
    );
  }

  Widget _chip(BoardNode n, {bool dense = false}) {
    final glow = n.active;
    return InkWell(
      key: Key('cmd.node.${n.id}'),
      borderRadius: BorderRadius.circular(8),
      onTap: () => _nodeDialog(context, n),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: dense ? 4 : 8),
        decoration: BoxDecoration(
          color: n.tier == BoardTier.top ? Colors.white : Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: glow ? const Color(0xFFFFD166) : Colors.transparent, width: 2),
          boxShadow: glow ? const [BoxShadow(color: Color(0x88FFD166), blurRadius: 8)] : null,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: _dot(n.state), shape: BoxShape.circle)),
          const SizedBox(width: 6),
          if (glow) const Padding(padding: EdgeInsets.only(right: 3), child: Icon(Icons.bolt, size: 13, color: Color(0xFFE0A100))),
          Text(n.name,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, color: n.tier == BoardTier.top ? const Color(0xFF17388F) : onBand)),
        ]),
      ),
    );
  }

  // ───── 접힌 한 줄 ─────
  Widget _foldedBar(List<BoardNode> nodes) {
    final fs = app.settings.fontScale;
    final r = app.savings();
    final local = nodes.first;
    return Material(
      color: top,
      child: Container(
        key: const Key('cmd.folded'),
        height: 34,
        padding: const EdgeInsets.only(left: 12, right: 4),
        child: Row(children: [
          const Text('ROYALBOSS', style: TextStyle(color: onBand, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1)),
          const SizedBox(width: 12),
          Container(width: 8, height: 8, decoration: BoxDecoration(color: _dot(local.state), shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(T.s('로컬 AI 총괄 {0} · {1}', [local.name, AiBoard.summary(nodes)]),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: onBand, fontSize: 12 * fs)),
          ),
          const SizedBox(width: 12),
          if (showSavings)
            Container(
              key: const Key('cmd.foldedSavings'),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(6)),
              child: Text(T.s('아낀 토큰(추정) 이번 달 {0} · 이 세션 {1}', [Savings.short(r.saved), Savings.short(app.sessionSaved)]),
                  style: TextStyle(color: onBand, fontSize: 12 * fs, fontWeight: FontWeight.w700)),
            ),
          const Spacer(),
          PopupMenuButton<String>(
            key: const Key('cmd.menu5'),
            tooltip: T.s('토큰 절약 표시와 AI 배정'),
            icon: const Icon(Icons.tune, size: 18, color: onBand),
            onSelected: (v) async {
              if (v == 'savings') {
                await app.settings.setString('top.savings', showSavings ? '0' : '1');
                setState(() {});
              } else if (v == 'assign') {
                if (mounted) await showAssignDialog(context, app);
              } else if (v == 'board') {
                await _fold(false);
                setState(() => showBoard = true);
              }
            },
            itemBuilder: (c) => [
              CheckedPopupMenuItem(value: 'savings', checked: showSavings, child: Text(T.s('토큰 절약 표시'))),
              PopupMenuItem(value: 'assign', child: Text(T.s('이 세션 AI 배정'))),
              PopupMenuItem(value: 'board', child: Text(T.s('지휘판 열기'))),
            ],
          ),
          IconButton(
            key: const Key('cmd.unfold'),
            tooltip: T.s('펼치기'),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.keyboard_arrow_down, size: 20, color: onBand),
            onPressed: () => _fold(false),
          ),
        ]),
      ),
    );
  }

  // ───── 지휘판(연결 그림) ─────
  Widget _board(List<BoardNode> nodes) {
    final cs = Theme.of(context).colorScheme;
    final locals = nodes.where((n) => n.tier == BoardTier.top).toList();
    final paid = nodes.where((n) => n.tier == BoardTier.paid).toList();
    final free = nodes.where((n) => n.tier == BoardTier.free).toList();
    Widget group(String title, List<BoardNode> ns) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final n in ns) _card(n)]),
        ]);
    return Material(
      key: const Key('cmd.boardPanel'),
      color: cs.surfaceContainerLow,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: cs.outlineVariant))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(T.s('최상위 · 총괄'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
            const SizedBox(height: 4),
            for (final n in locals) Padding(padding: const EdgeInsets.only(bottom: 8), child: _card(n)),
          ]),
          SizedBox(width: 40, height: 120, child: CustomPaint(painter: _Links(cs.outline))),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              group(T.s('유료 AI · 상위+하위 규칙'), paid),
              const SizedBox(height: 10),
              group(T.s('무료 AI · 상위 규칙'), free),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _card(BoardNode n) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      key: Key('cmd.card.${n.id}'),
      borderRadius: BorderRadius.circular(10),
      onTap: () => _nodeDialog(context, n),
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: n.active ? const Color(0xFFE0A100) : cs.outlineVariant, width: n.active ? 2 : 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: _dot(n.state), shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Expanded(child: Text(n.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
            if (n.active) const Icon(Icons.bolt, size: 16, color: Color(0xFFE0A100)),
          ]),
          const SizedBox(height: 4),
          Text(n.role, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
          const SizedBox(height: 4),
          Text(T.s('{0} · 규칙 {1}개', [_stateName(n.state), n.rules]), style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
        ]),
      ),
    );
  }

  // ───── 그 자리에서 바꾸기 ─────
  Future<void> _nodeDialog(BuildContext context, BoardNode n) async {
    final frameId = switch (n.id) { 'codex' => 'openai', 'freellmapi' => 'free', _ => n.id };
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(n.name),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(T.s('맡은 일: {0}', [n.role])),
          Text(T.s('상태: {0}', [_stateName(n.state)])),
          Text(T.s('적용 규칙: {0}개', [n.rules])),
          if (n.active) Text(T.s('방금 일을 맡았어요')),
        ]),
        actions: [
          if (n.tier == BoardTier.top && n.state == NodeState.off)
            TextButton(
              key: const Key('cmd.act.installLocal'),
              onPressed: () {
                Navigator.pop(c);
                app.send('로컬 AI 설치해줘');
              },
              child: Text(T.s('로컬 AI 설치')),
            ),
          if (n.tier == BoardTier.top && n.state != NodeState.off)
            TextButton(
              onPressed: () {
                Navigator.pop(c);
                app.send('내 PC 사양');
              },
              child: Text(T.s('사양·메모리 보기')),
            ),
          if (n.tier != BoardTier.top && n.state == NodeState.off && n.id != 'direct')
            TextButton(
              key: Key('cmd.act.connect.${n.id}'),
              onPressed: () {
                Navigator.pop(c);
                app.connectFrame(frameId);
              },
              child: Text(T.s('연결')),
            ),
          if (n.tier == BoardTier.paid)
            TextButton(
              key: Key('cmd.act.main.${n.id}'),
              onPressed: () {
                Navigator.pop(c);
                app.selectFrameMain(frameId);
              },
              child: Text(T.s('이 AI를 유료 메인으로')),
            ),
          TextButton(onPressed: () => _rulesDialog(c), child: Text(T.s('규칙 보기'))),
          TextButton(
            onPressed: () {
              Navigator.pop(c);
              showAssignDialog(context, app);
            },
            child: Text(T.s('이 세션 AI 배정')),
          ),
          FilledButton(onPressed: () => Navigator.pop(c), child: Text(T.s('닫기'))),
        ],
      ),
    );
  }

  Future<void> _rulesDialog(BuildContext context) async {
    final up = app.settings.rulesUpper, low = app.settings.rulesLower;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(T.s('지금 적용 중인 규칙')),
        content: SizedBox(
          width: 520,
          child: ListView(shrinkWrap: true, children: [
            Text(T.s('상위 규칙 (모든 AI)'), style: const TextStyle(fontWeight: FontWeight.w700)),
            if (up.isEmpty) Text(T.s('없음')),
            for (final r in up) Text('• $r'),
            const SizedBox(height: 10),
            Text(T.s('하위 규칙 (유료 3사에만)'), style: const TextStyle(fontWeight: FontWeight.w700)),
            if (low.isEmpty) Text(T.s('없음')),
            for (final r in low) Text('• $r'),
            const SizedBox(height: 10),
            Text(T.s('규칙은 관리자 툴의 "규칙" 메뉴에서 추가하고, 중복은 자동으로 정리돼요.'), style: const TextStyle(fontSize: 12)),
          ]),
        ),
        actions: [FilledButton(onPressed: () => Navigator.pop(c), child: Text(T.s('닫기')))],
      ),
    );
  }
}

/// 로컬 AI에서 유료·무료 묶음으로 이어지는 선.
class _Links extends CustomPainter {
  _Links(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final y0 = 40.0, x1 = size.width;
    canvas.drawLine(Offset(0, y0), Offset(size.width / 2, y0), p);
    canvas.drawLine(Offset(size.width / 2, y0), Offset(size.width / 2, size.height - 20), p);
    canvas.drawLine(Offset(size.width / 2, 24), Offset(x1, 24), p);
    canvas.drawLine(Offset(size.width / 2, size.height - 20), Offset(x1, size.height - 20), p);
  }

  @override
  bool shouldRepaint(covariant _Links old) => old.color != color;
}

/// 이 세션의 AI 배정 창(자동/수동). 채팅 위 버튼, 지휘판, 접힌 줄의 5번 메뉴에서 연다.
Future<void> showAssignDialog(BuildContext context, AppState app) async {
  var a = app.assignFor();
  await showDialog<void>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, set) => AlertDialog(
        title: Text(T.s('이 세션 AI 배정')),
        content: SizedBox(
          width: 460,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            SwitchListTile(
              key: const Key('assign.auto'),
              contentPadding: EdgeInsets.zero,
              title: Text(T.s('자동으로 나누기')),
              subtitle: Text(T.s('채팅·요약·리서치·문구·이미지·이름은 무료 AI, 간단한 코딩은 로컬 AI, 어려운 일은 유료 AI')),
              value: a.auto,
              onChanged: (v) => set(() => a = SessionAssign(auto: v, targets: a.targets)),
            ),
            const Divider(),
            Text(a.auto ? T.s('자동이어도 기획·중요한 일은 아래에서 고른 AI가 해요') : T.s('종류마다 맡길 AI를 고르세요'),
                style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            for (final k in SessionAssign.kinds)
              if (!a.auto || k == 'plan')
                Row(children: [
                  Expanded(child: Text(SessionAssign.kindName(k))),
                  DropdownButton<String>(
                    key: Key('assign.$k'),
                    value: a.targets[k],
                    items: [for (final ch in SessionAssign.choices) DropdownMenuItem(value: ch, child: Text(SessionAssign.choiceName(ch)))],
                    onChanged: (v) => set(() => a = SessionAssign(auto: a.auto, targets: {...a.targets, k: v!})),
                  ),
                ]),
            const SizedBox(height: 6),
            Text(T.s('지우기·배포·결제처럼 위험한 일은 어떤 설정에서도 유료 코딩 AI가 해요.'), style: const TextStyle(fontSize: 11.5)),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(T.s('취소'))),
          FilledButton(
            key: const Key('assign.save'),
            onPressed: () async {
              await app.setAssign(a);
              if (c.mounted) Navigator.pop(c);
            },
            child: Text(T.s('저장')),
          ),
        ],
      ),
    ),
  );
}
