import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/i18n.dart';
import '../core/project_templates.dart';
import '../hub/cli.dart';
import 'savings_view.dart';

/// 프로젝트: Claude Code · Gemini CLI · Codex CLI 연동 상태 + 연결된 프로젝트 + 명령·기록.
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen(this.app, {super.key});
  final AppState app;
  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  Project? open;
  final prompt = TextEditingController();
  AppState get app => widget.app;

  @override
  void dispose() {
    prompt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    if (!app.isHub) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            app.remoteMode
                ? T.s('PC 허브에 연결되어 있습니다.\n채팅에서 "@프로젝트이름 할 일" 또는 "프로젝트 연결해줘"라고 말하면 PC에서 실행됩니다.')
                : T.s('프로젝트는 PC(허브)에서 실행됩니다.\n설정 → 허브 연결에서 PC의 연결 코드를 넣으면 여기서 말로 부릴 수 있습니다.'),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      FlowBoardView(app),
      Text(T.s('코딩 AI 연동'), style: th.textTheme.titleSmall),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final t in cliTools)
          (app.cli.installed[t.id] ?? false)
              ? Chip(avatar: const Icon(Icons.check, size: 16, color: Color(0xFF3DDC84)), label: Text(t.name))
              : ActionChip(avatar: const Icon(Icons.add_link, size: 16), label: Text(T.s('{0} 연동', [t.name])), onPressed: () => app.send('${t.aliases.first} 연동해줘')),
      ]),
      const SizedBox(height: 20),
      Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, children: [
        Text('${T.of('projects')} (${app.projects.length})', style: th.textTheme.titleSmall),
        TextButton.icon(icon: const Icon(Icons.search), label: Text(T.s('자동으로 찾기')), onPressed: () => app.send('프로젝트 연결해줘')),
        TextButton.icon(icon: const Icon(Icons.create_new_folder_outlined), label: Text(T.of('addProject')), onPressed: _addByPath),
      ]),
      if (app.projects.isEmpty)
        Padding(padding: const EdgeInsets.all(16), child: Text(T.s('아직 연결된 프로젝트가 없습니다. "자동으로 찾기"를 누르세요.'), style: TextStyle(color: th.hintColor))),
      for (final p in app.projects) _project(p, th),
      ..._imported(th),
    ]);
  }

  /// 가져온 프로젝트 연결: 그 폴더에 새 파일을 만들기 전에 이름을 보여 주고 묻는다.
  Future<void> _link(String path, String name) async {
    final miss = ProjectTemplates.missing(path, name);
    var make = false;
    if (miss.isNotEmpty) {
      make = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: Text(T.s('프로젝트 틀 파일을 만들까요?')),
              content: Text(T.s('{0} 폴더에 아래 파일이 없어요. 만들면 AI가 할 일·결정·버그를 이 파일에 적어 가며 일해요.\n\n{1}', [path, miss.join('\n')])),
              actions: [
                TextButton(key: const Key('projects.tpl.no'), onPressed: () => Navigator.pop(c, false), child: Text(T.s('만들지 않고 연결'))),
                FilledButton(key: const Key('projects.tpl.yes'), onPressed: () => Navigator.pop(c, true), child: Text(T.s('만들고 연결'))),
              ],
            ),
          ) ??
          false;
    }
    if (!mounted) return;
    setState(() => app.importProject(path, templates: make));
  }

  /// 이 PC의 Claude Code·Codex·Gemini 기록에서 찾은 프로젝트. 누르면 위 목록에 연결된다.
  List<Widget> _imported(ThemeData th) {
    final linked = {for (final p in app.projects) p.path.toLowerCase().replaceAll('\\', '/')};
    final list = [
      for (final p in app.imported)
        if (p.path.isNotEmpty && !p.source.endsWith('-web')) p
    ];
    if (list.isEmpty) return const [];
    return [
      const SizedBox(height: 20),
      Text(T.s('이 PC에서 쓰던 프로젝트 ({0})', [list.length]), key: const Key('projects.imported'), style: th.textTheme.titleSmall),
      Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 6),
        child: Text(T.s('Claude Code·Codex·Gemini 기록에서 찾았어요. "연결"을 누르면 위 목록에 들어가 여기서 일을 시킬 수 있어요.'),
            style: TextStyle(fontSize: 12, color: th.hintColor)),
      ),
      for (final p in list)
        ListTile(
          dense: true,
          leading: const Icon(Icons.history, size: 20),
          title: Text('${p.name} · ${T.s('세션 {0}개', [p.sessions.length])}'),
          subtitle: Text(p.path, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: linked.contains(p.path.toLowerCase().replaceAll('\\', '/'))
              ? const Icon(Icons.check, size: 18, color: Color(0xFF3DDC84))
              : TextButton(
                  key: Key('projects.link.${p.name}'),
                  onPressed: () => _link(p.path, p.name),
                  child: Text(T.s('연결')),
                ),
        ),
    ];
  }

  Widget _project(Project p, ThemeData th) {
    final expanded = open == p;
    final log = app.jobLog[p.name] ?? const [];
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(children: [
        ListTile(
          leading: Icon(p.activeCli != null && app.cli.running > 0 ? Icons.play_circle : Icons.folder_outlined),
          title: Text(p.name),
          subtitle: Text(p.path, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Icon(expanded ? Icons.expand_less : Icons.expand_more),
          onTap: () => setState(() => open = expanded ? null : p),
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(T.s('AI 순서 (토큰이 떨어지면 다음으로 인계) · 끌어서 바꾸기'), style: th.textTheme.labelMedium),
              SizedBox(
                height: 44,
                child: ReorderableListView(
                  scrollDirection: Axis.horizontal,
                  buildDefaultDragHandles: true,
                  onReorderItem: (a, b) => setState(() {
                    final x = p.order.removeAt(a);
                    p.order.insert(b, x);
                    app.saveLocal();
                  }),
                  children: [
                    for (final (i, c) in p.order.indexed)
                      Padding(key: ValueKey(c), padding: const EdgeInsets.only(right: 6), child: Chip(label: Text('${i + 1}. ${cliTools.firstWhere((t) => t.id == c).name}'))),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: prompt, decoration: InputDecoration(hintText: T.s('이 프로젝트에 시킬 일'), isDense: true), onSubmitted: (_) => _run(p))),
                const SizedBox(width: 8),
                FilledButton(onPressed: () => _run(p), child: Text(T.of('run'))),
                const SizedBox(width: 4),
                IconButton(tooltip: T.s('멈추기'), icon: const Icon(Icons.stop_circle_outlined), onPressed: () => app.cli.stopAll()),
                IconButton(tooltip: T.s('연결 해제'), icon: const Icon(Icons.link_off), onPressed: () => app.removeProject(p)),
              ]),
              if (log.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  height: 220,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(border: Border.all(color: th.dividerColor), borderRadius: BorderRadius.circular(6)),
                  child: ListView(reverse: true, children: [
                    for (final e in log.reversed.take(300))
                      Text(e.text,
                          style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12.5,
                              color: switch (e.kind) { 'switch' => Colors.orange, 'error' => Colors.redAccent, 'done' => const Color(0xFF3DDC84), _ => null })),
                  ]),
                ),
            ]),
          ),
      ]),
    );
  }

  Future<void> _run(Project p) async {
    final t = prompt.text.trim();
    if (t.isEmpty) return;
    prompt.clear();
    await app.runProject(p, t);
  }

  Future<void> _addByPath() async {
    final c = TextEditingController();
    final path = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(T.of('addProject')),
        content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(hintText: r'D:\PROJECT\이름')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(T.s('취소'))),
          FilledButton(onPressed: () => Navigator.pop(d, c.text), child: Text(T.s('연결'))),
        ],
      ),
    );
    if (path != null && path.trim().isNotEmpty) await app.send('${path.trim()} 연결해줘');
  }
}
