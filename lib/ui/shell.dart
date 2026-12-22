import 'dart:ui' show DisplayFeatureType;

import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/i18n.dart';
import 'background.dart';
import 'chat_screen.dart';
import 'feedback_screen.dart';
import 'group_gate.dart';
import 'keys_screen.dart';
import 'projects_screen.dart';
import 'settings_screen.dart';
import 'status_bar.dart';

/// 화면 크기에 맞춰 바뀌는 뼈대 (Material 3 창 크기 구간).
///  - 좁음(<600, 휴대폰): 아래 탭
///  - 중간(600~839, 접은 폴더블·태블릿 세로): 왼쪽 레일
///  - 넓음(≥840, PC·펼친 폴더블): 레일 + 오른쪽 상태 패널
///  - 폴더블 힌지가 세로로 있으면 힌지를 피해서 두 화면으로 나눔
enum NavMode { phone, foldable, medium, desktop }

/// 폭(+세로 힌지 유무)만으로 레이아웃 구간을 고르는 순수 함수.
/// 위젯을 렌더하지 않고도 해상도 적응 로직을 회귀 테스트할 수 있게 분리.
NavMode navModeFor(double width, {bool verticalHinge = false}) {
  if (width < 600) return NavMode.phone;
  if (verticalHinge) return NavMode.foldable;
  if (width >= 840) return NavMode.desktop;
  return NavMode.medium;
}

