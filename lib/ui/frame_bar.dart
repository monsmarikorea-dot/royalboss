import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/frame.dart';
import '../core/i18n.dart';
import '../core/updates.dart';
import 'connect_wizard.dart';
import 'royal_logo.dart';
import 'savings_view.dart';

/// 상단 AI 프레임 바: 지금 어떤 AI 구성으로 일하는지 항상 보이고, 언제든 바꿀 수 있다.
///  [ROYAL 로고 · 버전 · 업데이트]  메인 [Claude Code][Gemini][OpenAI][Free AI]  +  함께 [FreeLLMapi]  …  지금: …
class FrameBar extends StatelessWidget {
  const FrameBar(this.app, {super.key, required this.blink, required this.compact, this.onUpdate});
  final AppState app;
  final Animation<double> blink;

  /// 휴대폰처럼 좁은 화면: 두 줄로 나눠 그린다.
  final bool compact;
  final VoidCallback? onUpdate;

  static const bandDeep = Color(0xFF14296B);
  static const bandBright = Color(0xFF2A5BD7);

  static const _icons = {
    'claude': Icons.auto_awesome,
    'gemini': Icons.diamond_outlined,
    'openai': Icons.blur_circular,
    'free': Icons.all_inclusive,
    'freellmapi': Icons.hub_outlined,
    'direct': Icons.key_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final fs = app.settings.fontScale;
    final frame = app.frame;
    // 띠 색은 테마와 상관없이 로열 블루로 고정한다(참고 화면의 파란 띠). 20가지 테마 어디서나 글자가 또렷하다.
    const on = Colors.white;

    Widget chip(String id, {required bool selected, required bool enabled, required VoidCallback onTap}) {
      final connected = app.frameConnected(id);
      final busy = app.frameBusy == id;
      final fg = selected ? bandDeep : on.withValues(alpha: enabled ? 0.92 : 0.45);
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Material(
          key: Key('frame.$id'),
          color: selected ? on : on.withValues(alpha: enabled ? 0.10 : 0.04),
          shape: StadiumBorder(side: BorderSide(color: on.withValues(alpha: selected ? 0 : (enabled ? 0.35 : 0.15)))),
          clipBehavior: Clip.antiAlias,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            InkWell(
              onTap: enabled ? onTap : null,
              child: Padding(
                padding: EdgeInsets.fromLTRB(10, 6, connected || !enabled ? 12 : 4, 6),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(_icons[id], size: 15, color: fg),
                  const SizedBox(width: 6),
                  Text(AiFrame.names[id]!, style: TextStyle(color: fg, fontSize: 12.5 * fs, fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
                  if (connected && enabled) ...[
                    const SizedBox(width: 6),
                    Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFF3DDC84), shape: BoxShape.circle)),
                  ],
                ]),
              ),
            ),
            // 연결 안 됨 → 반짝이는 연결 아이콘. 누르면 설치·연결 마법사가 바로 시작된다.
            if (!connected && enabled)
              Tooltip(
                message: T.s('{0} 연결하기 — 누르면 설치부터 연결까지 자동으로 진행합니다', [AiFrame.names[id]!]),
                child: InkWell(
                  key: Key('frame.connect.$id'),
                  onTap: busy ? null : () => showConnectWizard(context, app, id),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 9, 6),
                    child: FadeTransition(
                      opacity: Tween(begin: 0.25, end: 1.0).animate(blink),
                      child: Icon(Icons.add_link, size: 16, color: selected ? const Color(0xFFE5484D) : const Color(0xFFFFD166)),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );
    }

