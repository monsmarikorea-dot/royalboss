import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../core/i18n.dart';
import '../hub/screen_share.dart' show RemoteMath;

/// 휴대폰 앱(v1.5.7): PC ROYALBOSS의 리모트.
/// 휴대폰은 자기 화면을 따로 그리지 않고 PC 화면을 그대로 보여 주며, 터치·글자를 PC로 보낸다.
/// 그래서 PC에서 되는 조작은 휴대폰에서도 모두 똑같이 된다.
class RemoteHome extends StatelessWidget {
  const RemoteHome(this.app, {super.key});
  final AppState app;

  @override
  Widget build(BuildContext context) => app.settings.hubUrl.isEmpty ? _PairView(app) : RemoteScreen(app);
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
          Text(T.s('PC ROYALBOSS → 설정 → 휴대폰 연결 허용을 켜고, 나오는 연결 코드를 여기에 붙여 넣으세요. 연결하면 PC 화면이 그대로 보이고 똑같이 조작할 수 있습니다.')),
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

/// PC 화면 보기·조작.
class RemoteScreen extends StatefulWidget {
  const RemoteScreen(this.app, {super.key});
  final AppState app;
  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  WebSocket? ws;
  Uint8List? frame;
  Size pc = Size.zero;
  String pcName = '';
  String status = 'connecting'; // connecting | on | off
  int fails = 0;
  Timer? retry;
  bool disposed = false;

  // 확대·이동(두 손가락)
  double scale = 1;
  Offset offset = Offset.zero;
  Size view = Size.zero;
  bool centered = false;
  final Map<int, Offset> fingers = {};
  int? forwarding; // PC로 보내는 중인 손가락
  bool pinching = false;
  double scale0 = 1, dist0 = 0;
  Offset offset0 = Offset.zero, focal0 = Offset.zero;

  // 글자 입력
  bool keyboard = false;
  final input = TextEditingController();
  final inputFocus = FocusNode();
  String sent = '';

  @override
  void initState() {
    super.initState();
    unawaited(connect());
  }

  @override
  void dispose() {
    disposed = true;
    retry?.cancel();
    ws?.close();
    input.dispose();
    inputFocus.dispose();
    super.dispose();
  }

  Future<void> connect() async {
    retry?.cancel();
    if (disposed) return;
    setState(() => status = 'connecting');
    final s = widget.app.settings;
    try {
      final u = Uri.parse(s.hubUrl).replace(scheme: s.hubUrl.startsWith('https') ? 'wss' : 'ws', path: '/api/remote/screen');
      final sock = await WebSocket.connect(u.toString(), headers: {'authorization': 'Bearer ${s.hubToken}'}).timeout(const Duration(seconds: 8));
      if (disposed) {
        await sock.close();
        return;
      }
      ws = sock;
      fails = 0;
      setState(() => status = 'on');
      sock.listen(_onMessage, onDone: _lost, onError: (_) => _lost(), cancelOnError: true);
    } catch (_) {
      _lost();
    }
  }

  void _onMessage(dynamic m) {
    if (m is List<int>) {
      setState(() => frame = m is Uint8List ? m : Uint8List.fromList(m));
    } else if (m is String) {
      try {
        final j = (jsonDecode(m) as Map).cast<String, dynamic>();
        if (j['t'] == 'size') {
          setState(() {
            pc = Size((j['w'] as num).toDouble(), (j['h'] as num).toDouble());
            pcName = '${j['name'] ?? ''}';
            centered = false;
          });
        }
      } catch (_) {}
    }
  }

  void _lost() {
    ws = null;
    if (disposed) return;
    fails++;
    setState(() => status = 'off');
    // PC IP가 바뀌었을 수 있으니 몇 번 실패하면 같은 와이파이에서 다시 찾는다.
    if (fails % 3 == 0) unawaited(widget.app.findHub());
    retry = Timer(Duration(seconds: math.min(10, 1 << math.min(fails, 4))), () => unawaited(connect()));
  }

  void send(Map<String, dynamic> m) {
    try {
      ws?.add(jsonEncode(m));
    } catch (_) {}
  }

  double get fit => pc.isEmpty || view.isEmpty ? 1 : math.min(view.width / pc.width, view.height / pc.height);

  void resetView() {
    scale = 1;
    offset = Offset((view.width - pc.width * fit) / 2, (view.height - pc.height * fit) / 2);
    centered = true;
  }

  void _sendPointer(String e, Offset local) {
    final p = RemoteMath.toPc(local, fit: fit, scale: scale, offset: offset);
    send({'t': 'p', 'e': e, 'x': p.dx, 'y': p.dy});
  }

  void _down(PointerDownEvent e) {
    fingers[e.pointer] = e.localPosition;
    if (fingers.length == 1 && !pinching) {
      forwarding = e.pointer;
      _sendPointer('down', e.localPosition);
      return;
    }
    // 두 손가락: PC 쪽 누름은 취소하고 휴대폰에서 확대·이동
    if (forwarding != null) {
      _sendPointer('cancel', fingers[forwarding] ?? e.localPosition);
      forwarding = null;
    }
    if (fingers.length >= 2) {
      final pts = fingers.values.take(2).toList();
      pinching = true;
      scale0 = scale;
      offset0 = offset;
      focal0 = (pts[0] + pts[1]) / 2;
      dist0 = (pts[0] - pts[1]).distance;
    }
  }

