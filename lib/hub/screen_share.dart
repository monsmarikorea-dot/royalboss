import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 휴대폰 리모트(v1.5.7): PC ROYALBOSS 화면을 그대로 휴대폰에 보내고,
/// 휴대폰의 터치·글자 입력을 PC 화면에 그대로 넣는다.
/// 휴대폰 앱은 자기 화면을 따로 그리지 않으므로 PC와 UI·조작이 항상 똑같다.
///
/// 주고받는 것 (WebSocket `/api/remote/screen`, 통합 키로 인증):
///  - PC → 휴대폰: `{"t":"size","w":논리폭,"h":논리높이,"name":PC이름}` 문자 + PNG 바이너리(화면)
///  - 휴대폰 → PC: `{"t":"p","e":"down|move|up|cancel","x":..,"y":..}` (PC 논리 좌표),
///    `{"t":"text","v":"글자"}`, `{"t":"key","k":"enter|backspace|esc|tab"}`
class ScreenShare {
  ScreenShare._();
  static final ScreenShare I = ScreenShare._();

  /// PC 앱 맨 바깥(MaterialApp.builder)에 감싸는 경계. 대화상자·메뉴까지 함께 찍힌다.
  final GlobalKey boundaryKey = GlobalKey(debugLabel: 'rb-screen');

  /// 뒤로(휴대폰 뒤로 단추·Esc)에 쓸 내비게이터.
  GlobalKey<NavigatorState>? navigator;

  /// 지금 붙어 있는 휴대폰 수(PC 화면 구석에 "휴대폰에서 조작 중" 표시).
  final ValueNotifier<int> viewers = ValueNotifier(0);

  /// 한 장 찍는 최소 간격(초당 약 5장). 화면이 바뀌지 않았으면 찍지 않는다.
  static const interval = Duration(milliseconds: 200);

  /// 보내는 화면의 긴 변 최대 픽셀(무선 대역·PC 부하를 줄인다). 휴대폰에서 두 손가락으로 확대해 본다.
  static const maxEdge = 1600.0;

  final Set<WebSocket> _clients = {};
  Timer? _timer;
  bool _dirty = true;
  bool _busy = false;
  bool _frameHooked = false;
  Size? _lastSize;
  int _lastHash = 0;
  final _clock = Stopwatch()..start();

  /// 게이트웨이가 인증을 마친 소켓을 넘긴다.
  void attach(WebSocket ws) {
    _hookFrames();
    _clients.add(ws);
    viewers.value = _clients.length;
    _lastSize = null; // 새로 붙은 휴대폰에 크기부터 보낸다
    _lastHash = 0;
    _dirty = true;
    _timer ??= Timer.periodic(interval, (_) => unawaited(_tick()));
    ws.listen((m) {
      if (m is String) {
        try {
          handle((jsonDecode(m) as Map).cast<String, dynamic>());
        } catch (_) {}
      }
    }, onDone: () => _drop(ws), onError: (_) => _drop(ws), cancelOnError: true);
  }