    Widget slotLabel(String s) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Text(s, style: TextStyle(color: on.withValues(alpha: 0.7), fontSize: 11 * fs, fontWeight: FontWeight.w600, letterSpacing: 0.4)),
        );

    final slotItems = <Widget>[
      slotLabel(T.s('메인')),
      for (final id in AiFrame.mains)
        chip(id, selected: frame.main == id, enabled: true, onTap: () => app.selectFrameMain(frame.main == id ? '' : id)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Icon(Icons.add, size: 16, color: on.withValues(alpha: frame.companionSelectable ? 0.9 : 0.35)),
      ),
      slotLabel(T.s('함께')),
      for (final id in AiFrame.companions)
        if (id != 'direct' || frame.freeApiActive)
          chip(id,
              selected: frame.companion == id,
              enabled: frame.companionSelectable && frame.companionAvailable(id),
              onTap: () => app.selectFrameCompanion(id)),
    ];
    final slots = Row(mainAxisSize: MainAxisSize.min, children: slotItems);
    final width = MediaQuery.sizeOf(context).width;
    // 한 줄에 다 안 들어가는 너비(선택지 6개 + 지금 표시)면 두 줄로: 윗줄 로고·지금, 아랫줄 선택지.
    final twoRows = compact || width < 1560;

    // v1.5.1 역할 5칸: 이번 요청을 어느 칸에 맡겼는지 보이고, 툴팁에 다섯 칸 설명.
    final plan = app.router.lastPlan;
    final roleHelp = [
      T.s('총괄: ROYALBOSS가 나누고 배정'),
      T.s('로컬 AI: 분류·요약·1차 오류 분석 (토큰 0)'),
      T.s('무료 실무: 리서치·문서·간단한 일'),
      T.s('코딩 AI: 코드 수정과 위험한 일 (처음부터)'),
      T.s('검수: 다른 계열 AI가 결과 확인'),
      if (plan != null) T.s('이번 일: {0} · 난이도 {1}{2}', [plan.label, plan.difficulty, plan.risky ? T.s(' · 위험') : '']),
    ].join('\n');
    final current = Container(
      key: const Key('frame.current'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Tooltip(
          key: const Key('frame.roles'),
          message: roleHelp,
          child: Icon(frame.active ? Icons.bolt : Icons.touch_app_outlined, size: 14, color: plan?.risky == true ? const Color(0xFFFF8A80) : const Color(0xFFFFD166)),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            !frame.active
                ? T.s('AI 프레임을 선택하세요')
                : plan == null
                    ? T.s('지금: {0}', [frame.label])
                    : T.s('지금: {0} · {1}', [frame.label, plan.label]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: on, fontSize: 12 * fs, fontWeight: FontWeight.w700),
          ),
        ),
      ]),
    );

    final brand = Row(mainAxisSize: MainAxisSize.min, children: [
      const RoyalLogo(key: Key('royalLogo'), color: Colors.white),
      const SizedBox(width: 8),
      // 아주 작게: 버전 번호 + (새 버전이 있으면) 업데이트 아이콘
      Text('v$appVersion', key: const Key('frame.version'), style: TextStyle(color: on.withValues(alpha: 0.75), fontSize: 9.5 * fs, fontWeight: FontWeight.w600)),
      SizedBox(
        width: 26,
        height: 24,
        child: app.updates.available
            ? Tooltip(
                message: '${T.of('checkUpdate')} v${app.updates.latestVersion}',
                child: InkWell(
                  key: const Key('frame.update'),
                  customBorder: const CircleBorder(),
                  onTap: onUpdate,
                  child: FadeTransition(
                    opacity: Tween(begin: 0.35, end: 1.0).animate(blink),
                    child: const Icon(Icons.system_update_alt, size: 15, color: Color(0xFFFFD166)),
                  ),
                ),
              )
            : null,
      ),
    ]);

    final flags = Row(mainAxisSize: MainAxisSize.min, children: [
      // v1.5.4 아낀 토큰: 휴대폰은 아랫줄(옆으로 밀어 보는 줄) 맨 앞에 둔다
      if (!compact) SavingsChip(app, color: on),
      if (app.settings.safeMode)
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Tooltip(message: T.of('safeMode'), child: Icon(Icons.health_and_safety_outlined, size: 18, color: on)),
        ),
      if (app.locked)
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Tooltip(message: T.s('관리자가 잠금을 설정했습니다'), child: const Icon(Icons.lock, size: 18, color: Color(0xFFFF8A80))),
        ),
    ]);

    final band = BoxDecoration(
      color: bandBright,
      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 1))],
    );

    return Material(
      type: MaterialType.transparency,
      child: Container(
        key: const Key('frameBar'),
        decoration: band,
        child: SafeArea(
          bottom: false,
          child: twoRows
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Row(children: [brand, const SizedBox(width: 4), Expanded(child: Align(alignment: Alignment.centerRight, child: current)), flags]),
                    const SizedBox(height: 8),
                    // PC·태블릿은 좁아지면 다음 줄로 넘겨 선택지가 가려지지 않게, 휴대폰은 옆으로 밀어서 본다.
                    compact
                        ? SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(mainAxisSize: MainAxisSize.min, children: [SavingsChip(app, color: on), const SizedBox(width: 8), slots]))
                        : Wrap(crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 6, children: slotItems),
                  ]),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  child: Row(children: [
                    brand,
                    const SizedBox(width: 10),
                    Expanded(child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: slots)),
                    const SizedBox(width: 10),
                    ConstrainedBox(constraints: const BoxConstraints(maxWidth: 300), child: current),
                    flags,
                  ]),
                ),
        ),
      ),
    );
  }
}
