import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../app/app_state.dart';
import '../core/errors.dart';
import '../core/i18n.dart';
import '../core/themes.dart';
import '../core/updates.dart';
import '../hub/limits.dart';

/// 설정: 모든 기능을 한 곳에서. 섹션은 접혀 있어 첫 화면이 단순하다.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen(this.app, {super.key});
  final AppState app;
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AppState get app => widget.app;

  void save() {
    app.settings.save();
    setState(() {});
  }

  Widget section(String title, IconData icon, List<Widget> children, {bool open = false}) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ExpansionTile(
          leading: Icon(icon),
          title: Text(title),
          initiallyExpanded: open,
          shape: const Border(),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: children,
        ),
      );

  Widget slider(String label, double v, double min, double max, int div, String Function(double) show, void Function(double) set) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Expanded(child: Text(label)), Text(show(v))]),
          Slider(value: v.clamp(min, max), min: min, max: max, divisions: div, onChanged: (x) => setState(() => set(x)), onChangeEnd: (_) => save()),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final st = app.settings;
    final th = Theme.of(context);
    return ListView(padding: const EdgeInsets.all(12), children: [
      section('${T.of('language')} · ${T.of('theme')} · ${T.of('fontSize')}', Icons.palette_outlined, open: true, [
        Wrap(spacing: 8, children: [
          for (final e in T.names.entries)
            ChoiceChip(label: Text(e.value), selected: st.lang == e.key, onSelected: (_) {
              st.lang = e.key;
              save();
            }),
        ]),
        const SizedBox(height: 12),
        Text(T.of('theme'), style: th.textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (i, t) in themes.indexed)
            Tooltip(
              message: '${i + 1}. ${t.name}',
              child: InkWell(
                onTap: () {
                  st.theme = i;
                  save();
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 64,
                  height: 44,
                  decoration: BoxDecoration(
                    color: t.bg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: st.theme == i ? th.colorScheme.primary : th.dividerColor, width: st.theme == i ? 2 : 1),
                  ),
                  child: Stack(children: [
                    Positioned(left: 6, top: 6, right: 6, child: Container(height: 10, decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(3)))),
                    Positioned(left: 6, bottom: 6, child: Container(width: 22, height: 8, decoration: BoxDecoration(color: t.accent, borderRadius: BorderRadius.circular(3)))),
                    Positioned(right: 6, bottom: 4, child: Text('${i + 1}', style: TextStyle(fontSize: 10, color: t.text))),
                  ]),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 12),
        slider(T.of('fontSize'), st.fontScale, 0.85, 1.45, 12, (v) => '${(v * 100).round()}%', (v) => st.fontScale = v),
        Text(T.of('background'), style: th.textTheme.labelLarge),
        Wrap(spacing: 8, children: [
          for (final (i, n) in backgroundNames.indexed)
            ChoiceChip(label: Text(n), selected: st.background == i, onSelected: (_) {
              st.background = i;
              save();
            }),
        ]),
      ]),
      section(T.s('자동 전환'), Icons.swap_horiz, [
        Align(alignment: Alignment.centerLeft, child: Text(T.s('전환 방식'), style: th.textTheme.labelLarge)),
        Wrap(spacing: 8, children: [
          for (final e in {'auto': T.s('자동 (멈추면 알아서 넘김)'), 'manual': T.s('수동 (고른 AI 우선)')}.entries)
            ChoiceChip(
              label: Text(e.value),
              selected: st.switchMode == e.key,
              onSelected: (_) {
                st.switchMode = e.key;
                if (e.key == 'auto') st.selectedProvider = '';
                save();
              },
            ),
        ]),
        const SizedBox(height: 8),
        Align(alignment: Alignment.centerLeft, child: Text(T.s('메인 채팅에서 쓸 AI'), style: th.textTheme.labelLarge)),
        Wrap(spacing: 8, children: [
          ChoiceChip(
            label: Text(T.s('자동 선택')),
            selected: st.selectedProvider.isEmpty,
            onSelected: (_) {
              st.selectedProvider = '';
              save();
            },
          ),
          for (final p in app.catalog.providers.where((p) => st.isEnabled(p.id)))
            ChoiceChip(
              label: Text(p.name),
              selected: st.selectedProvider == p.id,
              onSelected: (_) {
                st.selectedProvider = p.id;
                st.switchMode = 'manual';
                save();
              },
            ),
        ]),
        const SizedBox(height: 4),
        Text(T.s('고른 AI가 멈추거나 토큰이 부족하면, 작업이 끊기지 않게 다음으로 잘하는 AI가 이어받습니다. 넘기는 순서는 키·모델 → 순서 탭에서 끌어 바꿉니다.'),
            style: const TextStyle(fontSize: 12)),
        const Divider(height: 20),
        slider(T.of('switchAt'), st.switchAtPercent.toDouble(), 50, 99, 49, (v) => T.s('{0}%에서 다음 AI로', [v.round()]), (v) => st.switchAtPercent = v.round()),
        slider(T.s('막힌 업체 쉬는 시간'), st.cooldownSec.toDouble(), 30, 3600, 119, (v) => T.s('{0}분', [(v / 60).toStringAsFixed(1)]), (v) => st.cooldownSec = v.round()),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(T.s('한도가 풀리면 원래 우선 AI로 돌아가기')),
          value: st.returnToPreferred,
          onChanged: (v) {
            st.returnToPreferred = v;
            save();
          },
        ),
        Text(T.s('업체 순서·모델·하루 토큰 예산은 키·모델 → 순서·모델 탭에서 바꿉니다.')),
      ]),
      section(T.s('AI 고급 (최신 기능)'), Icons.auto_awesome, [
        Text(T.s('추론(생각) 강도'), style: th.textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(spacing: 8, children: [
          for (final e in {'off': T.s('기본'), 'low': T.s('낮음'), 'medium': T.s('보통'), 'high': T.s('높음'), 'max': T.s('최대')}.entries)
            ChoiceChip(
              label: Text(e.value),
              selected: st.thinkingEffort == e.key,
              onSelected: (_) {
                st.thinkingEffort = e.key;
                save();
              },
            ),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text(T.s('높일수록 어려운 문제를 더 깊이 생각합니다(추론형 모델). Claude·ChatGPT에 자동 적용.')),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(T.s('구조화 출력 (JSON) 모드')),
          subtitle: Text(T.s('답을 항상 올바른 JSON으로 받습니다. 다른 프로그램과 연동할 때 편합니다.')),
          value: st.jsonMode,
          onChanged: (v) {
            st.jsonMode = v;
            save();
          },
        ),
      ]),
      if (app.isHub)
        section(T.s('성능 (CPU·메모리)'), Icons.speed, [
          slider(T.of('cpuLimit'), st.cpuLimitPercent.toDouble(), 0, 100, 20, (v) => v == 0 ? T.of('off') : '${v.round()}%', (v) => st.cpuLimitPercent = v.round()),
          slider(T.of('memLimit'), st.memLimitGb.toDouble(), 0, 32, 32, (v) => v == 0 ? T.of('off') : '${v.round()}GB', (v) => st.memLimitGb = v.round()),
          slider(T.of('maxJobs'), st.maxConcurrentJobs.toDouble(), 1, 8, 7, (v) => T.s('{0}개', [v.round()]), (v) => st.maxConcurrentJobs = v.round()),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(T.of('efficiency')),
            subtitle: Text(T.s('코딩 AI를 낮은 우선순위로 실행해 PC가 느려지지 않게')),
            value: st.efficiencyMode,
            onChanged: (v) {
              st.efficiencyMode = v;
              save();
            },
          ),
          FilledButton.tonal(
            onPressed: () {
              JobLimits.instance.configure(cpuPercent: st.cpuLimitPercent, memGb: st.memLimitGb);
              _toast(T.s('적용했습니다 (새로 시작하는 작업부터)'));
            },
            child: Text(T.s('지금 적용')),
          ),
          const SizedBox(height: 6),
          Text(T.s('코딩 AI 프로세스에만 상한을 겁니다. 윈도우 보안·시스템 설정은 바꾸지 않습니다.'), style: th.textTheme.bodySmall),
        ]),
      section(T.of('stability'), Icons.health_and_safety_outlined, [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(T.s('비정상 종료 시 자동 다시 시작')),
          value: st.autoRestart,
          onChanged: (v) {
            st.autoRestart = v;
            save();
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(T.s('시작할 때 자가 점검 (설정 복구·디스크·포트)')),
          value: st.selfCheck,
          onChanged: (v) {
            st.selfCheck = v;
            save();
          },
        ),
        Text('${T.of('errors')} (${ErrorLog.recent.length})', style: th.textTheme.labelLarge),
        for (final e in ErrorLog.recent.take(10)) Text(e, maxLines: 3, overflow: TextOverflow.ellipsis, style: th.textTheme.bodySmall),
      ]),
      section(T.of('privacy'), Icons.shield_outlined, [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(T.s('개인정보 차단')),
          subtitle: Text(st.blockPii
              ? T.s('켬: 로컬·관리자 승인 업체 외에는 전부 가립니다. 메이저3(Claude·ChatGPT·Gemini)로 원문을 보낼 때도 매번 동의를 받습니다.')
              : T.s('끔: 개인정보는 메이저3(Claude·ChatGPT·Gemini)로만 원문이 가고, 그 밖의 외부 업체에는 여전히 가립니다.')),
          value: st.blockPii,
          onChanged: (v) {
            st.blockPii = v;
            save();
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(T.s('프로젝트 코드·개발 방식 보호')),
          subtitle: Text(st.protectProjectCode
              ? T.s('켬: 코드가 들어있는 대화는 로컬 AI·관리자 승인 업체로만 가고, 외부 AI(메이저3 포함)로는 보내지 않습니다.')
              : T.s('끔: 코드도 다른 대화와 똑같이 처리됩니다.')),
          value: st.protectProjectCode,
          onChanged: (v) {
            st.protectProjectCode = v;
            save();
          },
        ),
        const Divider(),
        Text(T.of('piiBlocked')),
        const SizedBox(height: 6),
        Text(T.s('가리는 항목: 주민·외국인등록번호, 카드·계좌번호, 전화번호, 이메일, 여권번호, API 키, IP 주소.\n원문을 받을 수 있는 곳: 내 PC의 로컬 AI, Claude Code · Gemini CLI · Codex CLI, 관리 서버가 승인한 업체.\nAPI 업체 승인은 관리 서버에서 관리자가 합니다. 앱에서는 풀 수 없습니다.')),
        const SizedBox(height: 6),
        Text(T.s('관리자가 허용한 API: {0}', [st.piiAllowed.isEmpty ? T.s('없음') : st.piiAllowed.join(', ')]), style: th.textTheme.labelLarge),
      ]),
      section(T.s('글로벌 · 해외'), Icons.public, [
        Text(T.s('데이터 지역 (레지던시)'), style: th.textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(spacing: 8, children: [
          for (final e in {'any': T.s('제한 없음'), 'kr': T.s('한국'), 'eu': T.s('유럽'), 'us': T.s('미국'), 'jp': T.s('일본'), 'cn': T.s('중국')}.entries)
            ChoiceChip(
              label: Text(e.value),
              selected: st.dataRegion == e.key,
              onSelected: (_) {
                st.dataRegion = e.key;
                save();
              },
            ),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text(T.s('한 지역을 고르면 그 지역(과 글로벌) 업체로만 데이터를 보냅니다. 그 밖의 해외 업체는 건너뜁니다. 개인정보 차단 규칙은 이와 별개로 항상 적용됩니다.')),
        ),
        Text(T.s('시간대 (예산 초기화 기준): UTC{0}', ['${st.tzOffsetMinutes >= 0 ? '+' : '-'}'
            '${(st.tzOffsetMinutes.abs() ~/ 60).toString().padLeft(2, '0')}:'
            '${(st.tzOffsetMinutes.abs() % 60).toString().padLeft(2, '0')}']), style: th.textTheme.labelLarge),
        Text(T.s('하루·한 달 예산이 이 시간대의 자정에 초기화됩니다. 채팅에서 "시간대 서울" 또는 "시간대 +9"로 바꿀 수 있어요.')),
      ]),
      section(T.of('adminServer'), Icons.admin_panel_settings_outlined, [_AdminLogin(app)]),
      section(T.of('hub'), Icons.devices_other, [_HubPairing(app)]),
      section(T.s('업데이트'), Icons.system_update_alt, [
        Text(T.s('현재 버전 {0}', [appVersion]) + (app.updates.available ? T.s(' · 새 버전 {0}', [app.updates.latestVersion]) : '')),
        if (app.isHub)
          TextFormField(
            initialValue: st.updateSource,
            decoration: InputDecoration(labelText: T.s('업데이트 위치 (version.json)'), isDense: true),
            onChanged: (v) => st.updateSource = v,
            onFieldSubmitted: (_) => save(),
          ),
        const SizedBox(height: 8),
        FilledButton.tonal(
          onPressed: () async {
            final ok = await app.updates.check();
            app.refresh();
            _toast(ok ? T.s('새 버전 {0}이 있습니다', [app.updates.latestVersion]) : T.s('최신 버전입니다'));
          },
          child: Text(T.of('checkUpdate')),
        ),
      ]),
    ]);
  }

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
}

