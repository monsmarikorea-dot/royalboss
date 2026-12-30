import 'unreal_test_screen.dart';
import 'dart:io';
import 'dart:ui' show DisplayFeatureType;

import 'package:file_selector/file_selector.dart';

import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/frame.dart';
import '../core/session_import.dart';
import 'command_bar.dart';
import 'first_run.dart';
import '../core/i18n.dart';
import 'background.dart';
import 'chat_screen.dart';
import 'feedback_screen.dart';
import 'frame_bar.dart';
import 'free_ai_screen.dart';
import 'group_gate.dart';
import 'keys_screen.dart';
import 'projects_screen.dart';
import 'settings_screen.dart';
import 'status_bar.dart';
import 'usage_screen.dart';

/// 화면 크기에 맞춰 바뀌는 뼈대 (Material 3 창 크기 구간).
///  - 좁음(<600, 휴대폰): 아래 탭
///  - 중간(600~839, 접은 폴더블·태블릿 세로): 왼쪽 사이드바
///  - 넓음(≥840, PC·펼친 폴더블): 사이드바 + 오른쪽 상태 패널
///  - 폴더블 힌지가 세로로 있으면 힌지를 피해서 두 화면으로 나눔
/// 맨 위에는 항상 AI 프레임 바(ROYAL 로고 · 버전 · 프레임 선택)가 놓인다.
enum NavMode { phone, foldable, medium, desktop }

/// 폭(+세로 힌지 유무)만으로 레이아웃 구간을 고르는 순수 함수.
/// 위젯을 렌더하지 않고도 해상도 적응 로직을 회귀 테스트할 수 있게 분리.
NavMode navModeFor(double width, {bool verticalHinge = false}) {
  if (width < 600) return NavMode.phone;
  if (verticalHinge) return NavMode.foldable;
  if (width >= 840) return NavMode.desktop;
  return NavMode.medium;
}

/// 화면 하나(왼쪽 메뉴·아래 탭의 한 칸).
class NavDest {
  const NavDest(this.id, this.icon, this.label, [this.badge = 0]);
  final String id;
  final IconData icon;
  final String label;
  final int badge;
}

/// 지금 설정에서 보여야 하는 화면 목록(순서 포함) — 순수 함수라 규칙을 테스트로 고정한다.
/// 키·모델은 Free API를 켰을 때만 나오고, 그 자리(기본)는 Free AI 화면이다.
List<NavDest> navDests(AiFrame frame, {int keyBadge = 0}) => [
      NavDest('chat', Icons.chat_bubble_outline, T.of('chat')),
      NavDest('projects', Icons.folder_outlined, T.of('projects')),
      const NavDest('freeai', Icons.hub_outlined, 'Free AI'),
      if (frame.keysMenuVisible) NavDest('keys', Icons.key_outlined, T.of('keys'), keyBadge),
      NavDest('usage', Icons.data_usage, T.s('토큰')),
      NavDest('feedback', Icons.lightbulb_outline, T.of('feedback')),
      NavDest('settings', Icons.tune, T.of('settings')),
    ];

