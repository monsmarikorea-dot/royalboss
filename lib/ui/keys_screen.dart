import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/i18n.dart';
import '../core/key_expiry.dart';
import '../core/keys.dart';
import '../core/models.dart';

/// 키·모델 (FreeLLMAPI의 Keys + Models + Analytics를 한 화면에).
/// 탭: 키 미등록(맨 앞, 새 업체 알림) | 연결됨 | 전체 | 순서·모델 | 분석
class KeysScreen extends StatefulWidget {
  const KeysScreen(this.app, {super.key});
  final AppState app;
  @override
  State<KeysScreen> createState() => _KeysScreenState();
}

class _KeysScreenState extends State<KeysScreen> {
  String q = '';
  AppState get app => widget.app;

  bool connected(Provider p) => !p.needsKey || KeyStore.has(p.id);

  @override
  Widget build(BuildContext context) {
    final news = app.catalog.news;
    final unseen = app.catalog.newIds;
    final badge = news.length + unseen.length;
    return DefaultTabController(
      length: 5,
      child: Column(children: [
        AnimatedBuilder(
          animation: app.updateSearch,
          builder: (context, _) {
            final us = app.updateSearch;
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Row(children: [
                Expanded(
                  child: us.running
                      ? Row(children: [
                          const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(T.s('업데이트 검색 중… 남은 약 {0}분', [us.remaining.inMinutes + 1]), overflow: TextOverflow.ellipsis)),
                        ])
                      : Text(us.status.isEmpty ? T.s('더 나은 무료 업체·조건을 찾아 바로 설치합니다') : us.status,
                          maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                ),
                const SizedBox(width: 8),
                us.running
                    ? TextButton(onPressed: us.cancel, child: Text(T.s('취소')))
                    : OutlinedButton.icon(
                        onPressed: () => us.start(),
                        icon: const Icon(Icons.travel_explore, size: 18),
                        label: Text(T.s('업데이트 검색')),
                      ),
              ]),
            );
          },
        ),
        TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [
          Tab(child: badge == 0 ? Text(T.of('tabNoKey')) : Badge(label: Text('$badge'), child: Padding(padding: const EdgeInsets.only(right: 10), child: Text(T.of('tabNoKey'))))),
          Tab(text: T.of('connected')),
          Tab(text: T.of('tabAll')),
          Tab(text: T.of('tabOrder')),
          Tab(text: T.of('tabAnalytics')),
        ]),
        AnimatedBuilder(
          animation: app,
          // 작은 화면에서 안내 카드가 목록 자리를 다 차지하지 않게 높이를 묶고, 넘치면 안에서 스크롤.
          builder: (context, _) => ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.3),
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [_expiryBanner(context), _qwenCard(context)]),
            ),
          ),
        ),
        Expanded(
          child: TabBarView(children: [
            _list(app.catalog.listed.where((p) => !connected(p)).toList(), showNews: true),
            _list(app.catalog.listed.where(connected).toList()),
            _list(app.catalog.listed, search: true),
            _order(),
            _analytics(),
          ]),
        ),
      ]),
    );
  }

  // 라이브 3축 점수(신뢰성/속도/지능) 미니 표시 — FreeLLMAPI Models 점수 대등+.
  Widget _scoreChips(Provider p) {
    final s = app.router.scores(p);
    final th = Theme.of(context);
    Widget chip(String k, int v) {
      final c = v >= 70 ? const Color(0xFF3DDC84) : (v >= 40 ? th.colorScheme.tertiary : th.colorScheme.error);
      return Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Tooltip(
          message: {'R': T.s('신뢰성'), 'S': T.s('속도'), 'I': T.s('지능')}[k]!,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(color: c.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(5)),
            child: Text('$k $v', style: th.textTheme.labelSmall?.copyWith(color: c, fontWeight: FontWeight.w700)),
          ),
        ),
      );
    }

    return Row(mainAxisSize: MainAxisSize.min, children: [
      chip('R', s.reliability), chip('S', s.speed), chip('I', s.intelligence),
    ]);
  }

  // "Qwen 최신버전": 연결 안 됐으면 연결 버튼, 새 버전이 있으면 업데이트 버튼(누를 때만 받음).
  bool _qwenBusy = false;
  Widget _qwenCard(BuildContext context) {
    final upd = app.qwenUpdateAvailable;
    if (app.qwenConnected && !upd) return const SizedBox.shrink();
    final th = Theme.of(context);
    Future<void> run(Future<String> Function() f) async {
      setState(() => _qwenBusy = true);
      final msg = await f();
      if (!mounted) return;
      setState(() => _qwenBusy = false);
      _toast(msg);
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
      decoration: BoxDecoration(
        color: th.colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: th.colorScheme.primary.withValues(alpha: 0.35)),
      ),
      child: Row(children: [
        Icon(upd ? Icons.new_releases_outlined : Icons.auto_awesome, size: 18, color: th.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(T.of(upd ? 'qwenNew' : 'qwenIntro'),
              style: th.textTheme.bodySmall),
        ),
        const SizedBox(width: 8),
        _qwenBusy
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : FilledButton.tonal(
                onPressed: () => run(upd ? app.updateQwen : app.connectQwen),
                child: Text(T.of(upd ? 'update' : 'qwenConnect')),
              ),
      ]),
    );
  }

  // API 키 만료 경고 배너 — 만료/임박 업체와 재발급 바로가기.
  Widget _expiryBanner(BuildContext context) {
    final w = app.keyExpiryWarnings;
    if (w.isEmpty) return const SizedBox.shrink();
    final th = Theme.of(context);
    final hasExpired = w.any((e) => e.level == KeyExpiryLevel.expired);
    final c = hasExpired ? th.colorScheme.error : th.colorScheme.tertiary;
    final providerName = {for (final p in app.catalog.providers) p.id: p.name};
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.withValues(alpha: 0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(hasExpired ? Icons.error_outline : Icons.schedule, size: 18, color: c),
          const SizedBox(width: 6),
          Text('${T.of('keyExpiryTitle')} (${w.length})', style: th.textTheme.labelLarge?.copyWith(color: c, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 4),
        ...w.take(5).map((s) {
          final url = KeyExpiry.reissueUrl(s.providerId);
          return Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(children: [
              Expanded(child: Text('${providerName[s.providerId] ?? s.providerId} — ${s.message}',
                  style: th.textTheme.bodySmall, overflow: TextOverflow.ellipsis)),
              if (url.isNotEmpty)
                TextButton(
                  onPressed: () => app.openUrl(url),
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: const Size(0, 28)),
                  child: Text(T.of('reissue')),
                ),
            ]),
          );
        }),
      ]),
    );
  }

  Widget _list(List<Provider> items, {bool showNews = false, bool search = false}) {
    final th = Theme.of(context);
    var list = [...items];
    if (q.isNotEmpty && search) list = list.where((p) => p.name.toLowerCase().contains(q) || p.id.contains(q)).toList();
    // 새로 생긴 업체가 맨 위
    list.sort((a, b) => (b.isNew ? 1 : 0) - (a.isNew ? 1 : 0));
    final news = app.catalog.news;
    return ListView(padding: const EdgeInsets.all(12), children: [
      if (showNews && news.isNotEmpty)
        Card(
          color: th.colorScheme.primary.withValues(alpha: 0.12),
          child: ListTile(
            leading: const Badge(child: Icon(Icons.notifications_active_outlined)),
            title: Text(T.s('새 API 업체 {0}곳 (관리자 승인)', [news.length])),
            subtitle: Text(news.map((p) => p.name).join(', '), maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: const Icon(Icons.add),
            onTap: () async {
              await app.catalog.acceptNews();
              setState(() {});
              app.refresh();
            },
          ),
        ),
      if (search) ...[
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextField(decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: T.s('업체 찾기'), isDense: true), onChanged: (v) => setState(() => q = v.toLowerCase())),
        ),
        Wrap(spacing: 8, children: [
          OutlinedButton.icon(icon: const Icon(Icons.add), label: Text(T.s('업체 직접 추가')), onPressed: _addCustom),
          OutlinedButton.icon(icon: const Icon(Icons.file_download_outlined), label: Text(T.s('.env 가져오기')), onPressed: _importEnv),
          OutlinedButton.icon(icon: const Icon(Icons.file_upload_outlined), label: Text(T.s('키 내보내기')), onPressed: _exportEnv),
        ]),
        const SizedBox(height: 8),
      ],
      if (list.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(T.s('표시할 업체가 없습니다'), style: TextStyle(color: th.hintColor)))),
      for (final p in list) _ProviderTile(app, p, onChanged: () => setState(() {})),
    ]);
  }

  Future<void> _addCustom() async {
    final name = TextEditingController(), url = TextEditingController();
    var needsKey = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          title: Text(T.s('업체 직접 추가 (OpenAI 호환)')),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, decoration: InputDecoration(labelText: T.s('이름 (예: 내 PC LM Studio)'))),
            TextField(controller: url, decoration: InputDecoration(labelText: T.s('주소 (예: http://localhost:11434/v1)'))),
            CheckboxListTile(contentPadding: EdgeInsets.zero, value: needsKey, onChanged: (v) => set(() => needsKey = v ?? false), title: Text(T.s('API 키가 필요함'))),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(T.s('취소'))),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(T.s('추가'))),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      final p = await app.catalog.addCustom(name.text, url.text, needsKey: needsKey);
      _toast(T.s('{0}을(를) 추가했습니다', [p.name]));
    } catch (e) {
      _toast('$e');
    }
    setState(() {});
  }

  Future<void> _importEnv() async {
    final t = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(T.s('.env 붙여넣기')),
        content: TextField(controller: t, minLines: 4, maxLines: 10, decoration: const InputDecoration(hintText: 'GROQ_API_KEY=gsk_...\nOPENROUTER_API_KEY=sk-or-...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(T.s('취소'))),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(T.s('가져오기'))),
        ],
      ),
    );
    if (ok != true) return;
    final saved = await KeyStore.importEnv(t.text, app.catalog.providers.map((p) => p.id));
    t.clear();
    _toast(saved.isEmpty ? T.s('알아본 키가 없습니다') : T.s('{0}개 저장: {1}', [saved.length, saved.join(', ')]));
    app.refresh();
    setState(() {});
  }

  Future<void> _exportEnv() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(T.s('키 내보내기')),
        content: Text(T.s('저장된 키가 그대로 보입니다. 다른 사람이 보지 않는 곳에서만 복사하세요.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(T.s('취소'))),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(T.s('복사'))),
        ],
      ),
    );
    if (sure != true) return;
    await Clipboard.setData(ClipboardData(text: KeyStore.exportEnv(app.catalog.providers.map((p) => p.id))));
    _toast(T.s('.env 형식으로 클립보드에 복사했습니다'));
  }

  void _toast(String m) {
    if (!mounted) return; // 닫힌 화면에는 알림을 띄우지 않는다
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Widget _order() {
    final c = app.router.candidates();
    final th = Theme.of(context);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(T.s('위에서부터 먼저 씁니다. 끌어서 순서를 바꾸세요. 사용량이 {0}%가 되면 다음 줄로 넘어갑니다.', [app.settings.switchAtPercent]), style: th.textTheme.bodySmall),
          Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            TextButton.icon(
              icon: const Icon(Icons.bookmark_add_outlined),
              label: Text(T.s('지금 순서를 이름 붙여 저장')),
              onPressed: () async {
                final t = TextEditingController();
                final name = await showDialog<String>(
                  context: context,
                  builder: (d) => AlertDialog(
                    title: Text(T.s('순서 이름 (채팅·API에서 auto:이름 으로 사용)')),
                    content: TextField(controller: t, autofocus: true),
                    actions: [FilledButton(onPressed: () => Navigator.pop(d, t.text.trim()), child: Text(T.s('저장')))],
                  ),
                );
                if (name == null || name.isEmpty) return;
                app.settings.profiles[name] = c.map((p) => p.id).toList();
                await app.settings.save();
                setState(() {});
              },
            ),
            for (final n in app.settings.profiles.keys)
              InputChip(
                label: Text('auto:$n'),
                onDeleted: () {
                  app.settings.profiles.remove(n);
                  app.settings.save();
                  setState(() {});
                },
              ),
          ]),
        ]),
      ),
      Expanded(
        child: ReorderableListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: c.length,
          onReorderItem: (a, b) {
            final l = [...c];
            final x = l.removeAt(a);
            l.insert(b, x);
            for (final (i, p) in l.indexed) {
              app.settings.priority[p.id] = i;
            }
            app.settings.save();
            setState(() {});
          },
          itemBuilder: (ctx, i) {
            final p = c[i];
            final models = p.models;
            final cur = app.settings.model[p.id] ?? '';
            return Card(
              key: ValueKey(p.id),
              child: ListTile(
                leading: Text('${i + 1}', style: th.textTheme.titleMedium),
                title: Row(children: [
                  Flexible(child: Text(p.name, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 8),
                  _scoreChips(p),
                ]),
                subtitle: Row(children: [
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      isDense: true,
                      value: models.contains(cur) ? cur : '',
                      items: [
                        DropdownMenuItem(value: '', child: Text(T.s('모델 자동 선택 (최신·최고)'))),
                        for (final m in models) DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (v) {
                        app.settings.model[p.id] = v ?? '';
                        app.settings.save();
                        setState(() {});
                      },
                    ),
                  ),
                  IconButton(
                    tooltip: T.s('모델 목록 새로 받기'),
                    icon: const Icon(Icons.refresh, size: 18),
                    onPressed: () async {
                      try {
                        p.models = await app.router.listModels(p);
                      } catch (_) {}
                      setState(() {});
                    },
                  ),
                ]),
                trailing: SizedBox(
                  width: 200,
                  child: Row(children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: '${app.settings.dailyTokenBudget[p.id] ?? 0}',
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: T.s('하루 토큰'), isDense: true),
                        onChanged: (v) {
                          app.settings.dailyTokenBudget[p.id] = int.tryParse(v) ?? 0;
                          app.settings.save();
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextFormField(
                        initialValue: '${app.settings.monthlyTokenBudget[p.id] ?? 0}',
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: T.s('월 토큰'), isDense: true, helperText: T.s('{0} 사용', [app.router.usageOf(p.id).tokensMonth])),
                        onChanged: (v) {
                          app.settings.monthlyTokenBudget[p.id] = int.tryParse(v) ?? 0;
                          app.settings.save();
                        },
                      ),
                    ),
                  ]),
                ),
              ),
            );
          },
        ),
      ),
    ]);
  }

  int rangeDays = 1;

  Widget _analytics() {
    final th = Theme.of(context);
    final cut = DateTime.now().subtract(Duration(days: rangeDays));
    final recs = app.router.records.where((r) => r.at.isAfter(cut)).toList();
    final okMs = recs.where((r) => r.ok).map((r) => r.ms).toList()..sort();
    String pct(double q) => okMs.isEmpty ? '-' : '${okMs[((okMs.length - 1) * q).round()]}ms';
    final by = <String, List<dynamic>>{};
    for (final r in recs) {
      by.putIfAbsent(r.provider, () => []).add(r);
    }
    final total = recs.length;
    final ok = recs.where((r) => r.ok).length;
    Widget stat(String label, String v) => Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: th.textTheme.bodySmall), Text(v, style: th.textTheme.titleLarge)]),
            ),
          ),
        );
    return ListView(padding: const EdgeInsets.all(12), children: [
      Wrap(spacing: 6, children: [
        for (final (d, l) in [(1, T.s('24시간')), (7, T.s('7일')), (30, T.s('30일')), (90, T.s('90일'))])
          ChoiceChip(label: Text(l), selected: rangeDays == d, onSelected: (_) => setState(() => rangeDays = d)),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        stat('p50', pct(0.5)),
        stat('p95', pct(0.95)),
      ]),
      Row(children: [
        stat(T.s('요청'), '$total'),
        stat(T.s('성공률'), total == 0 ? '-' : '${(ok * 100 / total).round()}%'),
        stat(T.s('오늘 토큰'), '${app.router.usage.values.fold<int>(0, (a, u) => a + u.tokensToday)}'),
      ]),
      const SizedBox(height: 8),
      Text(T.s('업체별'), style: th.textTheme.titleSmall),
      for (final e in by.entries)
        ListTile(
          dense: true,
          title: Text(app.catalog.byId(e.key)?.name ?? e.key),
          subtitle: Text(T.s('요청 {0} · 성공 {1} · 평균 {2}ms', [e.value.length, e.value.where((r) => r.ok).length, (e.value.fold<int>(0, (a, r) => a + r.ms as int) / e.value.length).round()])),
          trailing: Text(app.router.usageOf(e.key).lastError.isEmpty ? '' : T.s('오류'), style: const TextStyle(color: Colors.redAccent)),
        ),
      const SizedBox(height: 8),
      Text(T.s('최근 요청'), style: th.textTheme.titleSmall),
      for (final r in recs.reversed.take(50))
        ListTile(
          dense: true,
          leading: Icon(r.ok ? Icons.check : Icons.close, size: 16, color: r.ok ? const Color(0xFF3DDC84) : Colors.redAccent),
          title: Text('${app.catalog.byId(r.provider)?.name ?? r.provider} · ${r.model}', overflow: TextOverflow.ellipsis),
          trailing: Text('${r.ms}ms · ${r.tokens}tok', style: th.textTheme.bodySmall),
          subtitle: Text(r.at.toIso8601String().substring(11, 19)),
        ),
    ]);
  }
}

