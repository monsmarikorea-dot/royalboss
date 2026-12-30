import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/ai_board.dart';
import '../core/frame.dart';
import '../core/i18n.dart';
import '../core/updates.dart' show appVersion;

/// 휴대폰 앱(v1.5.7) = PC 설치판의 가벼운 리모컨.
/// PC와 같은 메뉴(채팅·프로젝트·지휘판·토큰·설정)로 PC 기능을 불러 쓰고, 실행·저장은 모두 PC가 한다.
/// 휴대폰에는 자기 AI·키·로컬 AI가 없다.
class RemoteHome extends StatelessWidget {
  const RemoteHome(this.app, {super.key});
  final AppState app;

  @override
  Widget build(BuildContext context) => app.settings.hubUrl.isEmpty ? _PairView(app) : RemoteApp(app);
}

/// 처음: PC의 연결 코드를 붙여 넣어 짝을 맺는다.
class _PairView extends StatefulWidget {
  const _PairView(this.app);
  final AppState app;
  @override
  State<_PairView> createState() => _PairViewState();
}

class _PairViewState extends State<_PairView> {
  final code = TextEditingController();
  String msg = '';
  bool busy = false;

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 24),
          Text('ROYALBOSS', textAlign: TextAlign.center, style: th.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(T.s('PC ROYALBOSS 리모트'), textAlign: TextAlign.center, style: th.textTheme.titleMedium),
          const SizedBox(height: 24),
          Text(T.s('PC ROYALBOSS → 설정 → 휴대폰 연결 허용을 켜고, 나오는 연결 코드를 여기에 붙여 넣으세요. 연결하면 PC의 기능을 휴대폰에서 그대로 쓸 수 있고, 실행은 PC가 합니다.')),
          const SizedBox(height: 16),
          TextField(controller: code, decoration: InputDecoration(labelText: T.s('PC의 {0} 붙여넣기', [T.of('pairCode')]), border: const OutlineInputBorder())),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: busy
                ? null
                : () async {
                    setState(() => busy = true);
                    final r = await widget.app.pairWithHub(code.text);
                    if (mounted) {
                      setState(() {
                        busy = false;
                        msg = r;
                      });
                    }
                  },
            child: Text(T.s('연결')),
          ),
          if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(msg)),
          const SizedBox(height: 12),
          Text(T.s('PC의 IP가 바뀌어도 같은 와이파이에서 자동으로 다시 찾습니다.'), style: th.textTheme.bodySmall),
        ]),
      ),
    );
  }
}

/// PC와 주고받기: 상태는 짧은 간격으로 받아 오고(바뀐 때만 내용이 옴), 조작은 PC에 부탁한다.
class RemoteLink extends ChangeNotifier {
  RemoteLink(this.app, {http.Client? client}) : _http = client ?? http.Client();
  final AppState app;
  final http.Client _http;
  Map<String, dynamic> state = {};
  String tag = '';
  bool online = false;
  int fails = 0;
  String? error;
  Timer? _timer;
  bool _closed = false;

  Map<String, String> get _headers => {'authorization': 'Bearer ${app.settings.hubToken}', 'content-type': 'application/json'};
  Uri _u(String sub, [Map<String, String>? q]) => Uri.parse('${app.settings.hubUrl}/api/remote/$sub').replace(queryParameters: q);

  void start() => unawaited(poll());

  Future<void> poll() async {
    _timer?.cancel();
    if (_closed) return;
    try {
      final r = await _http.get(_u('state', tag.isEmpty ? null : {'since': tag}), headers: _headers).timeout(const Duration(seconds: 6));
      if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
      final j = (jsonDecode(utf8.decode(r.bodyBytes)) as Map).cast<String, dynamic>();
      tag = '${j['tag'] ?? ''}';
      if (j['same'] != true) state = j;
      online = true;
      fails = 0;
      if (!_closed) notifyListeners();
    } catch (_) {
      fails++;
      if ((online || fails == 1) && !_closed) {
        online = false;
        notifyListeners();
      }
      // PC IP가 바뀌었을 수 있으니 몇 번 실패하면 같은 와이파이에서 다시 찾는다.
      if (fails % 3 == 0) unawaited(app.findHub());
    }
    if (_closed) return;
    final busy = state['busy'] == true || ((state['running'] as num?) ?? 0) > 0;
    _timer = Timer(online ? Duration(milliseconds: busy ? 800 : 1500) : Duration(seconds: fails < 5 ? 2 : 5), () => unawaited(poll()));
  }