  void _move(PointerMoveEvent e) {
    if (!fingers.containsKey(e.pointer)) return;
    fingers[e.pointer] = e.localPosition;
    if (e.pointer == forwarding) return _sendPointer('move', e.localPosition);
    if (pinching && fingers.length >= 2) {
      final pts = fingers.values.take(2).toList();
      final (s, o) = RemoteMath.pinch(
          scale0: scale0, offset0: offset0, focal0: focal0, dist0: dist0, focal: (pts[0] + pts[1]) / 2, dist: (pts[0] - pts[1]).distance);
      setState(() {
        scale = s;
        offset = o;
      });
    }
  }

  void _up(PointerEvent e, {bool cancel = false}) {
    fingers.remove(e.pointer);
    if (e.pointer == forwarding) {
      _sendPointer(cancel ? 'cancel' : 'up', e.localPosition);
      forwarding = null;
    }
    if (fingers.isEmpty) {
      pinching = false;
      if (scale <= 1.02) setState(resetView);
    }
  }

  void _typed(String now) {
    for (final m in RemoteMath.diff(sent, now)) {
      send(m);
    }
    sent = now;
  }

  void _enter() {
    send({'t': 'key', 'k': 'enter'});
    input.clear();
    sent = '';
    inputFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final dot = status == 'on' ? Colors.greenAccent : status == 'connecting' ? Colors.amber : Colors.redAccent;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (keyboard) return setState(() => keyboard = false);
        send({'t': 'key', 'k': 'back'}); // 휴대폰 뒤로 = PC 화면에서 뒤로(대화상자 닫기 등)
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(children: [
            // 위 작은 줄: 연결 상태 · PC 이름 · 키보드 · 맞춤 · 뒤로 · 메뉴
            Container(
              height: 40,
              color: const Color(0xFF14161B),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(children: [
                Icon(Icons.circle, size: 10, color: dot),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    status == 'on'
                        ? T.s('PC {0} 조작 중', [pcName])
                        : status == 'connecting'
                            ? T.s('PC에 연결하는 중…')
                            : T.s('PC와 연결이 끊겼습니다. 다시 연결합니다…'),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
                IconButton(
                  tooltip: T.s('글자 입력'),
                  icon: Icon(keyboard ? Icons.keyboard_hide : Icons.keyboard, color: Colors.white, size: 20),
                  onPressed: () => setState(() {
                    keyboard = !keyboard;
                    if (keyboard) {
                      input.clear();
                      sent = '';
                      inputFocus.requestFocus();
                    }
                  }),
                ),
                IconButton(
                  tooltip: T.s('화면 맞춤'),
                  icon: const Icon(Icons.fit_screen, color: Colors.white, size: 20),
                  onPressed: () => setState(resetView),
                ),
                IconButton(
                  tooltip: T.s('뒤로'),
                  icon: const Icon(Icons.undo, color: Colors.white, size: 20),
                  onPressed: () => send({'t': 'key', 'k': 'back'}),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.white, size: 20),
                  onSelected: (v) async {
                    if (v == 'retry') return connect();
                    if (v == 'unpair') {
                      widget.app.settings.hubUrl = '';
                      await widget.app.settings.save();
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'retry', child: Text(T.s('다시 연결'))),
                    PopupMenuItem(value: 'unpair', child: Text(T.s('다른 PC에 연결'))),
                  ],
                ),
              ]),
            ),
            Expanded(
              child: LayoutBuilder(builder: (context, c) {
                final v = Size(c.maxWidth, c.maxHeight);
                if (v != view || !centered) {
                  view = v;
                  resetView();
                }
                if (frame == null || pc.isEmpty) {
                  return Center(
                    child: Text(status == 'on' ? T.s('PC 화면을 받는 중…') : T.s('PC ROYALBOSS가 켜져 있고 같은 와이파이인지 확인하세요'),
                        style: const TextStyle(color: Colors.white70)),
                  );
                }
                return Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: _down,
                  onPointerMove: _move,
                  onPointerUp: _up,
                  onPointerCancel: (e) => _up(e, cancel: true),
                  child: ClipRect(
                    child: Stack(children: [
                      Positioned(
                        left: offset.dx,
                        top: offset.dy,
                        width: pc.width * fit * scale,
                        height: pc.height * fit * scale,
                        child: Image.memory(frame!, gaplessPlayback: true, fit: BoxFit.fill, filterQuality: FilterQuality.medium),
                      ),
                    ]),
                  ),
                );
              }),
            ),
            if (keyboard)
              Container(
                color: th.colorScheme.surface,
                padding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      controller: input,
                      focusNode: inputFocus,
                      autofocus: true,
                      onChanged: _typed,
                      onSubmitted: (_) => _enter(),
                      textInputAction: TextInputAction.send,
                      decoration: InputDecoration(isDense: true, hintText: T.s('PC 화면의 글자칸에 그대로 입력됩니다')),
                    ),
                  ),
                  IconButton(tooltip: T.s('지우기'), icon: const Icon(Icons.backspace_outlined), onPressed: () {
                    if (input.text.isNotEmpty) {
                      final t = input.text.characters.skipLast(1).toString();
                      input.text = t;
                      _typed(t);
                    } else {
                      send({'t': 'key', 'k': 'backspace'});
                    }
                  }),
                  IconButton(tooltip: T.s('보내기'), icon: const Icon(Icons.keyboard_return), onPressed: _enter),
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}