  void _drop(WebSocket ws) {
    _clients.remove(ws);
    viewers.value = _clients.length;
    if (_activePointer != null) _pointer('cancel', _lastPos);
    if (_clients.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
  }

  /// PC 앱을 끌 때 붙은 휴대폰을 모두 끊는다.
  Future<void> closeAll() async {
    for (final c in _clients.toList()) {
      await c.close();
    }
    _clients.clear();
    viewers.value = 0;
    _timer?.cancel();
    _timer = null;
  }

  void _hookFrames() {
    if (_frameHooked) return;
    _frameHooked = true;
    SchedulerBinding.instance.addPersistentFrameCallback((_) => _dirty = true);
  }

  Future<void> _tick() async {
    if (_busy || !_dirty || _clients.isEmpty) return;
    final ro = boundaryKey.currentContext?.findRenderObject();
    if (ro is! RenderRepaintBoundary || !ro.hasSize || ro.size.isEmpty) return;
    _busy = true;
    _dirty = false;
    try {
      final size = ro.size;
      final ratio = captureRatio(size);
      final img = await ro.toImage(pixelRatio: ratio);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      img.dispose();
      if (data == null) return;
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      if (size != _lastSize) {
        _lastSize = size;
        _send(jsonEncode({'t': 'size', 'w': size.width, 'h': size.height, 'name': Platform.localHostname}));
      }
      final h = Object.hashAll([bytes.length, for (var i = 0; i < bytes.length; i += 97) bytes[i]]);
      if (h == _lastHash) return; // 깜빡임 등으로 다시 그렸어도 모양이 같으면 보내지 않는다
      _lastHash = h;
      _send(bytes);
    } catch (_) {
      // 창이 최소화된 순간 등은 다음 주기에 다시 찍는다.
    } finally {
      _busy = false;
    }
  }

  void _send(Object m) {
    for (final c in _clients.toList()) {
      try {
        c.add(m);
      } catch (_) {
        _drop(c);
      }
    }
  }

  /// 보낼 해상도 배율: 긴 변이 [maxEdge]를 넘지 않게 줄인다(작은 창은 그대로).
  static double captureRatio(Size logical) {
    final edge = logical.longestSide;
    if (edge <= 0) return 1;
    return edge > maxEdge ? maxEdge / edge : 1.0;
  }

  // ───── 휴대폰 입력 → PC 화면 ─────

  /// 휴대폰에서 온 메시지 하나를 PC 화면에 넣는다(테스트에서도 직접 부른다).
  void handle(Map<String, dynamic> m) {
    switch (m['t']) {
      case 'p':
        final x = (m['x'] as num?)?.toDouble() ?? 0, y = (m['y'] as num?)?.toDouble() ?? 0;
        _pointer('${m['e']}', Offset(x, y));
      case 'text':
        insertText('${m['v'] ?? ''}');
      case 'key':
        key('${m['k'] ?? ''}');
    }
  }

  int _pointerSeq = 70000;
  int? _activePointer;
  Offset _lastPos = Offset.zero;
  static const _device = 4747;

  int get _viewId => WidgetsBinding.instance.platformDispatcher.implicitView?.viewId ?? 0;

  void _pointer(String e, Offset pos) {
    final g = GestureBinding.instance;
    final t = _clock.elapsed;
    final v = _viewId;
    switch (e) {
      case 'down':
        if (_activePointer != null) _pointer('cancel', _lastPos);
        _activePointer = ++_pointerSeq;
        _lastPos = pos;
        g.handlePointerEvent(PointerAddedEvent(viewId: v, timeStamp: t, kind: PointerDeviceKind.touch, device: _device, position: pos));
        g.handlePointerEvent(PointerDownEvent(
            viewId: v, timeStamp: t, pointer: _activePointer!, kind: PointerDeviceKind.touch, device: _device, position: pos));
      case 'move':
        if (_activePointer == null) return;
        g.handlePointerEvent(PointerMoveEvent(
            viewId: v, timeStamp: t, pointer: _activePointer!, kind: PointerDeviceKind.touch, device: _device, position: pos, delta: pos - _lastPos));
        _lastPos = pos;
      case 'up':
      case 'cancel':
        if (_activePointer == null) return;
        g.handlePointerEvent(e == 'up'
            ? PointerUpEvent(viewId: v, timeStamp: t, pointer: _activePointer!, kind: PointerDeviceKind.touch, device: _device, position: pos)
            : PointerCancelEvent(viewId: v, timeStamp: t, pointer: _activePointer!, kind: PointerDeviceKind.touch, device: _device, position: pos));
        g.handlePointerEvent(PointerRemovedEvent(viewId: v, timeStamp: t, kind: PointerDeviceKind.touch, device: _device, position: pos));
        _activePointer = null;
    }
    _dirty = true;
  }

  /// 지금 PC 화면에서 글자 입력 커서가 있는 칸.
  EditableTextState? focusedField() {
    final ctx = FocusManager.instance.primaryFocus?.context;
    if (ctx == null) return null;
    if (ctx is StatefulElement && ctx.state is EditableTextState) return ctx.state as EditableTextState;
    return ctx.findAncestorStateOfType<EditableTextState>();
  }

  /// 커서 자리에 글자를 넣는다(선택한 글자가 있으면 바꾼다). 넣을 칸이 없으면 false.
  bool insertText(String text) {
    final st = focusedField();
    if (st == null || text.isEmpty || st.widget.readOnly) return false;
    final v = st.textEditingValue;
    final sel = v.selection.isValid ? v.selection : TextSelection.collapsed(offset: v.text.length);
    final next = v.text.replaceRange(sel.start, sel.end, text);
    st.userUpdateTextEditingValue(
        TextEditingValue(text: next, selection: TextSelection.collapsed(offset: sel.start + text.length)), SelectionChangedCause.keyboard);
    _dirty = true;
    return true;
  }

  /// 특수 키: enter(보내기·줄바꿈), backspace, tab(다음 칸), esc(뒤로·닫기).
  bool key(String k) {
    _dirty = true;
    switch (k) {
      case 'esc':
      case 'back':
        final st = focusedField();
        if (st != null && k == 'esc') {
          FocusManager.instance.primaryFocus?.unfocus();
          return true;
        }
        final nav = navigator?.currentState;
        if (nav != null) unawaited(nav.maybePop());
        return true;
      case 'tab':
        return FocusManager.instance.primaryFocus?.nextFocus() ?? false;
    }
    final st = focusedField();
    if (st == null) return false;
    final w = st.widget;
    final v = st.textEditingValue;
    switch (k) {
      case 'enter':
        final action = w.textInputAction;
        if (w.maxLines != 1 && (action == null || action == TextInputAction.newline)) return insertText('\n');
        st.performAction(action ?? TextInputAction.done);
        return true;
      case 'backspace':
        if (w.readOnly) return false;
        final sel = v.selection.isValid ? v.selection : TextSelection.collapsed(offset: v.text.length);
        String next;
        int at;
        if (!sel.isCollapsed) {
          next = v.text.replaceRange(sel.start, sel.end, '');
          at = sel.start;
        } else {
          if (sel.start == 0) return false;
          final before = v.text.substring(0, sel.start).characters.skipLast(1).toString();
          next = before + v.text.substring(sel.start);
          at = before.length;
        }
        st.userUpdateTextEditingValue(TextEditingValue(text: next, selection: TextSelection.collapsed(offset: at)), SelectionChangedCause.keyboard);
        return true;
    }
    return false;
  }

  /// PC 앱을 감싼다: 화면 찍기 경계 + 휴대폰이 조작 중일 때 오른쪽 위 작은 표시.
  Widget wrap(Widget child, {String label = '📱'}) => Stack(textDirection: TextDirection.ltr, children: [
        RepaintBoundary(key: boundaryKey, child: child),
        Positioned(
          top: 4,
          right: 140,
          child: IgnorePointer(
            child: ValueListenableBuilder<int>(
              valueListenable: viewers,
              builder: (_, n, _) => n == 0
                  ? const SizedBox.shrink()
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: const Color(0xCC1B5E20), borderRadius: BorderRadius.circular(10)),
                      child: Text(label, textDirection: TextDirection.ltr, style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 11)),
                    ),
            ),
          ),
        ),
      ]);
}