  /// PC 기능 하나를 실행한다. 끝나면 바로 상태를 다시 받는다.
  Future<Map<String, dynamic>> call(String m, [Map<String, dynamic> a = const {}]) async {
    try {
      final r = await _http.post(_u('call'), headers: _headers, body: jsonEncode({'m': m, 'a': a})).timeout(const Duration(seconds: 15));
      final j = (jsonDecode(utf8.decode(r.bodyBytes)) as Map).cast<String, dynamic>();
      error = j['ok'] == false ? '${j['error'] ?? ''}' : null;
      unawaited(poll());
      if (!_closed) notifyListeners();
      return j;
    } catch (e) {
      error = T.s('PC와 연결이 끊겼습니다. 다시 연결합니다…');
      if (!_closed) notifyListeners();
      return {'ok': false};
    }
  }

  @override
  void dispose() {
    _closed = true;
    _timer?.cancel();
    _http.close();
    super.dispose();
  }
}

class RemoteApp extends StatefulWidget {
  const RemoteApp(this.app, {super.key, this.link});
  final AppState app;
  final RemoteLink? link; // 테스트용
  @override
  State<RemoteApp> createState() => _RemoteAppState();
}

class _RemoteAppState extends State<RemoteApp> {
  late final RemoteLink link = widget.link ?? RemoteLink(widget.app);
  String tab = 'chat';

  @override
  void initState() {
    super.initState();
    link.start();
  }

  @override
  void dispose() {
    if (widget.link == null) link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      ('chat', Icons.chat_bubble_outline, T.of('chat')),
      ('projects', Icons.folder_outlined, T.of('projects')),
      ('board', Icons.hub_outlined, T.s('지휘판')),
      ('usage', Icons.data_usage, T.s('토큰')),
      ('settings', Icons.tune, T.of('settings')),
    ];
    return ListenableBuilder(
      listenable: link,
      builder: (context, _) {
        final s = link.state;
        final frame = (s['frame'] as Map?) ?? const {};
        final body = switch (tab) {
          'projects' => _Projects(link, onOpenSession: () => setState(() => tab = 'chat')),
          'board' => _Board(link),
          'usage' => _Usage(link),
          'settings' => _RemoteSettings(widget.app, link),
          _ => _Chat(link),
        };
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 48,
            titleSpacing: 12,
            title: Row(children: [
              Icon(Icons.circle, size: 10, color: link.online ? Colors.green : Colors.redAccent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  link.online
                      ? [
                          'PC',
                          if ('${frame['label'] ?? ''}'.isNotEmpty) '${frame['label']}',
                          if (s['current'] != null) T.s('지금: {0}', [s['current']]),
                        ].join(' · ')
                      : T.s('PC와 연결이 끊겼습니다. 다시 연결합니다…'),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              if (s['busy'] == true) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            ]),
          ),
          body: Column(children: [
            if (link.error != null && link.error!.isNotEmpty)
              MaterialBanner(content: Text(link.error!), actions: [TextButton(onPressed: () => setState(() => link.error = null), child: const Text('OK'))]),
            // 오래 못 붙으면 흔한 원인을 알려 준다(PC 꺼짐·절전, 다른 와이파이, 윈도우 방화벽).
            if (!link.online && link.fails >= 3)
              Container(
                  width: double.infinity,
                  color: Theme.of(context).colorScheme.errorContainer,
                  padding: const EdgeInsets.all(8),
                  child: Text(T.s('PC에 닿지 않습니다. PC가 켜져 있고 절전 상태가 아닌지, 같은 와이파이인지, 윈도우 방화벽에서 ROYALBOSS가 허용됐는지 확인하세요.'))),
            // PC와 휴대폰 버전이 다르면 알린다(PC에서 받은 업데이트로 맞추면 된다).
            if (link.online && s['version'] != null && s['version'] != appVersion)
              Container(
                  width: double.infinity,
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  padding: const EdgeInsets.all(8),
                  child: Text(T.s('PC는 v{0}, 휴대폰은 v{1}입니다. 설정에서 업데이트해 버전을 맞추세요.', [s['version'], appVersion]))),
            if (s['notice'] != null && '${s['notice']}'.isNotEmpty)
              Container(
                  width: double.infinity,
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  padding: const EdgeInsets.all(8),
                  child: Text('${s['notice']}')),
            Expanded(child: s.isEmpty && tab != 'settings' ? Center(child: Text(T.s('PC ROYALBOSS가 켜져 있고 같은 와이파이인지 확인하세요'))) : body),
          ]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tabs.indexWhere((t) => t.$1 == tab),
            onDestinationSelected: (i) => setState(() => tab = tabs[i].$1),
            destinations: [for (final t in tabs) NavigationDestination(icon: Icon(t.$2), label: t.$3)],
          ),
        );
      },
    );
  }
}