class _AdminLogin extends StatefulWidget {
  const _AdminLogin(this.app);
  final AppState app;
  @override
  State<_AdminLogin> createState() => _AdminLoginState();
}

class _AdminLoginState extends State<_AdminLogin> {
  late final url = TextEditingController(text: widget.app.settings.adminUrl);
  late final acc = TextEditingController(text: widget.app.settings.account);
  final pw = TextEditingController();
  String msg = '';

  @override
  Widget build(BuildContext context) {
    final a = widget.app;
    final th = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(a.policy.status, style: th.textTheme.labelLarge),
      if (a.policy.connected)
        Text(T.s('프로젝트 실행: {0} · 앱 업데이트: {1}', [a.policy.canRunProjects ? T.s('자동 허용') : T.s('매번 관리자 승인'), a.policy.autoAppUpdate ? T.s('자동') : T.s('관리자가 시작')]),
            style: th.textTheme.bodySmall),
      const SizedBox(height: 8),
      TextField(controller: url, decoration: InputDecoration(labelText: T.s('관리 서버 주소 (예: https://xxxx.trycloudflare.com)'), isDense: true)),
      const SizedBox(height: 6),
      Row(children: [
        Expanded(child: TextField(controller: acc, decoration: InputDecoration(labelText: T.of('account'), isDense: true))),
        const SizedBox(width: 6),
        Expanded(child: TextField(controller: pw, obscureText: true, decoration: InputDecoration(labelText: T.s('비밀번호'), isDense: true))),
      ]),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [
        FilledButton(
          onPressed: () async {
            try {
              msg = await a.policy.login(url.text, acc.text, pw.text);
              pw.clear();
              a.heartbeat?.beat();
            } catch (e) {
              msg = T.s('로그인 실패: {0}', [e]);
            }
            setState(() {});
            a.refresh();
          },
          child: Text(T.of('login')),
        ),
        OutlinedButton(
          onPressed: () async {
            final ok = await a.policy.rediscover();
            msg = ok ? T.s('관리 서버를 찾았습니다: {0}', [a.settings.adminUrl]) : T.s('찾지 못했습니다 (관리 프로그램이 켜져 있는지 확인)');
            url.text = a.settings.adminUrl;
            setState(() {});
          },
          child: Text(T.s('관리 서버 다시 찾기')),
        ),
        TextButton(
          onPressed: () async {
            a.settings
              ..accountToken = ''
              ..piiAllowed = [];
            await a.settings.save();
            a.policy.perms = {};
            a.policy.status = T.s('관리 서버 미연결');
            setState(() => msg = T.s('로그아웃했습니다'));
          },
          child: Text(T.of('logout')),
        ),
      ]),
      if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(msg)),
      const SizedBox(height: 6),
      Text(T.s('IP가 바뀌어도 같은 와이파이 자동 탐색 → 최근 주소 → 공개 주소 순서로 관리 서버를 다시 찾습니다.'), style: th.textTheme.bodySmall),
    ]);
  }
}

