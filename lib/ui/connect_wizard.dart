import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../app/connect_flow.dart';
import '../core/frame.dart';
import '../core/i18n.dart';

/// 반짝이는 연결 아이콘을 누르면 뜨는 연결 마법사.
Future<void> showConnectWizard(BuildContext context, AppState app, String target, {ConnectOps? ops}) async {
  if (!app.isHub) {
    app.say(T.s('{0} 연결은 PC(허브)에서 합니다. 휴대폰은 허브와 연결하면 PC의 구성을 그대로 씁니다.', [AiFrame.names[target] ?? target]));
    return;
  }
  final flow = ConnectFlow(target, ops ?? AppConnectOps(app), includeOllama: app.settings.ollamaEnabled);
  app.frameBusy = target;
  app.refresh();
  try {
    await showDialog<void>(context: context, barrierDismissible: false, builder: (_) => ConnectWizard(flow));
  } finally {
    flow.cancel();
    app.frameBusy = null;
    await app.refreshFrame();
  }
}

class ConnectWizard extends StatefulWidget {
  const ConnectWizard(this.flow, {super.key});
  final ConnectFlow flow;
  @override
  State<ConnectWizard> createState() => _ConnectWizardState();
}

class _ConnectWizardState extends State<ConnectWizard> {
  final input = TextEditingController();
  ConnectFlow get flow => widget.flow;

  Timer? _clip;
  String _lastClip = '';
  static final _freeKey = RegExp(r'^freellmapi-[A-Za-z0-9_\-]{8,}$');

  @override
  void initState() {
    super.initState();
    flow.addListener(_changed);
    flow.run(); // 누르는 즉시 자동 단계부터 시작
    // 통합 키 단계: FreeLLMapi 창에서 Copy Key만 누르면 클립보드에서 알아채 붙여넣기 없이 넘어간다.
    _clip = Timer.periodic(const Duration(seconds: 1), (_) => _watchClipboard());
  }

  Future<void> _watchClipboard() async {
    final cur = flow.current;
    if (cur == null || cur.id != 'f.key' || cur.state != FlowState.action) return;
    try {
      final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim() ?? '';
      if (text == _lastClip || !_freeKey.hasMatch(text)) return;
      _lastClip = text; // 같은 값으로 되풀이하지 않는다(틀린 키였을 때)
      flow.userDone(text);
    } catch (_) {
      // 클립보드를 못 읽는 환경이면 직접 붙여넣으면 된다.
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _clip?.cancel();
    flow.removeListener(_changed);
    input.dispose();
    super.dispose();
  }

  Widget _icon(ConnectStep s, ColorScheme cs) => switch (s.state) {
        FlowState.done => const Icon(Icons.check_circle, color: Color(0xFF3DDC84), size: 20),
        FlowState.skipped => Icon(Icons.check_circle_outline, color: cs.outline, size: 20),
        FlowState.running => const SizedBox(width: 20, height: 20, child: Padding(padding: EdgeInsets.all(2), child: CircularProgressIndicator(strokeWidth: 2))),
        FlowState.action => Icon(Icons.pan_tool_alt_outlined, color: cs.primary, size: 20),
        FlowState.failed => Icon(Icons.error_outline, color: cs.error, size: 20),
        FlowState.waiting => Icon(Icons.radio_button_unchecked, color: cs.outlineVariant, size: 20),
      };

  String _stateText(ConnectStep s) => switch (s.state) {
        FlowState.done => T.s('완료'),
        FlowState.skipped => T.s('이미 돼 있음'),
        FlowState.running => T.s('진행 중…'),
        FlowState.action => T.s('직접 해 주세요'),
        FlowState.failed => T.s('실패'),
        FlowState.waiting => '',
      };

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final cs = th.colorScheme;
    final name = AiFrame.names[flow.target] ?? flow.target;
    return AlertDialog(
      title: Row(children: [
        Expanded(child: Text(T.s('{0} 연결', [name]))),
        Text('${flow.doneCount}/${flow.steps.length}', style: th.textTheme.labelMedium),
      ]),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(T.s('설치와 실행은 자동으로 진행합니다. 계정 로그인처럼 직접 해야 하는 단계에서만 멈춰서 안내합니다.'), style: th.textTheme.bodySmall),
            const SizedBox(height: 12),
            for (final (i, s) in flow.steps.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _icon(s, cs),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Flexible(child: Text('${i + 1}. ${s.title}', style: th.textTheme.titleSmall)),
                        const SizedBox(width: 8),
                        Text(_stateText(s), style: th.textTheme.labelSmall?.copyWith(color: s.state == FlowState.failed ? cs.error : cs.onSurfaceVariant)),
                      ]),
                      if ((s.state == FlowState.action || s.state == FlowState.failed) && s.detail.isNotEmpty)
                        Padding(padding: const EdgeInsets.only(top: 4), child: Text(s.detail, style: th.textTheme.bodySmall)),
                      if (s.state == FlowState.done && s.detail.isNotEmpty && !s.manual)
                        Padding(padding: const EdgeInsets.only(top: 2), child: Text(s.detail, maxLines: 2, overflow: TextOverflow.ellipsis, style: th.textTheme.bodySmall)),
                      if (s.state == FlowState.action) ...[
                        if (s.links.isNotEmpty)
                          Wrap(spacing: 8, children: [
                            for (final l in s.links) TextButton.icon(icon: const Icon(Icons.open_in_new, size: 16), label: Text(l.$1), onPressed: () => flow.open(l.$2)),
                          ]),
                        if (s.wantsInput)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 4),
                            child: TextField(
                              key: const Key('wizard.input'),
                              controller: input,
                              obscureText: true,
                              decoration: InputDecoration(isDense: true, border: const OutlineInputBorder(), hintText: 'freellmapi-…', labelText: T.s('통합 키')),
                            ),
                          ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilledButton(
                            key: const Key('wizard.next'),
                            onPressed: () {
                              flow.userDone(s.wantsInput ? input.text : '');
                              input.clear();
                            },
                            child: Text(s.id == 'm.login' ? T.s('로그인 완료') : (s.wantsInput ? T.s('확인') : T.s('다음'))),
                          ),
                        ),
                      ],
                      if (s.state == FlowState.failed && s.fallback.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(T.s('자동 설치가 되지 않았습니다. 아래에서 직접 설치한 뒤 다시 시도를 누르면 이어서 진행합니다.'), style: th.textTheme.bodySmall),
                        ),
                        Wrap(spacing: 8, children: [
                          for (final l in s.fallback)
                            TextButton.icon(icon: const Icon(Icons.download, size: 16), label: Text(l.$1), onPressed: () => flow.open(l.$2)),
                        ]),
                      ],
                      if (s.state == FlowState.failed)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            key: const Key('wizard.retry'),
                            icon: const Icon(Icons.refresh, size: 16),
                            label: Text(T.s('다시 시도')),
                            onPressed: () {
                              s.state = FlowState.waiting;
                              flow.run();
                            },
                          ),
                        ),
                    ]),
                  ),
                ]),
              ),
            if (flow.done)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(children: [
                  const Icon(Icons.celebration_outlined, size: 18, color: Color(0xFF3DDC84)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(T.s('{0} 연결이 끝났습니다. 이제 상단에서 골라 바로 쓸 수 있어요.', [name]), style: th.textTheme.bodyMedium)),
                ]),
              ),
          ]),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('wizard.close'),
          onPressed: () => Navigator.pop(context),
          child: Text(flow.done ? T.s('닫기') : T.s('나중에')),
        ),
      ],
    );
  }
}