// ───── 채팅: PC 채팅을 그대로 보고, 보낸 말은 PC에서 처리 ─────
class _Chat extends StatefulWidget {
  const _Chat(this.link);
  final RemoteLink link;
  @override
  State<_Chat> createState() => _ChatState();
}

class _ChatState extends State<_Chat> {
  final input = TextEditingController();

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = input.text.trim();
    if (t.isEmpty) return;
    input.clear();
    await widget.link.call('send', {'text': t});
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final s = widget.link.state;
    final msgs = ((s['chat'] as List?) ?? const []).cast<Map>();
    final session = (s['session'] as Map?) ?? const {};
    return Column(children: [
      if ('${session['title'] ?? ''}'.isNotEmpty)
        ListTile(
          dense: true,
          leading: const Icon(Icons.history, size: 18),
          title: Text('${session['title']}', overflow: TextOverflow.ellipsis),
          trailing: TextButton(onPressed: () => widget.link.call('openSession', {'key': '', 'title': ''}), child: Text(T.s('새 세션'))),
        ),
      Expanded(
        child: ListView.builder(
          reverse: true,
          padding: const EdgeInsets.all(8),
          itemCount: msgs.length,
          itemBuilder: (_, i) {
            final m = msgs[msgs.length - 1 - i];
            final me = m['role'] == 'user';
            final sys = m['system'] == true;
            return Align(
              alignment: me ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 3),
                padding: const EdgeInsets.all(10),
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.85),
                decoration: BoxDecoration(
                  color: sys
                      ? th.colorScheme.surfaceContainerHighest
                      : me
                          ? th.colorScheme.primaryContainer
                          : th.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SelectableText('${m['text']}'),
                  if (m['via'] != null) Text('${m['via']}', style: th.textTheme.labelSmall),
                ]),
              ),
            );
          },
        ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 4, 8),
          child: Row(children: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (v) => widget.link.call(v),
              itemBuilder: (_) => [PopupMenuItem(value: 'clearChat', child: Text(T.s('대화 지우기')))],
            ),
            Expanded(
              child: TextField(
                key: const Key('remote-chat-input'),
                controller: input,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(hintText: T.s('PC에 말하기 (명령·질문 모두 PC가 처리)'), border: const OutlineInputBorder(), isDense: true),
              ),
            ),
            IconButton(tooltip: T.s('보내기'), icon: const Icon(Icons.send), onPressed: s['busy'] == true ? null : _send),
          ]),
        ),
      ),
    ]);
  }
}

// ───── 프로젝트·세션 ─────
class _Projects extends StatelessWidget {
  const _Projects(this.link, {required this.onOpenSession});
  final RemoteLink link;
  final VoidCallback onOpenSession;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final s = link.state;
    final ps = ((s['projects'] as List?) ?? const []).cast<Map>();
    final imp = ((s['imported'] as List?) ?? const []).cast<Map>();
    return ListView(padding: const EdgeInsets.all(8), children: [
      if (ps.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(T.s('PC에 등록된 프로젝트가 없습니다'))),
      for (final p in ps) _ProjectCard(link, p),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: Text(T.s('쓰던 프로젝트·세션'), style: th.textTheme.titleSmall)),
        IconButton(tooltip: T.s('다시 읽기'), icon: const Icon(Icons.refresh), onPressed: () => link.call('refreshImported')),
      ]),
      for (final p in imp)
        ExpansionTile(
          title: Text('${p['name']}', overflow: TextOverflow.ellipsis),
          subtitle: Text('${p['sourceName']}'),
          children: [
            for (final x in ((p['sessions'] as List?) ?? const []).cast<Map>())
              ListTile(
                dense: true,
                title: Text('${x['title']}', overflow: TextOverflow.ellipsis),
                onTap: () async {
                  await link.call('openSession', {'key': x['key'], 'title': x['title']});
                  onOpenSession();
                },
              ),
          ],
        ),
    ]);
  }
}

class _ProjectCard extends StatefulWidget {
  const _ProjectCard(this.link, this.p);
  final RemoteLink link;
  final Map p;
  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  final prompt = TextEditingController();