/// 업체 한 줄: 이름 옆 키 발급 링크 아이콘, 새 업체 알림 점, 키 입력·저장·확인, 켜기/끄기.
class _ProviderTile extends StatefulWidget {
  const _ProviderTile(this.app, this.p, {required this.onChanged});
  final AppState app;
  final Provider p;
  final VoidCallback onChanged;
  @override
  State<_ProviderTile> createState() => _ProviderTileState();
}

class _ProviderTileState extends State<_ProviderTile> {
  final key = TextEditingController();
  bool open = false;
  bool working = false;
  String msg = '';

  Provider get p => widget.p;

  @override
  void dispose() {
    key.dispose();
    super.dispose();
  }

  Future<void> _seen() async {
    if (p.isNew) {
      await widget.app.catalog.markSeen(p.id); // 한 번 누르면 알림이 사라짐
      widget.onChanged();
      widget.app.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final has = !p.needsKey || KeyStore.has(p.id);
    final tier = switch (p.tier) { Tier.premium => T.s('유료·우선'), Tier.keyed => T.s('무료(키)'), Tier.keyless => T.s('키 없음') };
    final why = widget.app.router.skipReason(p);
    final hu = widget.app.router.usageOf(p.id);
    final health = hu.healthy == null ? null : T.s('{0} {1} 점검', [hu.healthy! ? T.s('정상') : T.s('응답 없음'), hu.checkedAt!.toIso8601String().substring(11, 16)]);
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: Column(children: [
        ListTile(
          onTap: () {
            _seen();
            setState(() => open = !open);
          },
          leading: p.isNew ? const Badge(child: Icon(Icons.fiber_new_outlined)) : Icon(has ? Icons.link : Icons.link_off, color: has ? const Color(0xFF3DDC84) : th.hintColor),
          title: Row(children: [
            Flexible(child: Text(p.name, overflow: TextOverflow.ellipsis)),
            if (p.keyUrl.isNotEmpty || p.needsKey)
              IconButton(
                tooltip: T.s('키 발급 사이트 (누를 때 주소 확인, 깨졌으면 새 주소 찾기)'),
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                icon: const Icon(Icons.open_in_new),
                onPressed: () {
                  _seen();
                  widget.app.openKeyPage(p);
                },
              ),
          ]),
          subtitle: Row(children: [
            if (hu.healthy != null) Padding(padding: const EdgeInsets.only(right: 6), child: Icon(Icons.circle, size: 8, color: hu.healthy! ? const Color(0xFF3DDC84) : Colors.redAccent)),
            Expanded(child: Text([tier, if (p.note.isNotEmpty) T.s(p.note), if (why != null && has) why, if (health != null) health].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis)),
          ]),
          trailing: Switch(
            value: widget.app.settings.isEnabled(p.id),
            onChanged: (v) {
              widget.app.settings.enabled[p.id] = v;
              widget.app.settings.save();
              setState(() {});
            },
          ),
        ),
        if (open)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (p.needsKey)
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: key,
                      obscureText: true,
                      decoration: InputDecoration(isDense: true, hintText: KeyStore.has(p.id) ? T.s('저장됨 · 바꾸려면 새 키 붙여넣기') : T.s('API 키 붙여넣기')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: working
                        ? null
                        : () async {
                            setState(() => working = true);
                            final r = await widget.app.saveKey(p, key.text);
                            key.clear();
                            setState(() {
                              working = false;
                              msg = r;
                            });
                            widget.onChanged();
                          },
                    child: Text(T.s('저장·확인')),
                  ),
                  if (KeyStore.has(p.id))
                    IconButton(
                      tooltip: T.s('키 지우기'),
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        msg = await widget.app.saveKey(p, '');
                        widget.onChanged();
                      },
                    ),
                ])
              else
                Text(T.s('키 없이 자동 연결된 업체입니다.')),
              if (p.id.startsWith('custom-'))
                TextButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: Text(T.s('이 업체 삭제')),
                  onPressed: () async {
                    await widget.app.catalog.removeCustom(p.id);
                    widget.onChanged();
                  },
                ),
              if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(msg, style: th.textTheme.bodySmall)),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(T.s('주소: {0}\n개인정보: {1}', [p.baseUrl, widget.app.router.piiAllowed(p) ? T.s('관리자 허용') : T.s('보내지 않음 (자동 가림)')]), style: th.textTheme.bodySmall),
              ),
            ]),
          ),
      ]),
    );
  }
}
