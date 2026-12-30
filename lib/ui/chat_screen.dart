import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../app/app_state.dart';
import '../core/i18n.dart';
import '../core/models.dart';
import '../core/ai_board.dart';
import '../core/savings.dart';
import 'command_bar.dart';

/// 메인 채팅. 명령("클로드 연동해줘")과 대화를 한 입력창에서. 음성 입력 지원.
/// 위쪽 고르기: 자동(최고 품질) / 빠른 것 / 무료만 / 특정 업체 / 여러 AI 합치기(Fusion) → FreeLLMAPI의 Playground 역할도 함.
class ChatScreen extends StatefulWidget {
  const ChatScreen(this.app, {super.key});
  final AppState app;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final speech = SpeechToText();
  bool listening = false;
  bool speechReady = false;

  AppState get app => widget.app;

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = input.text;
    if (t.trim().isEmpty) return;
    input.clear();
    _toEnd();
    await app.send(t);
    _toEnd();
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) scroll.animateTo(scroll.position.maxScrollExtent + 200, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      });

  /// 글·코드 파일을 첨부: 내용을 입력창 아래에 붙인다 (개인정보는 보낼 때 자동으로 가림).
  Future<void> _attach() async {
    final f = await openFile(acceptedTypeGroups: [
      XTypeGroup(label: T.s('글·코드'), extensions: const ['txt', 'md', 'csv', 'json', 'log', 'dart', 'py', 'js', 'ts', 'java', 'kt', 'cs', 'cpp', 'c', 'h', 'html', 'css', 'xml', 'yaml', 'yml', 'sql']),
    ]);
    if (f == null) return;
    final bytes = await f.readAsBytes();
    if (bytes.length > 200 * 1024) {
      app.say(T.s('파일이 너무 큽니다 (200KB까지). 필요한 부분만 붙여 주세요.'));
      return;
    }
    final text = String.fromCharCodes(bytes);
    input.text = '${input.text}\n\n[${T.s('첨부')}: ${f.name}]\n```\n${utf8Safe(bytes, text)}\n```';
  }

  String utf8Safe(List<int> b, String fallback) {
    try {
      return const Utf8Decoder().convert(b);
    } catch (_) {
      return fallback;
    }
  }

  /// 음성 명령: 말한 내용을 입력창에 넣고, 말이 끝나면 바로 보낸다.
  Future<void> _voice() async {
    if (listening) {
      await speech.stop();
      setState(() => listening = false);
      return;
    }
    speechReady = speechReady || await speech.initialize(onError: (_) => setState(() => listening = false));
    if (!speechReady) {
      app.say(T.s('이 기기에서 음성 인식을 쓸 수 없습니다 (마이크 권한 또는 음성 인식 기능 확인).'));
      return;
    }
    const loc = {'ko': 'ko_KR', 'en': 'en_US', 'ja': 'ja_JP', 'zh': 'zh_CN'};
    setState(() => listening = true);
    await speech.listen(
      listenOptions: SpeechListenOptions(partialResults: true, localeId: loc[app.settings.lang]),
      onResult: (r) {
        input.text = r.recognizedWords;
        if (r.finalResult) {
          setState(() => listening = false);
          _send();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final strategy = app.settings.getString('chatStrategy') ?? 'auto';
    final strategies = <String, String>{
      'auto': T.s('자동 · 최고 품질'),
      'auto:fast': T.s('자동 · 빠른 것'),
      'auto:free': T.s('자동 · 무료만'),
      'auto:smart': T.s('자동 · 품질만 보고'),
      'auto:reliable': T.s('자동 · 가장 안정적인'),
      for (final n in app.settings.profiles.keys) 'auto:$n': T.s('내 순서 · {0}', [n]),
      'fusion': T.s('여러 AI 합치기'),
      for (final p in app.router.candidates()) 'auto:${p.id}': p.name,
    };
    final assign = app.assignFor();
    return Column(children: [
      // v1.5.6 채팅 위: 이 세션 이름 · 이 세션에서 아낀 토큰(추정) · 이 세션 AI 배정 (휴대폰은 상단 바로 충분해 숨김)
      if (MediaQuery.sizeOf(context).width >= 600)
        Container(
          key: const Key('chat.sessionBar'),
          padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: th.colorScheme.outlineVariant))),
          child: Wrap(spacing: 10, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(app.sessionTitle.isEmpty ? T.s('ROYALBOSS 대화') : app.sessionTitle,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFFE7F7EE), borderRadius: BorderRadius.circular(6)),
              child: Text(T.s('이 세션 아낀 토큰(추정) {0}', [Savings.short(app.sessionSaved)]),
                  key: const Key('chat.sessionSaved'), style: const TextStyle(fontSize: 12, color: Color(0xFF065F46), fontWeight: FontWeight.w700)),
            ),
            ActionChip(
              key: const Key('chat.assign'),
              avatar: const Icon(Icons.alt_route, size: 16),
              label: Text(assign.auto
                  ? T.s('AI 배정: 자동 · 기획 {0}', [SessionAssign.choiceName(assign.targets['plan']!)])
                  : T.s('AI 배정: 수동')),
              onPressed: () => showAssignDialog(context, app),
            ),
          ]),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
        child: Row(children: [
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: strategies.containsKey(strategy) ? strategy : 'auto',
                items: [for (final e in strategies.entries) DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis))],
                onChanged: (v) => setState(() => app.settings.setString('chatStrategy', v ?? 'auto')),
              ),
            ),
          ),
          IconButton(tooltip: T.s('도움말'), icon: const Icon(Icons.help_outline), onPressed: () => app.send(T.s('도움말'))),
          IconButton(tooltip: T.s('대화 지우기'), icon: const Icon(Icons.delete_sweep_outlined), onPressed: app.clearChat),
        ]),
      ),
      Expanded(
        child: app.chat.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(T.s('무엇이든 말하세요.\n예) 클로드 연동해줘 · 프로젝트 연결해줘 · @프로젝트 할 일'),
                      textAlign: TextAlign.center, style: th.textTheme.bodyLarge?.copyWith(color: th.hintColor)),
                ),
              )
            : ListView.builder(
                controller: scroll,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: app.chat.length + (app.busy ? 1 : 0),
                itemBuilder: (c, i) => i == app.chat.length ? const _Typing() : _Bubble(app.chat[i]),
              ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: CallbackShortcuts(
              bindings: {const SingleActivator(LogicalKeyboardKey.enter): _send},
              child: TextField(
                controller: input,
                minLines: 1,
                maxLines: 6,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(hintText: T.of('typeHere'), isDense: true),
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(tooltip: T.s('파일 첨부 (글·코드·문서)'), icon: const Icon(Icons.attach_file), onPressed: _attach),
          IconButton.filledTonal(
            tooltip: T.s('음성 명령'),
            icon: Icon(listening ? Icons.mic : Icons.mic_none, color: listening ? Colors.redAccent : null),
            onPressed: _voice,
          ),
          const SizedBox(width: 4),
          IconButton.filled(tooltip: T.of('send'), icon: const Icon(Icons.arrow_upward), onPressed: app.busy ? null : _send),
        ]),
      ),
    ]);
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.m);
  final ChatMessage m;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final me = m.role == 'user';
    final bg = me ? th.colorScheme.primary.withValues(alpha: 0.14) : (m.system ? Colors.transparent : th.cardTheme.color);
    return Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: m.system ? Border.all(color: th.dividerColor) : null,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SelectableText(m.content, style: m.system ? th.textTheme.bodyMedium?.copyWith(color: th.hintColor) : null),
            if (m.via != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  // 업체·모델 이름이 길어도 말풍선 밖으로 넘치지 않게 줄인다.
                  Flexible(child: Text(m.via!, maxLines: 1, overflow: TextOverflow.ellipsis, style: th.textTheme.labelSmall?.copyWith(color: th.hintColor))),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    iconSize: 14,
                    tooltip: T.s('복사'),
                    icon: const Icon(Icons.copy),
                    onPressed: () => Clipboard.setData(ClipboardData(text: m.content)),
                  ),
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing();
  @override
  Widget build(BuildContext context) => const Align(
        alignment: Alignment.centerLeft,
        child: Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))),
      );
}