  @override
  void dispose() {
    prompt.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final t = prompt.text.trim();
    if (t.isEmpty) return;
    prompt.clear();
    await widget.link.call('run', {'project': widget.p['name'], 'prompt': t});
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final log = ((p['log'] as List?) ?? const []).cast<Map>();
    final running = p['running'] == true;
    return Card(
      child: ExpansionTile(
        leading: Icon(running ? Icons.play_circle : Icons.folder_outlined, color: running ? Colors.green : null),
        title: Text('${p['name']}'),
        subtitle: Text(p['lastLine'] == null ? '${p['activeCli'] ?? ''}' : '${p['lastLine']}', maxLines: 1, overflow: TextOverflow.ellipsis),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        children: [
          if (log.isNotEmpty)
            Container(
              height: 160,
              width: double.infinity,
              padding: const EdgeInsets.all(6),
              color: Colors.black87,
              child: ListView(reverse: true, children: [
                for (final e in log.reversed)
                  Text('${e['text']}',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 11, color: e['kind'] == 'error' ? Colors.redAccent : Colors.white70)),
              ]),
            ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
                child: TextField(
                    controller: prompt,
                    onSubmitted: (_) => _run(),
                    decoration: InputDecoration(hintText: T.s('이 프로젝트에 시킬 일'), isDense: true))),
            IconButton(tooltip: T.s('보내기'), icon: const Icon(Icons.send), onPressed: _run),
            if (running) IconButton(tooltip: T.s('멈추기'), icon: const Icon(Icons.stop_circle_outlined), onPressed: () => widget.link.call('stop')),
          ]),
        ],
      ),
    );
  }
}

// ───── 지휘판: 어느 AI로 일하는지 보고 바꾸기 ─────
class _Board extends StatelessWidget {
  const _Board(this.link);
  final RemoteLink link;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final s = link.state;
    final f = (s['frame'] as Map?) ?? const {};
    final conn = ((f['connected'] as Map?) ?? const {}).cast<String, dynamic>();
    final local = (s['local'] as Map?) ?? const {};
    final models = ((local['models'] as List?) ?? const []).cast<Object?>();
    final assign = (s['assign'] as Map?) ?? const {};
    final targets = ((assign['targets'] as Map?) ?? const {}).cast<String, dynamic>();
    final rules = (s['rules'] as Map?) ?? const {};
    List<String> list(Object? v) => v is List ? [for (final x in v) '$x'] : const [];
    final up = list(rules['upper']), low = list(rules['lower']);
    Widget dot(bool on) => Icon(Icons.circle, size: 9, color: on ? Colors.green : Colors.grey);
    return ListView(padding: const EdgeInsets.all(12), children: [
      Text(T.s('로컬 AI'), style: th.textTheme.titleSmall),
      ListTile(
        dense: true,
        leading: dot(local['up'] == true),
        title: Text(local['up'] == true ? (models.isEmpty ? T.s('켜짐') : models.join(', ')) : T.s('꺼짐')),
      ),
      const Divider(),
      Text(T.s('메인 AI'), style: th.textTheme.titleSmall),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final id in AiFrame.mains)
          ChoiceChip(
            avatar: dot(conn[id] == true),
            label: Text(AiFrame.names[id] ?? id),
            selected: f['main'] == id,
            onSelected: (_) => link.call('frameMain', {'id': id}),
          ),
      ]),
      const SizedBox(height: 8),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final id in AiFrame.companions)
          FilterChip(
            avatar: dot(conn[id] == true),
            label: Text(AiFrame.names[id] ?? id),
            selected: f['companion'] == id,
            onSelected: (_) => link.call('frameCompanion', {'id': id}),
          ),
      ]),
      for (final id in [...AiFrame.mains, ...AiFrame.companions])
        if ((f['main'] == id || f['companion'] == id) && conn[id] != true)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.link),
              label: Text(T.s('PC에서 {0} 연결하기', [AiFrame.names[id] ?? id])),
              onPressed: () => link.call('connect', {'id': id}),
            ),
          ),
      const Divider(),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(T.s('이 세션의 AI 배정: 자동')),
        value: assign['auto'] != false,
        onChanged: (v) => link.call('assign', {'auto': v}),
      ),
      for (final k in SessionAssign.kinds)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(child: Text(SessionAssign.kindName(k))),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                for (final c in SessionAssign.choices) ButtonSegment(value: c, label: Text(SessionAssign.choiceName(c), style: const TextStyle(fontSize: 12)))
              ],
              selected: {'${targets[k] ?? SessionAssign.defaults[k]}'},
              onSelectionChanged: assign['auto'] == false ? (v) => link.call('assign', {'kind': k, 'to': v.first}) : null,
            ),
          ]),
        ),
      const Divider(),
      // 규칙: PC와 같이 지금 적용 중인 규칙을 본다(추가·수정은 PC처럼 관리자 툴의 "규칙" 메뉴에서).
      ExpansionTile(
        key: const Key('remote-rules'),
        tilePadding: EdgeInsets.zero,
        title: Text(T.s('지금 적용 중인 규칙')),
        subtitle: Text(T.s('규칙 위 {0}개 · 아래 {1}개', [up.length, low.length]), style: th.textTheme.bodySmall),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(T.s('상위 규칙 (모든 AI)'), style: const TextStyle(fontWeight: FontWeight.w700)),
          if (up.isEmpty) Text(T.s('없음')),
          for (final r in up) Text('• $r'),
          const SizedBox(height: 10),
          Text(T.s('하위 규칙 (유료 3사에만)'), style: const TextStyle(fontWeight: FontWeight.w700)),
          if (low.isEmpty) Text(T.s('없음')),
          for (final r in low) Text('• $r'),
          const SizedBox(height: 10),
          Text(T.s('규칙은 관리자 툴의 "규칙" 메뉴에서 추가하고, 중복은 자동으로 정리돼요.'), style: th.textTheme.bodySmall),
        ],
      ),
    ]);
  }
}

