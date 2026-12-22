import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/frame.dart';
import '../core/free_ai.dart';
import '../core/i18n.dart';
import 'ai_advanced.dart';
import 'connect_wizard.dart';

/// Free AI 화면(예전 키·모델 자리): 맨 위 AI 고급 설정, 그 아래 FreeLLMapi 연결 상태와
/// 실행·활성/비활성, 맨 아래 Free API(내장 키·모델 직결) 스위치.
class FreeAiScreen extends StatefulWidget {
  const FreeAiScreen(this.app, {super.key, this.onOpenKeys});
  final AppState app;

  /// Free API를 켠 뒤 "키·모델 열기"를 눌렀을 때.
  final VoidCallback? onOpenKeys;
  @override
  State<FreeAiScreen> createState() => _FreeAiScreenState();
}

class _FreeAiScreenState extends State<FreeAiScreen> {
  AppState get app => widget.app;

  @override
  void initState() {
    super.initState();
    app.refreshFrame();
  }

  Widget _status(FreeState st, bool enabled) {
    final th = Theme.of(context);
    final (String text, Color color) = !enabled
        ? (T.s('비활성'), th.disabledColor)
        : switch (st) {
            FreeState.connected => (T.s('연결됨'), const Color(0xFF3DDC84)),
            FreeState.needsKey => (T.s('통합 키 필요'), Colors.orangeAccent),
            FreeState.off => (T.s('연결 안 됨'), th.colorScheme.error),
          };
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.circle, size: 9, color: color),
      const SizedBox(width: 6),
      Text(text, style: th.textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w700)),
    ]);
  }

  Widget _card({required String id, required IconData icon, required FreeStatus st, required bool enabled, required String about, List<Widget> extra = const []}) {
    final th = Theme.of(context);
    final name = AiFrame.names[id]!;
    return Card(
      key: Key('freeai.$id'),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon),
            const SizedBox(width: 10),
            Expanded(child: Text(name, style: th.textTheme.titleMedium)),
            _status(st.state, enabled),
            const SizedBox(width: 8),
            Switch(
              key: Key('freeai.$id.switch'),
              value: enabled,
              onChanged: (v) async {
                await app.setFreeComponent(id, v);
                if (mounted) setState(() {});
              },
            ),
          ]),
          Text(about, style: th.textTheme.bodySmall),
          if (enabled && st.ok && st.models.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(T.s('모델 {0}개: {1}', [st.models.length, '${st.models.take(4).join(', ')}${st.models.length > 4 ? ' …' : ''}']),
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: th.textTheme.bodySmall),
            ),
          ...extra,
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 6, children: [
            if (enabled && !st.ok)
              FilledButton.icon(
                key: Key('freeai.$id.connect'),
                icon: const Icon(Icons.add_link, size: 18),
                label: Text(T.s('연결하기')),
                onPressed: () => showConnectWizard(context, app, id),
              ),
            if (enabled && app.isHub)
              OutlinedButton.icon(
                icon: const Icon(Icons.play_arrow, size: 18),
                label: Text(T.s('{0} 실행', [name])),
                onPressed: () async {
                  final ok = await app.freeHub.launch(id);
                  if (!ok && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(T.s('{0}를 찾지 못했습니다. 연결하기를 눌러 설치하세요.', [name]))));
                  }
                  await app.refreshFrame();
                },
              ),
            TextButton.icon(
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(T.s('상태 새로고침')),
              onPressed: () async {
                await app.refreshFrame();
                if (mounted) setState(() {});
              },
            ),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final st = app.settings;
    final frame = app.frame;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ExpansionTile(
          leading: const Icon(Icons.auto_awesome),
          title: Text(T.s('AI 고급 (최신 기능)')),
          initiallyExpanded: true,
          shape: const Border(),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: [AiAdvanced(app)],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
        child: Text(T.s('Free AI 연결'), style: th.textTheme.titleSmall),
      ),
      _card(
        id: 'freellmapi',
        icon: Icons.hub_outlined,
        st: app.freeHub.freeLlmApi,
        enabled: st.freeLlmApiEnabled,
        about: T.s('여러 무료 AI를 하나로 묶어 주는 프로그램입니다. 이 PC에서 따로 실행되고, ROYALBOSS가 통합 키 하나로 붙습니다.'),
        extra: [
          if (st.freeLlmApiEnabled && app.freeHub.freeLlmApi.url.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 4), child: Text(app.freeHub.freeLlmApi.url, style: th.textTheme.bodySmall)),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
        child: Text(T.s('로컬 AI 모델은 추후 추가될 예정입니다.'), key: const Key('freeai.localSoon'), style: th.textTheme.bodySmall?.copyWith(color: th.hintColor)),
      ),
      Card(
        key: const Key('freeai.direct'),
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SwitchListTile(
              key: const Key('freeai.direct.switch'),
              secondary: const Icon(Icons.key_outlined),
              title: const Text('Free API'),
              subtitle: Text(frame.freeApiCanEnable
                  ? T.s('무료 업체 키를 직접 넣어 메이저 AI와 바로 붙여 씁니다. 켜면 왼쪽에 키·모델 메뉴가 나타납니다.')
                  : T.s('FreeLLMapi를 비활성화하면 켤 수 있습니다.')),
              value: frame.freeApiActive,
              onChanged: frame.freeApiCanEnable
                  ? (v) async {
                      await app.setFreeApi(v);
                      if (mounted) setState(() {});
                    }
                  : null,
            ),
            if (frame.freeApiActive)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: TextButton.icon(
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: Text(T.s('키·모델 열기')),
                  onPressed: widget.onOpenKeys,
                ),
              ),
          ]),
        ),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(T.s('지금 프레임이 일하는 방식'), style: th.textTheme.titleSmall),
            const SizedBox(height: 6),
            Text(_how(frame), style: th.textTheme.bodySmall),
          ]),
        ),
      ),
    ]);
  }

  String _how(AiFrame f) {
    if (!f.active) return T.s('아직 프레임을 고르지 않았습니다. 상단에서 메인 AI를 고르면 그 구성으로 일합니다. 고르기 전에는 예전처럼 자동으로 연결된 AI를 씁니다.');
    if (f.isFree) return T.s('Free AI 프레임: FreeLLMapi로 일합니다. FreeLLMapi를 끄고 Free API를 켜면 직접 넣은 무료 키로 일합니다.');
    final major = AiFrame.names[f.main]!;
    if (f.companion.isEmpty) return T.s('{0}만 씁니다. 상단 "함께"에서 Free AI를 고르면 가벼운 일은 Free AI가 맡습니다.', [major]);
    return T.s('개발·코딩처럼 무거운 일은 {0}, 리서치·회의·토론·아이디어·간단한 질문은 {1}가 맡습니다. 한쪽이 막히면 다른 쪽이 이어받습니다.', [major, AiFrame.names[f.companion]!]);
  }
}