class Shell extends StatefulWidget {
  const Shell(this.app, {super.key});
  final AppState app;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with SingleTickerProviderStateMixin {
  String tab = 'chat';

  /// 상단 탭: main(기존 화면) | unreal(언리얼 엔진 게임 테스트).
  String topTab = 'main';
  late final AnimationController blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..repeat(reverse: true);

  @override
  void dispose() {
    blink.dispose();
    super.dispose();
  }

  AppState get app => widget.app;

  int get keyBadge => app.catalog.news.length + app.catalog.newIds.length;

  List<NavDest> get dests => navDests(app.frame, keyBadge: keyBadge).where((d) => app.menuOpen(d.id)).toList();

  /// 지금 보이는 탭(키·모델이 숨겨졌는데 그 탭에 있었다면 Free AI로).
  String get _tab {
    final d = dests;
    if (d.any((x) => x.id == tab)) return tab;
    return d.any((x) => x.id == 'freeai') ? 'freeai' : 'chat';
  }

  void _go(String id) => setState(() => tab = id);

  Widget page() {
    final t = _tab;
    // 그룹 게이트: 허용되기 전엔 프로젝트 채팅·프로젝트 화면을 잠근다(설정/키 화면은 열어 둠).
    // v1.5.6 첫 실행: 구글 로그인 → 로컬 AI → 둘째 로컬 AI·가져오기 → 무료 API. 끝나면 다시 나오지 않는다.
    if (FirstRun.enabled && app.isHub && !app.setupDone) return FirstRun(app);
    if (!app.chatUnlocked && t != 'settings') return GroupGate(app);
    return switch (t) {
      'chat' => ChatScreen(app),
      'projects' => ProjectsScreen(app),
      'freeai' => FreeAiScreen(app, onOpenKeys: () => _go('keys')),
      'keys' => KeysScreen(app),
      'usage' => UsageScreen(app),
      'feedback' => FeedbackScreen(app),
      _ => SettingsScreen(app),
    };
  }

  /// 상단 탭 메뉴: 프레임 바 바로 아래. 기존 화면 전체가 첫 탭, 그 옆에 기능 탭이 붙는다.
  Widget _topTabs() {
    final cs = Theme.of(context).colorScheme;
    Widget tabBtn(String id, IconData icon, String label) {
      final on = topTab == id;
      return InkWell(
        key: Key('top.$id'),
        onTap: () => setState(() => topTab = id),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: on ? cs.primary : Colors.transparent, width: 2))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16, color: on ? cs.primary : cs.onSurfaceVariant),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13 * app.settings.fontScale, fontWeight: on ? FontWeight.w700 : FontWeight.w500, color: on ? cs.primary : cs.onSurfaceVariant)),
            ),
          ]),
        ),
      );
    }

    return Material(
      color: cs.surface,
      child: Container(
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: cs.outlineVariant))),
        child: Row(children: [
          const SizedBox(width: 6),
          tabBtn('main', Icons.forum_outlined, T.s('AI 작업')),
          Flexible(child: tabBtn('unreal', Icons.sports_esports_outlined, T.s('언리얼 엔진 게임 테스트'))),
        ]),
      ),
    );
  }

  Widget _badge(Widget icon, int n) => n == 0 ? icon : Badge(label: Text('$n'), child: icon);

  /// 토큰 메뉴 아이콘: 고른 메이저의 남은 한도를 고리로 보여 준다(정보가 없으면 기본 아이콘).
  Widget _usageIcon(double size) {
    final w = UsageScreen.windowsFor(app);
    if (w.isEmpty) return Icon(Icons.data_usage, size: size);
    final left = w.map((x) => x.remainingPercent).reduce((a, b) => a < b ? a : b);
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        value: left / 100,
        strokeWidth: 3,
        backgroundColor: cs.outlineVariant,
        color: left < 15 ? cs.error : cs.primary,
      ),
    );
  }

  String? _usageTrailing() {
    final w = UsageScreen.windowsFor(app);
    if (w.isEmpty) return null;
    final left = w.map((x) => x.remainingPercent).reduce((a, b) => a < b ? a : b);
    return '${left.round()}%';
  }

  /// 참고 이미지 구조의 좌측 사이드바(PC·태블릿): 상단 아이콘줄 → 새 세션 → 만들기(하위) →
  /// 고정됨(프로젝트) → 폴더·최근 → 하단 고정(화면 바로가기). 프로젝트·세션을 그대로 노출한다.
  Widget _sidebar() {
    final cs = Theme.of(context).colorScheme;
    final fs = app.settings.fontScale;
    final cur = _tab;
    Widget sectionLabel(String s) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Text(s,
              style: TextStyle(fontSize: 11 * fs, color: cs.onSurfaceVariant, fontWeight: FontWeight.w600, letterSpacing: 0.4)),
        );
    Widget navTile(Widget leading, String label, String toTab, {VoidCallback? onTap, String? trailing, Key? key}) => ListTile(
          key: key,
          dense: true,
          selected: toTab.isNotEmpty && cur == toTab,
          leading: leading,
          title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5 * fs)),
          trailing: trailing == null ? null : Text(trailing, style: TextStyle(fontSize: 11.5 * fs, color: cs.onSurfaceVariant, fontWeight: FontWeight.w700)),
          onTap: onTap ?? () => _go(toTab),
        );
    void newSession() => setState(() {
          app.clearChat();
          app.openSession('', '');
          tab = 'chat';
        });
    final projects = app.projects;
    return SizedBox(
      key: const Key('royalSidebar'),
      width: 248,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
          child: Row(children: [
            const IconButton(icon: Icon(Icons.menu, size: 20), onPressed: null),
            const Spacer(),
            IconButton(icon: const Icon(Icons.add_comment_outlined, size: 20), onPressed: newSession),
          ]),
        ),
        navTile(const Icon(Icons.add_comment_outlined, size: 20), T.s('새 세션'), '', onTap: newSession),
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            dense: true,
            leading: const Icon(Icons.add, size: 20),
            title: Text(T.s('만들기'), style: TextStyle(fontSize: 13.5 * fs)),
            childrenPadding: const EdgeInsets.only(left: 12),
            children: [
              if (app.menuOpen('projects'))
                navTile(const Icon(Icons.folder_open_outlined, size: 20), T.s('프로젝트 연결'), '', onTap: () => _go('projects')),
              if (app.menuOpen('freeai'))
                navTile(const Icon(Icons.smart_toy_outlined, size: 20), T.s('AI 연동'), '', onTap: () => _go('freeai')),
            ],
          ),
        ),
        Expanded(
          child: ListView(padding: EdgeInsets.zero, children: [
            // 쓰던 프로젝트·세션을 맨 위에: 아래 기능 메뉴에 밀려 스크롤해야만 보이던 문제(v1.5.6) 수정.
            ..._importedSection(sectionLabel),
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
                  onTap: () => _go('projects'),
                ),
            sectionLabel(T.s('폴더')),
            navTile(const Icon(Icons.history, size: 20), T.s('최근 항목'), '', onTap: () => _go('projects')),
          ]),
        ),
        const Divider(height: 1),
        for (final d in dests)
          navTile(
            d.id == 'usage' ? _usageIcon(18) : _badge(Icon(d.icon, size: 20), d.badge),
            d.id == 'usage' && app.frame.isMajor ? T.s('{0} 토큰', [AiFrame.names[app.frame.main]!]) : d.label,
            d.id,
            trailing: d.id == 'usage' ? _usageTrailing() : null,
            key: Key('nav.${d.id}'),
          ),
      ]),
    );
  }

  /// v1.5.6: 이 PC에서 쓰던 Claude Code·Codex·Gemini 프로젝트·세션(Claude는 프로젝트 → 세션 구성 그대로, 최근 순).
  List<Widget> _importedSection(Widget Function(String) sectionLabel) {
    final cs = Theme.of(context).colorScheme;
    final fs = app.settings.fontScale;
    final groups = SessionImport.bySource(app.imported);
    return [
      sectionLabel(T.s('쓰던 프로젝트·세션')),
      if (groups.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
          child: Text(T.s('이 PC에서 찾은 Claude Code·Codex·Gemini 기록이 아직 없어요'), style: TextStyle(fontSize: 12 * fs, color: cs.onSurfaceVariant)),
        ),
      for (final e in groups.entries) ...[
        Padding(
          key: Key('import.src.${e.key}'),
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
          child: Text(SessionImport.sourceNames[e.key]!, style: TextStyle(fontSize: 11.5 * fs, fontWeight: FontWeight.w700, color: cs.primary)),
        ),
        for (final (i, p) in e.value.indexed)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              key: Key('import.proj.${e.key}.${p.name}'),
              dense: true,
              initiallyExpanded: i == 0 && e.key == 'claude',
              tilePadding: const EdgeInsets.only(left: 12, right: 8),
              childrenPadding: const EdgeInsets.only(left: 16),
              leading: const Icon(Icons.folder_outlined, size: 18),
              title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13 * fs, fontWeight: FontWeight.w600)),
              trailing: Text('${p.sessions.length}', style: TextStyle(fontSize: 11 * fs, color: cs.onSurfaceVariant)),
              children: [
                for (final ss in p.sessions.take(40))
                  ListTile(
                    key: Key('import.sess.${ss.id}'),
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    selected: app.sessionKey == '${e.key}:${ss.id}',
                    title: Text(ss.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5 * fs)),
                    onTap: () {
                      app.openSession('${e.key}:${ss.id}', ss.title);
                      _go('chat');
                    },
                  ),
                if (p.sessions.length > 40)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 8, 6),
                    child: Text(T.s('세션 {0}개 더 있어요', [p.sessions.length - 40]), style: TextStyle(fontSize: 11.5 * fs, color: cs.onSurfaceVariant)),
                  ),
              ],
            ),
          ),
      ],
      ListTile(
        key: const Key('import.web'),
        dense: true,
        leading: const Icon(Icons.upload_file, size: 18),
        title: Text(T.s('웹 대화 내보내기 파일 넣기'), style: TextStyle(fontSize: 12.5 * fs)),
        subtitle: Text(T.s('claude.ai·ChatGPT의 conversations.json'), style: TextStyle(fontSize: 11 * fs)),
        onTap: _importWeb,
      ),
    ];
  }

  Future<void> _importWeb() async {
    final f = await openFile(acceptedTypeGroups: const [XTypeGroup(label: 'JSON', extensions: ['json'])]);
    if (f == null) return;
    String? projects;
    try {
      final pj = File('${File(f.path).parent.path}${Platform.pathSeparator}projects.json');
      if (await pj.exists()) projects = await pj.readAsString();
    } catch (_) {}
    final n = await app.importExport(await f.readAsString(), projectsJson: projects);
    if (!mounted) return;
    setState(() => app.notice = n == 0
        ? T.s('이 파일에서 대화 목록을 찾지 못했어요. 내보내기 안의 conversations.json을 골라 주세요.')
        : T.s('웹 대화 {0}개를 왼쪽 메뉴에 넣었어요', [n]));
  }

  String _companyText(String key) {
    final p = key.split('|');
    final where = p.length > 1 && p[1] == 'nas' ? T.s('회사 NAS 공유 폴더') : T.s('회사 구글 드라이브');
    return T.s('이 계정은 {0} 소속입니다. 공유 자료(리서치·만든 툴 목록 등)는 개인 드라이브가 아니라 {1}에 저장됩니다. 비밀 값과 개인정보는 올리지 않습니다.', [p.first, where]);
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    final hinge = mq.displayFeatures.where((f) =>
        (f.type == DisplayFeatureType.hinge || f.type == DisplayFeatureType.fold) && f.bounds.height > f.bounds.width && f.bounds.left > 0);
    final mode = navModeFor(w, verticalHinge: hinge.isNotEmpty);
    // 상단 프레임 바가 위쪽 안전영역을 차지하므로 본문은 위쪽 여백을 다시 잡지 않는다.
    final body = RbBackground(kind: app.settings.background, child: SafeArea(top: false, child: page()));

    final top = Column(mainAxisSize: MainAxisSize.min, children: [
      if (mode == NavMode.phone)
        FrameBar(app, blink: blink, compact: true, onUpdate: () => _update(context))
      else
        CommandBar(app, blink: blink, onUpdate: () => _update(context)),
      _topTabs(),
      // 회사 저장소 안내·동의(회사 그룹 사용자, 처음 한 번 또는 회사 설정이 바뀌었을 때).
      if ((app.settings.getString('company.key') ?? '').isNotEmpty && (app.settings.getString('company.consent') ?? '').isEmpty)
        MaterialBanner(
          key: const Key('company.banner'),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          content: Text(_companyText(app.settings.getString('company.key')!), maxLines: 3, overflow: TextOverflow.ellipsis),
          actions: [
            TextButton(
              key: const Key('company.ok'),
              onPressed: () async {
                await app.settings.setString('company.consent', DateTime.now().toIso8601String());
                setState(() {});
              },
              child: Text(T.s('확인했습니다')),
            ),
          ],
        ),
      if (app.notice != null)
        MaterialBanner(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          content: Text(app.notice!, maxLines: 2, overflow: TextOverflow.ellipsis),
          actions: [TextButton(onPressed: () => setState(() => app.notice = null), child: Text(T.s('닫기')))],
        ),
    ]);

    // 상단 탭 "언리얼 엔진 게임 테스트": 한 페이지를 화면 전체에 쓴다(확인 전이면 잠금 화면).
    if (topTab == 'unreal') {
      return Scaffold(
        body: Column(children: [
          top,
          Expanded(child: RbBackground(kind: app.settings.background, child: SafeArea(top: false, child: app.chatUnlocked ? UnrealTestScreen(app) : GroupGate(app)))),
        ]),
      );
    }

    if (mode == NavMode.phone) {
      final d = dests;
      final i = d.indexWhere((x) => x.id == _tab);
      return Scaffold(
        body: Column(children: [top, StatusBar(app), Expanded(child: body)]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: i < 0 ? 0 : i,
          height: 64,
          // 대상이 6개를 넘으면 칸이 좁아 긴 글자(독일어 등)가 넘친다 → 아이콘만, 이름은 길게 누르면 보인다.
          labelBehavior: d.length > 5 ? NavigationDestinationLabelBehavior.alwaysHide : NavigationDestinationLabelBehavior.onlyShowSelected,
          onDestinationSelected: (n) => _go(d[n].id),
          destinations: [
            for (final x in d)
              NavigationDestination(key: Key('nav.${x.id}'), icon: _badge(Icon(x.icon), x.badge), label: x.label, tooltip: x.label),
          ],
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
      body: Column(children: [
        top,
        Expanded(child: Row(children: [_sidebar(), const VerticalDivider(width: 1), Expanded(child: content)])),
      ]),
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