// ───── 토큰 ─────
class _Usage extends StatelessWidget {
  const _Usage(this.link);
  final RemoteLink link;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final v = (link.state['savings'] as Map?) ?? const {};
    final ratio = ((v['ratio'] as num?) ?? 0).toDouble();
    String n(Object? x) => '${(x as num?)?.round() ?? 0}';
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(T.s('이번 달 아낀 토큰 (추정)'), style: th.textTheme.titleSmall),
      Text(n(v['saved']), style: th.textTheme.displaySmall),
      const SizedBox(height: 12),
      LinearProgressIndicator(value: ratio, minHeight: 8),
      const SizedBox(height: 6),
      Text(T.s('로컬·무료가 처리한 비율 {0}%', [(ratio * 100).round()])),
      const Divider(height: 32),
      ListTile(title: Text(T.s('로컬 AI가 처리')), trailing: Text(n(v['local']))),
      ListTile(title: Text(T.s('무료 AI가 처리')), trailing: Text(n(v['free']))),
      ListTile(title: Text(T.s('유료 AI')), trailing: Text(n(v['paid']))),
    ]);
  }
}

// ───── 설정(휴대폰 쪽은 연결·언어만) ─────
class _RemoteSettings extends StatelessWidget {
  const _RemoteSettings(this.app, this.link);
  final AppState app;
  final RemoteLink link;

  @override
  Widget build(BuildContext context) {
    final s = app.settings;
    return ListView(padding: const EdgeInsets.all(12), children: [
      ListTile(
        leading: Icon(Icons.computer, color: link.online ? Colors.green : Colors.redAccent),
        title: Text(T.s('PC ROYALBOSS 리모트')),
        subtitle: Text('${s.hubUrl}  ·  PC v${link.state['version'] ?? '?'}'),
      ),
      ListTile(
        leading: const Icon(Icons.language),
        title: DropdownButton<String>(
          value: const ['ko', 'en', 'ja', 'zh', 'de'].contains(s.lang) ? s.lang : 'ko',
          isExpanded: true,
          items: [
            for (final l in const {'ko': '한국어', 'en': 'English', 'ja': '日本語', 'zh': '中文', 'de': 'Deutsch'}.entries)
              DropdownMenuItem(value: l.key, child: Text(l.value)),
          ],
          onChanged: (v) async {
            if (v == null) return;
            s.lang = v;
            await s.save();
          },
        ),
      ),
      ListTile(leading: const Icon(Icons.refresh), title: Text(T.s('다시 연결')), onTap: link.poll),
      ListTile(
        leading: const Icon(Icons.link_off),
        title: Text(T.s('다른 PC에 연결')),
        onTap: () async {
          s.hubUrl = '';
          await s.save();
        },
      ),
      if (app.updates.available)
        ListTile(
          leading: const Icon(Icons.system_update),
          title: Text('${T.of('updateAvailable')} (v${app.updates.latestVersion})'),
          onTap: () => app.updates.start(),
        ),
    ]);
  }
}
