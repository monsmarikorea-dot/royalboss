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
  final List<SessionAssign> _undo = [];
  static const _num = [FontFeature.tabularFigures()];

  /// 직전 변경으로 아끼는 비율이 몇 %p 바뀌었는지(바꾸면 어떻게 되나).
  int? _delta;

  Future<void> _setAssign(SessionAssign next) async {
    final cur = app.assignFor();
    if (cur.encode() == next.encode()) return;
    _delta = AssignPlay.savedPercent(next) - AssignPlay.savedPercent(cur);
    _undo.add(cur);
    if (_undo.length > 20) _undo.removeAt(0);
    await app.setAssign(next);
    if (mounted) setState(() {});
  }

  Future<void> _undoAssign() async {
    if (_undo.isEmpty) return;
    final cur = app.assignFor(), prev = _undo.removeLast();
    _delta = AssignPlay.savedPercent(prev) - AssignPlay.savedPercent(cur);
    await app.setAssign(prev);
    if (mounted) setState(() {});
  }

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
    final local = AiBoard.commander(nodes);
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
            child: Text(
                local.id == 'openclaw'
                    ? T.s('최상위 지휘 OpenClaw · {0}', [AiBoard.summary(nodes)])
                    : T.s('로컬 AI 총괄 {0} · {1}', [local.name, AiBoard.summary(nodes)]),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: onBand, fontSize: 12 * fs)),
          ),
          const SizedBox(width: 12),
          if (showSavings)
            Tooltip(
              message: T.s('추정치예요. 같은 일을 모두 유료 AI로 했을 때와 비교한 값이에요.'),
              child: Container(
              key: const Key('cmd.foldedSavings'),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(6)),
              child: Text(T.s('아낀 토큰(추정) 이번 달 {0} · 이 세션 {1}', [Savings.short(r.saved), Savings.short(app.sessionSaved)]),
                  style: TextStyle(color: onBand, fontSize: 12 * fs, fontWeight: FontWeight.w700, fontFeatures: _num)),
            )),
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
    ).withPlay(_play(), MediaQuery.sizeOf(context));
  }

  // ───── 가지고 놀기: 일 종류 패를 끌어 칸에 놓으면 바로 배정이 바뀜 ─────
  Widget _play() {
    final cs = Theme.of(context).colorScheme;
    final a = app.assignFor();
    final eff = AssignPlay.effective(a);
    final saved = AssignPlay.savedPercent(a);
    final paid = 100 - saved;
    final cur = AssignPlay.presetOf(a);
    final mineRaw = app.settings.getString('assign.mine');
    final mine = mineRaw == null || mineRaw.isEmpty ? null : SessionAssign.decode(mineRaw);
    Widget tile(String k) {
      final face = Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.primary.withValues(alpha: 0.4)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.drag_indicator, size: 14, color: cs.onPrimaryContainer),
          const SizedBox(width: 2),
          Text(SessionAssign.kindName(k), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onPrimaryContainer)),
        ]),
      );
      return Draggable<String>(
        key: Key('play.kind.$k'),
        data: k,
        feedback: Material(color: Colors.transparent, child: Opacity(opacity: 0.9, child: face)),
        childWhenDragging: Opacity(opacity: 0.3, child: face),
        child: Tooltip(message: T.s('끌어서 다른 칸에 놓으면 이 세션에서 그 AI가 맡아요'), child: face),
      );
    }

    Widget lane(String choice, IconData icon) {
      final ks = [for (final k in SessionAssign.kinds) if (eff[k] == choice) k];
      return Expanded(
        child: DragTarget<String>(
          key: Key('play.lane.$choice'),
          onWillAcceptWithDetails: (d) => eff[d.data] != choice,
          onAcceptWithDetails: (d) => _setAssign(AssignPlay.move(a, d.data, choice)),
          builder: (c, cand, _) => AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cand.isNotEmpty ? cs.secondaryContainer : cs.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: cand.isNotEmpty ? cs.primary : cs.outlineVariant, width: cand.isNotEmpty ? 2 : 1),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(icon, size: 14, color: cs.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(SessionAssign.choiceName(choice), style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
              ]),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [for (final k in ks) tile(k)]),
            ]),
          ),
        ),
      );
    }

    return Container(
      key: const Key('play.panel'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: cs.outlineVariant), left: BorderSide(color: cs.outlineVariant)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(T.s('이 세션 일 나누기 — 끌어서 바꿔 보세요'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.onSurface)),
              for (final p in AssignPlay.presets.keys)
                ChoiceChip(
                  key: Key('play.preset.$p'),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  label: Text(AssignPlay.presetName(p), style: const TextStyle(fontSize: 11.5)),
                  selected: cur == p,
                  onSelected: (_) => _setAssign(AssignPlay.preset(p)),
                ),
              if (mine != null)
                ChoiceChip(
                  key: const Key('play.preset.mine'),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  label: Text(T.s('내 구성'), style: const TextStyle(fontSize: 11.5)),
                  selected: cur == null && mine.encode() == a.encode(),
                  onSelected: (_) => _setAssign(mine),
                ),
            ]),
          ),
          IconButton(
            key: const Key('play.saveMine'),
            tooltip: T.s('지금 구성을 "내 구성"으로 저장'),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.bookmark_add_outlined, size: 18),
            onPressed: () async {
              await app.settings.setString('assign.mine', a.encode());
              if (mounted) setState(() {});
            },
          ),
          IconButton(
            key: const Key('play.undo'),
            tooltip: T.s('되돌리기'),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.undo, size: 18),
            onPressed: _undo.isEmpty ? null : _undoAssign,
          ),
        ]),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          lane('local', Icons.memory),
          const SizedBox(width: 8),
          lane('free', Icons.volunteer_activism_outlined),
          const SizedBox(width: 8),
          lane('paid', Icons.workspace_premium_outlined),
        ]),
        const SizedBox(height: 8),
        Tooltip(
          message: T.s('추정치예요. 보통 개발 세션의 일 비중으로 셌고, 같은 일을 모두 유료 AI로 했을 때와 비교해요. 위험한 일은 언제나 유료 AI가 해요.'),
          child: Row(key: const Key('play.meter'), children: [
            Text(T.s('유료 AI 몫'), style: const TextStyle(fontSize: 11.5)),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: paid / 100),
                  duration: const Duration(milliseconds: 250),
                  builder: (c, v, _) => LinearProgressIndicator(value: v, minHeight: 8),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(T.s('유료 {0}% · 아끼는 비율 {1}% (추정)', [paid, saved]),
                key: const Key('play.saved'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, fontFeatures: _num)),
            if (_delta != null && _delta != 0) ...[
              const SizedBox(width: 6),
              Container(
                key: const Key('play.delta'),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: (_delta! > 0 ? const Color(0xFF2E7D32) : const Color(0xFFC62828)).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(T.s('방금 {0}%p', ['${_delta! > 0 ? '+' : ''}$_delta']),
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        fontFeatures: _num,
                        color: _delta! > 0 ? const Color(0xFF2E7D32) : const Color(0xFFC62828))),
              ),
            ],
          ]),
        ),
      ]),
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
          // v1.5.8 OpenClaw: 맨 위 지휘로 쓰기 / 로컬 AI로 되돌리기 / 창구 켜기
          if (n.id == 'openclaw' && n.detail == 'httpOff')
            TextButton(
              key: const Key('cmd.act.openclawHttp'),
              onPressed: () {
                Navigator.pop(c);
                app.send('OpenClaw 창구 켜줘');
              },
              child: Text(T.s('창구 켜기')),
            ),
          if (n.id == 'openclaw')
            TextButton(
              key: const Key('cmd.act.openclawCommand'),
              onPressed: () {
                Navigator.pop(c);
                app.send(n.commander ? 'OpenClaw 지휘 끄기' : 'OpenClaw 지휘');
              },
              child: Text(n.commander ? T.s('로컬 AI 총괄로 되돌리기') : T.s('최상위 지휘로 쓰기')),
            ),
          if (n.tier == BoardTier.top && n.state == NodeState.off && n.id != 'openclaw')
            TextButton(
              key: const Key('cmd.act.installLocal'),
              onPressed: () {
                Navigator.pop(c);
                app.send('로컬 AI 설치해줘');
              },
              child: Text(T.s('로컬 AI 설치')),
            ),
          if (n.tier == BoardTier.top && n.state != NodeState.off && n.id != 'openclaw')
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

extension on Widget {
  /// 지휘판은 화면 높이의 30%까지만 차지하고, 넘치면 그 안에서 스크롤한다(아래 채팅이 눌리지 않게).
  /// 넓은 창은 구조(왼쪽)와 일 나누기(오른쪽)를 나란히, 좁으면 위아래로 놓고 그 안에서 스크롤한다.
  Widget withPlay(Widget play, Size screen) {
    final wide = screen.width >= 1200;
    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: (screen.height * 0.3).clamp(150.0, 300.0)),
        child: SingleChildScrollView(
          child: wide
              ? IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(flex: 11, child: this), Expanded(flex: 9, child: play)]),
                )
              : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [this, play]),
        ),
      ),
    );
  }
}
