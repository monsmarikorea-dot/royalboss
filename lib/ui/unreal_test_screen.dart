import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../app/unreal_session.dart';
import '../core/i18n.dart';

/// 상단 탭 "언리얼 엔진 게임 테스트": 입력 → 테스트 중 → 결과를 한 페이지에서.
class UnrealTestScreen extends StatefulWidget {
  const UnrealTestScreen(this.app, {super.key});
  final AppState app;
  @override
  State<UnrealTestScreen> createState() => _UnrealTestScreenState();
}

class _UnrealTestScreenState extends State<UnrealTestScreen> {
  final _item = TextEditingController();
  final _date = TextEditingController();
  final _time = TextEditingController();
  final _idea = TextEditingController();
  String _msg = '';
  String _ideaMsg = '';

  AppState get app => widget.app;
  UnrealSession get s => app.unreal;

  @override
  void initState() {
    super.initState();
    if (Platform.isWindows && app.unrealProjects.isEmpty) app.findUnrealProjects();
    app.unrealDailyResearch();
  }

  @override
  void dispose() {
    _item.dispose();
    _date.dispose();
    _time.dispose();
    _idea.dispose();
    super.dispose();
  }

  void _addItem() {
    s.addItem(_item.text);
    _item.clear();
    setState(() {});
  }

  void _start() {
    final end = UnrealSession.parseEnd('${_date.text.trim()} ${_time.text.trim()}'.trim(), DateTime.now());
    if (end == null) {
      setState(() => _msg = T.s('끝낼 시각을 알아볼 수 없습니다. 예) 18:30 · 오후 6시 · 2시간 · 30분'));
      return;
    }
    s.endAt = end;
    final why = s.blocker;
    if (why != null) {
      setState(() => _msg = why);
      return;
    }
    setState(() => _msg = '');
    s.start().catchError((e) {
      if (mounted) setState(() => _msg = '$e');
    });
  }