class _HubPairing extends StatefulWidget {
  const _HubPairing(this.app);
  final AppState app;
  @override
  State<_HubPairing> createState() => _HubPairingState();
}

class _HubPairingState extends State<_HubPairing> {
  final code = TextEditingController();
  String msg = '';

  @override
  void initState() {
    super.initState();
    if (widget.app.isHub) widget.app.detectLanIp();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.app;
    final th = Theme.of(context);
    if (a.isHub) {
      final base = 'http://127.0.0.1:${a.gateway?.port ?? 31415}/v1';
      Widget copyRow(String label, String v) => ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(label),
            subtitle: Text(v, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'monospace')),
            trailing: IconButton(icon: const Icon(Icons.copy, size: 18), onPressed: () => Clipboard.setData(ClipboardData(text: v))),
          );
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(T.of('lan')),
          subtitle: Text(T.s('켜면 윈도우가 방화벽 허용을 한 번 물어봅니다 (개인 네트워크만 허용하세요)')),
          value: a.settings.allowLan,
          onChanged: (v) async {
            a.settings.allowLan = v;
            await a.settings.save();
            await a.startGateway();
            setState(() {});
          },
        ),
        if (a.settings.allowLan) ...[
          copyRow(T.s('휴대폰 {0}', [T.of('pairCode')]), a.pairCode),
          Center(child: Container(color: Colors.white, padding: const EdgeInsets.all(8), child: QrImageView(data: a.pairCode, size: 180))),
          Text(T.s('휴대폰 앱 → 설정 → 허브 연결에서 코드를 붙여넣거나 이 QR의 내용을 넣으세요.'), textAlign: TextAlign.center),
        ],
        const Divider(),
        Text(T.s('다른 프로그램에서 쓰기 (OpenAI·Anthropic 호환)'), style: th.textTheme.labelLarge),
        copyRow('Base URL', base),
        copyRow(T.s('통합 키'), a.unifiedKey),
        copyRow(T.s('MCP 주소'), 'http://127.0.0.1:${a.gateway?.port ?? 31415}/mcp'),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(a.settings.hubUrl.isEmpty ? T.s('허브(PC)와 연결되지 않았습니다') : T.s('허브: {0}', [a.settings.hubUrl])),
      const SizedBox(height: 6),
      TextField(controller: code, decoration: InputDecoration(labelText: T.s('PC의 {0} 붙여넣기', [T.of('pairCode')]), isDense: true)),
      const SizedBox(height: 6),
      FilledButton(
        onPressed: () async {
          msg = await a.pairWithHub(code.text);
          setState(() {});
        },
        child: Text(T.s('연결')),
      ),
      if (msg.isNotEmpty) Text(msg),
      Text(T.s('PC의 IP가 바뀌어도 같은 와이파이에서 자동으로 다시 찾습니다.'), style: th.textTheme.bodySmall),
    ]);
  }
}