/// 휴대폰 쪽 계산(순수 함수, 테스트로 고정).
class RemoteMath {
  /// 휴대폰 글자칸의 이전/지금 내용으로 PC에 보낼 동작을 만든다(한글 조합 중 바뀜도 지우고 다시 씀).
  static List<Map<String, dynamic>> diff(String before, String after) {
    if (before == after) return const [];
    var common = 0;
    final a = before.characters.toList(), b = after.characters.toList();
    while (common < a.length && common < b.length && a[common] == b[common]) {
      common++;
    }
    return [
      for (var i = common; i < a.length; i++) {'t': 'key', 'k': 'backspace'},
      if (common < b.length) {'t': 'text', 'v': b.sublist(common).join()},
    ];
  }

  /// 휴대폰 화면 좌표 → PC 논리 좌표. [fit]: PC 화면을 휴대폰에 맞춘 배율, [scale]/[offset]: 확대·이동.
  static Offset toPc(Offset local, {required double fit, double scale = 1, Offset offset = Offset.zero}) =>
      (local - offset) / (scale * fit);

  /// 두 손가락 확대: 시작 때 값과 지금 손가락 위치로 새 배율·이동을 만든다. 손가락 사이 점이 같은 내용을 가리키게 유지.
  static (double, Offset) pinch({
    required double scale0,
    required Offset offset0,
    required Offset focal0,
    required double dist0,
    required Offset focal,
    required double dist,
    double min = 1,
    double max = 6,
  }) {
    final s = dist0 <= 0 ? scale0 : (scale0 * dist / dist0).clamp(min, max).toDouble();
    final content = (focal0 - offset0) / scale0;
    return (s, focal - content * s);
  }
}