  Widget _card(String title, IconData icon, List<Widget> children, {Key? key}) => Card(
        key: key,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
            ]),
            const SizedBox(height: 10),
            ...children,
          ]),
        ),
      );

  Widget _itemInput() => Row(children: [
        Expanded(
          child: TextField(
            key: const Key('ue.item'),
            controller: _item,
            onSubmitted: (_) => _addItem(),
            decoration: InputDecoration(
              isDense: true,
              border: const OutlineInputBorder(),
              hintText: s.running ? T.s('테스트 중에도 종목을 추가할 수 있습니다') : T.s('테스트할 종목을 적고 Enter. 예) 전투 밸런스, 맵 이동, 저장·불러오기'),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(key: const Key('ue.addItem'), onPressed: _addItem, icon: const Icon(Icons.arrow_upward)),
      ]);

  Widget _items() => Wrap(spacing: 6, runSpacing: 6, children: [
        for (final it in s.items)
          InputChip(label: Text(it), onDeleted: s.running ? null : () => setState(() => s.removeItem(it))),
      ]);

  Widget _projectCard() {
    final list = app.unrealProjects;
    return _card(T.s('프로젝트'), Icons.videogame_asset_outlined, [
      if (!Platform.isWindows)
        Text(T.s('언리얼 엔진 테스트는 언리얼 엔진이 설치된 윈도우 PC의 앱에서 실행합니다.'), style: Theme.of(context).textTheme.bodySmall)
      else if (app.unrealSearching)
        const LinearProgressIndicator()
      else if (list.isEmpty)
        Text(T.s('언리얼 프로젝트를 찾지 못했습니다. 언리얼 에디터에서 프로젝트를 연 뒤 "프로젝트 찾기"를 눌러 주세요.'))
      else
        for (final p in list)
          RadioListTile<String>(
            dense: true,
            contentPadding: EdgeInsets.zero,
            value: p.uproject,
            groupValue: s.project?.uproject,
            onChanged: s.running ? null : (_) => setState(() => s.project = p),
            title: Text('${p.name}${p.running ? ' · ${T.s('에디터에 열려 있음')}' : ''}'),
            subtitle: Text('${p.uproject}${p.runnable ? '' : '\n${T.s('엔진 실행 파일을 찾지 못함')}'}', maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
      const SizedBox(height: 6),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          key: const Key('ue.find'),
          onPressed: s.running || app.unrealSearching ? null : app.findUnrealProjects,
          icon: const Icon(Icons.search, size: 18),
          label: Text(T.s('프로젝트 찾기')),
        ),
      ),
    ]);
  }

  Widget _setup() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _projectCard(),
        _card(T.s('1. 테스트할 종목'), Icons.checklist, [
          _itemInput(),
          if (s.items.isNotEmpty) ...[const SizedBox(height: 10), _items()],
        ]),
        _card(T.s('2. 테스트 진행 시간'), Icons.schedule, [
          Wrap(spacing: 10, runSpacing: 10, children: [
            SizedBox(
              width: 300,
              child: TextField(
                key: const Key('ue.date'),
                controller: _date,
                decoration: InputDecoration(isDense: true, border: const OutlineInputBorder(), labelText: T.s('끝나는 날짜 (비우면 오늘)'), hintText: '2026-12-24'),
              ),
            ),
            SizedBox(
              width: 300,
              child: TextField(
                key: const Key('ue.time'),
                controller: _time,
                decoration: InputDecoration(isDense: true, border: const OutlineInputBorder(), labelText: T.s('끝나는 시각 또는 길이'), hintText: T.s('18:30 · 2시간 · 30분')),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          CheckboxListTile(
            key: const Key('ue.cross'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: s.crossCheck,
            onChanged: (v) => setState(() => s.crossCheck = v ?? false),
            title: Text(T.s('크로스 체크 의견을 받을 AI 추가')),
            subtitle: Text(T.s('다른 AI들이 시장 조사와 관련 자료 리서치를 함께 합니다(무료 AI, 개인정보는 가려서 보냄).')),
          ),
          CheckboxListTile(
            key: const Key('ue.security'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: s.securityCheck,
            onChanged: (v) => setState(() => s.securityCheck = v ?? false),
            title: Text(T.s('보안 위험 체크')),
            subtitle: Text(T.s('클라이언트 보안 위협을 Fable(Claude)로 검토해 리포트에 넣습니다.')),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(key: const Key('ue.start'), onPressed: _start, icon: const Icon(Icons.play_arrow), label: Text(T.s('테스트 시작'))),
          if (_msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_msg, style: TextStyle(color: Theme.of(context).colorScheme.error))),
        ]),
      ]);

  String _left() {
    final d = s.remaining;
    if (d.isNegative) return T.s('마무리 중');
    return T.s('남은 시간 {0}시간 {1}분', [d.inHours, d.inMinutes % 60]);
  }

  Widget _running() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _card(T.s('테스트 중'), Icons.autorenew, key: const Key('ue.running'), [
          const LinearProgressIndicator(),
          const SizedBox(height: 10),
          Text('${s.project?.name ?? ''} · ${_left()}', style: Theme.of(context).textTheme.titleMedium),
          if (s.phase.isNotEmpty) Text(s.phase),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final m in const [10, 30, 60])
              OutlinedButton(key: Key('ue.extend.$m'), onPressed: () => setState(() => s.extend(Duration(minutes: m))), child: Text(T.s('+{0}분', [m]))),
            TextButton.icon(key: const Key('ue.stop'), onPressed: s.stop, icon: const Icon(Icons.stop), label: Text(T.s('지금 끝내고 결과 보기'))),
          ]),
        ]),
        _card(T.s('추가 테스트 사항'), Icons.playlist_add, [_itemInput(), const SizedBox(height: 10), _items()]),
        _card(T.s('진행 기록'), Icons.receipt_long_outlined, [
          SelectableText(s.log.reversed.take(40).join('\n'), style: Theme.of(context).textTheme.bodySmall),
        ]),
      ]);

  Widget _done(bool wide) {
    final result = _card(T.s('테스트 결과'), Icons.fact_check_outlined, key: const Key('ue.report'), [SelectableText(s.report)]);
    final risk = _card(T.s('오류 항목 · 검토할 부분'), Icons.report_problem_outlined, key: const Key('ue.risks'), [SelectableText(s.risks)]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (wide)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 3, child: result), Expanded(flex: 2, child: risk)])
      else ...[result, risk],
      if (s.research.isNotEmpty) _card(T.s('크로스 체크 · 시장 조사와 관련 자료'), Icons.travel_explore, [SelectableText(s.research)]),
      if (s.security.isNotEmpty) _card(T.s('보안 위험 검토'), Icons.shield_outlined, [SelectableText(s.security)]),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.tonalIcon(key: const Key('ue.again'), onPressed: () => setState(s.reset), icon: const Icon(Icons.refresh), label: Text(T.s('새 테스트'))),
      ),
    ]);
  }

  Widget _howTo() => _card(T.s('어떻게 프로젝트를 찾고 테스트하나요'), Icons.help_outline, [
        for (final line in [
          T.s('① 언리얼 에디터가 켜져 있으면 그 실행 정보에서 열려 있는 프로젝트(.uproject)와 엔진 위치를 읽습니다. 꺼져 있으면 최근에 연 프로젝트와 "문서/Unreal Projects" 폴더에서 찾습니다.'),
          T.s('② 테스트는 열려 있는 에디터를 건드리지 않고, 같은 엔진을 창 없이 따로 띄워 언리얼의 자동화 테스트(Automation Test)를 돌립니다.'),
          T.s('③ 적어 주신 종목과 이름이 맞는 테스트를 고르고, 못 찾으면 AI가 목록에서 고릅니다. 맞는 테스트가 없으면 프로젝트를 띄웠다 닫으며 오류만 봅니다.'),
          T.s('④ 끝나는 시각까지 반복하면서 통과·실패·불안정한 테스트와 로그의 오류를 모아 리포트를 만듭니다.'),
          T.s('※ 종목을 제대로 검증하려면 프로젝트에 그 종목의 자동화 테스트(Functional Test 등)가 있어야 합니다.'),
        ])
          Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(line)),
      ]);

  Widget _ideas() {
    final research = app.settings.getString('unreal.research') ?? '';
    return _card(T.s('개선 의견 넣기'), Icons.lightbulb_outline, [
      Row(children: [
        Expanded(
          child: TextField(
            key: const Key('ue.idea'),
            controller: _idea,
            decoration: InputDecoration(isDense: true, border: const OutlineInputBorder(), hintText: T.s('이 테스트 기능에 바라는 점을 적어 주세요')),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.tonal(
          key: const Key('ue.sendIdea'),
          onPressed: () async {
            final t = _idea.text.trim();
            if (t.isEmpty) return;
            final r = await app.sendFeedback('[${T.s('언리얼 엔진 게임 테스트')}] $t');
            if (!mounted) return;
            setState(() {
              _ideaMsg = r;
              _idea.clear();
            });
          },
          child: Text(T.s('보내기')),
        ),
      ]),
      if (_ideaMsg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_ideaMsg, style: Theme.of(context).textTheme.bodySmall)),
      if (research.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(T.s('오늘의 무료 AI 리서치 (개선 후보)'), style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        SelectableText(research, style: Theme.of(context).textTheme.bodySmall),
      ],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 900;
      return ListView(key: const Key('ue.page'), padding: const EdgeInsets.all(12), children: [
        if (s.state == 'running') _running() else if (s.state == 'done') _done(wide) else _setup(),
        _howTo(),
        _ideas(),
      ]);
    });
  }
}