class Shell extends StatefulWidget {
  const Shell(this.app, {super.key});
  final AppState app;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with SingleTickerProviderStateMixin {
  int tab = 0;
  late final AnimationController blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..repeat(reverse: true);

  @override
  void dispose() {
    blink.dispose();
    super.dispose();
  }

  AppState get app => widget.app;

  int get keyBadge => app.catalog.news.length + app.catalog.newIds.length;

  List<(IconData, String, int)> get dests => [
        (Icons.chat_bubble_outline, T.of('chat'), 0),
        (Icons.folder_outlined, T.of('projects'), 0),
        (Icons.key_outlined, T.of('keys'), keyBadge),
        (Icons.lightbulb_outline, T.of('feedback'), 0),
        (Icons.tune, T.of('settings'), 0),
      ];

  Widget page() {
    // 그룹 게이트: 허용되기 전엔 프로젝트 채팅·프로젝트 화면을 잠근다(설정/키 화면은 열어 둠).
    if (!app.chatUnlocked && (tab == 0 || tab == 1)) return GroupGate(app);
    return switch (tab) {
      0 => ChatScreen(app),
      1 => ProjectsScreen(app),
      2 => KeysScreen(app),
      3 => FeedbackScreen(app),
      _ => SettingsScreen(app),
    };
  }

  Widget _badge(Widget icon, int n) => n == 0 ? icon : Badge(label: Text('$n'), child: icon);

  /// 참고 이미지 구조의 좌측 사이드바(PC·태블릿): 상단 아이콘줄 → 새 세션 → 만들기(하위) →
  /// 고정됨(프로젝트) → 폴더·최근 → 하단 고정(화면 바로가기). 프로젝트·세션을 그대로 노출한다.
  Widget _sidebar() {
    final cs = Theme.of(context).colorScheme;
    final fs = app.settings.fontScale;
    Widget sectionLabel(String s) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Text(s,
              style: TextStyle(fontSize: 11 * fs, color: cs.onSurfaceVariant, fontWeight: FontWeight.w600, letterSpacing: 0.4)),
        );
    Widget navTile(IconData ic, String label, int toTab, {int badge = 0, VoidCallback? onTap, Widget? trailing}) => ListTile(
          dense: true,
          selected: toTab >= 0 && tab == toTab,
          leading: _badge(Icon(ic, size: 20), badge),
          title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5 * fs)),
          trailing: trailing,
          onTap: onTap ?? () => setState(() => tab = toTab),
        );
    final projects = app.projects;
    final d = dests;
    return SizedBox(
      key: const Key('royalSidebar'),
      width: 248,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
          child: Row(children: [
            const IconButton(icon: Icon(Icons.menu, size: 20), onPressed: null),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.add_comment_outlined, size: 20),
              onPressed: () => setState(() {
                app.clearChat();
                tab = 0;
              }),
            ),
          ]),
        ),
        navTile(Icons.add_comment_outlined, T.s('새 세션'), 0, onTap: () => setState(() {
              app.clearChat();
              tab = 0;
            })),
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            dense: true,
            leading: const Icon(Icons.add, size: 20),
            title: Text(T.s('만들기'), style: TextStyle(fontSize: 13.5 * fs)),
            childrenPadding: const EdgeInsets.only(left: 12),
            children: [
              navTile(Icons.folder_open_outlined, T.s('프로젝트 연결'), 1),
              navTile(Icons.smart_toy_outlined, T.s('AI 연동'), 2),
            ],
          ),
        ),
        Expanded(
          child: ListView(padding: EdgeInsets.zero, children: [
            sectionLabel(T.s('고정됨')),
            if (projects.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                child: Text(T.s('고정된 프로젝트가 없습니다'), style: TextStyle(fontSize: 12 * fs, color: cs.onSurfaceVariant)),
              )
            else
              for (final p in projects)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.rocket_launch_outlined, size: 20),
                  title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5 * fs)),
                  trailing: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: p.order.isNotEmpty ? cs.primary : cs.outlineVariant, shape: BoxShape.circle),
                  ),
                  onTap: () => setState(() => tab = 1),
                ),
            sectionLabel(T.s('폴더')),
            navTile(Icons.history, T.s('최근 항목'), 1),
          ]),
        ),
        const Divider(height: 1),
        for (var i = 0; i < d.length; i++) navTile(d[i].$1, d[i].$2, i, badge: d[i].$3),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    final hinge = mq.displayFeatures.where((f) =>
        (f.type == DisplayFeatureType.hinge || f.type == DisplayFeatureType.fold) && f.bounds.height > f.bounds.width && f.bounds.left > 0);
    final mode = navModeFor(w, verticalHinge: hinge.isNotEmpty);
    final body = RbBackground(kind: app.settings.background, child: SafeArea(child: page()));

    final appBar = AppBar(
      titleSpacing: 16,
      title: Row(children: [
        // 시그니처 워드마크: ROYAL은 포인트 색, BOSS는 본문 색 (절제된 고급 느낌)
        Text.rich(
          TextSpan(children: [
            TextSpan(text: 'ROYAL', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
            const TextSpan(text: 'BOSS'),
          ]),
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 2.0, fontSize: 16 * app.settings.fontScale),
        ),
        // 지금 메인 채팅에서 쓰는 AI를 보이게 표시(설정 또는 "클로드로 답해"로 바꿈).
        // 좁은 화면에서 앱바가 넘치지 않도록 Flexible+FittedBox로 줄어들게 한다.
        Flexible(
          child: Builder(builder: (_) {
            final sel = app.settings.selectedProvider;
            final name = sel.isEmpty ? T.s('자동') : (app.catalog.byId(sel)?.name ?? sel);
            final mode = app.settings.switchMode == 'manual' ? T.s('수동') : T.s('자동');
            return Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Tooltip(
                message: T.s('메인 채팅 AI: {0} · 전환 {1} (설정에서 변경)', [name, mode]),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    avatar: const Icon(Icons.smart_toy_outlined, size: 16),
                    label: Text('AI · $name'),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
            );
          }),
        ),
        if (app.settings.safeMode) ...[
          const SizedBox(width: 12),
          Chip(label: Text(T.of('safeMode')), visualDensity: VisualDensity.compact),
        ],
      ]),
      actions: [
        if (app.updates.available)
          FadeTransition(
            opacity: Tween(begin: 0.35, end: 1.0).animate(blink),
            child: TextButton.icon(
              icon: const Badge(smallSize: 8, child: Icon(Icons.system_update_alt)),
              label: Text('${T.of('checkUpdate')} v${app.updates.latestVersion}'),
              onPressed: () => _update(context),
            ),
          ),
        if (app.locked)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Tooltip(message: T.s('관리자가 잠금을 설정했습니다'), child: const Icon(Icons.lock, color: Colors.redAccent)),
          ),
        const SizedBox(width: 8),
      ],
      bottom: app.notice == null
          ? null
          : PreferredSize(
              preferredSize: const Size.fromHeight(40),
              child: MaterialBanner(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                content: Text(app.notice!, maxLines: 2, overflow: TextOverflow.ellipsis),
                actions: [TextButton(onPressed: () => setState(() => app.notice = null), child: Text(T.s('닫기')))],
              ),
            ),
    );

    if (mode == NavMode.phone) {
      return Scaffold(
        appBar: appBar,
        body: Column(children: [StatusBar(app), Expanded(child: body)]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          height: 64,
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: [for (final d in dests) NavigationDestination(icon: _badge(Icon(d.$1), d.$3), label: d.$2)],
        ),
      );
    }

    Widget content;
    if (mode == NavMode.foldable) {
      // 펼친 폴더블: 힌지 왼쪽 = 화면, 오른쪽 = 상태 패널
      final h = hinge.first.bounds;
      content = Row(children: [
        SizedBox(width: h.left - 80, child: body),
        SizedBox(width: h.width),
        Expanded(child: StatusPanel(app)),
      ]);
    } else if (mode == NavMode.desktop) {
      content = Row(children: [
        Expanded(child: body),
        const VerticalDivider(width: 1),
        SizedBox(width: w >= 1200 ? 340 : 280, child: StatusPanel(app)),
      ]);
    } else {
      content = Column(children: [StatusBar(app), Expanded(child: body)]);
    }
    return Scaffold(
      appBar: appBar,
      body: Row(children: [_sidebar(), const VerticalDivider(width: 1), Expanded(child: content)]),
    );
  }

  Future<void> _update(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('${T.of('updateAvailable')} (v${app.updates.latestVersion})'),
        content: Text('${app.updates.latest?['notes'] ?? ''}\n\n${T.s('관리자가 "업데이트 시작"을 승인하면 설치가 진행됩니다.')}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(T.s('나중에'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(T.s('업데이트 요청'))),
        ],
      ),
    );
    if (ok != true) return;
    final r = await app.updates.start(onStatus: (s) => setState(() => app.notice = s));
    setState(() => app.notice = r);
  }
}
