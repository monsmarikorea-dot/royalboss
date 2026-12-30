import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/hub/screen_share.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/net.dart';

/// v1.5.7 휴대폰 리모트: 휴대폰은 PC 화면을 그대로 받아 보고, 터치·글자를 PC 화면에 그대로 넣는다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  group('휴대폰 계산', () {
    test('글자칸 바뀜 → PC에 보낼 동작(한글 조합 포함)', () {
      expect(RemoteMath.diff('', '안'), [
        {'t': 'text', 'v': '안'}
      ]);
      expect(RemoteMath.diff('가', '간'), [
        {'t': 'key', 'k': 'backspace'},
        {'t': 'text', 'v': '간'}
      ]);
      expect(RemoteMath.diff('abc', 'ab'), [
        {'t': 'key', 'k': 'backspace'}
      ]);
      expect(RemoteMath.diff('abc', 'abc'), isEmpty);
      expect(RemoteMath.diff('hi 😀', 'hi'), [
        {'t': 'key', 'k': 'backspace'},
        {'t': 'key', 'k': 'backspace'}
      ], reason: '이모지는 한 글자로 지운다');
    });

    test('휴대폰 좌표 → PC 좌표, 두 손가락 확대는 손가락 사이 내용을 그대로 붙잡는다', () {
      expect(RemoteMath.toPc(const Offset(100, 50), fit: 0.5), const Offset(200, 100));
      expect(RemoteMath.toPc(const Offset(110, 60), fit: 0.5, scale: 2, offset: const Offset(10, 10)), const Offset(100, 50));
      final (s, o) = RemoteMath.pinch(
          scale0: 1, offset0: Offset.zero, focal0: const Offset(100, 100), dist0: 100, focal: const Offset(100, 100), dist: 200);
      expect(s, 2);
      // 손가락 사이 점(100,100)은 확대 전후 같은 PC 자리를 가리킨다.
      expect(RemoteMath.toPc(const Offset(100, 100), fit: 1, scale: s, offset: o), const Offset(100, 100));
      final (s2, _) = RemoteMath.pinch(
          scale0: 1, offset0: Offset.zero, focal0: Offset.zero, dist0: 100, focal: Offset.zero, dist: 10);
      expect(s2, 1, reason: '맞춤보다 작게는 줄이지 않는다');
    });

    test('보내는 해상도: 긴 변 1600 이하로 줄인다', () {
      expect(ScreenShare.captureRatio(const Size(800, 600)), 1);
      expect(ScreenShare.captureRatio(const Size(3200, 1800)), 0.5);
    });
  });

  Widget pcApp({required void Function() onTap, required void Function(String) onSubmit, TextEditingController? ctl}) {
    final nav = GlobalKey<NavigatorState>();
    ScreenShare.I.navigator = nav;
    return MaterialApp(
      navigatorKey: nav,
      builder: (c, child) => ScreenShare.I.wrap(child!),
      home: Scaffold(
        body: Column(children: [
          SizedBox(width: 200, height: 60, child: ElevatedButton(onPressed: onTap, child: const Text('누르기'))),
          TextField(key: const Key('f'), controller: ctl, textInputAction: TextInputAction.send, onSubmitted: onSubmit),
        ]),
      ),
    );
  }

  testWidgets('휴대폰 터치·글자·엔터·지우기·뒤로가 PC 화면에 그대로 들어간다', (t) async {
    var taps = 0;
    String? submitted;
    final ctl = TextEditingController();
    await t.pumpWidget(pcApp(onTap: () => taps++, onSubmit: (v) => submitted = v, ctl: ctl));

    // 버튼 누르기(휴대폰 터치)
    final b = t.getCenter(find.byType(ElevatedButton));
    ScreenShare.I.handle({'t': 'p', 'e': 'down', 'x': b.dx, 'y': b.dy});
    ScreenShare.I.handle({'t': 'p', 'e': 'up', 'x': b.dx, 'y': b.dy});
    await t.pumpAndSettle();
    expect(taps, 1);

    // 끌다가 취소되면 누르지 않은 것
    ScreenShare.I.handle({'t': 'p', 'e': 'down', 'x': b.dx, 'y': b.dy});
    ScreenShare.I.handle({'t': 'p', 'e': 'cancel', 'x': b.dx, 'y': b.dy});
    await t.pumpAndSettle();
    expect(taps, 1);

    // 글자칸을 눌러 커서를 놓고 글자 넣기
    expect(ScreenShare.I.insertText('x'), false, reason: '커서가 없으면 넣지 않는다');
    final f = t.getCenter(find.byKey(const Key('f')));
    ScreenShare.I.handle({'t': 'p', 'e': 'down', 'x': f.dx, 'y': f.dy});
    ScreenShare.I.handle({'t': 'p', 'e': 'up', 'x': f.dx, 'y': f.dy});
    await t.pumpAndSettle();
    for (final m in [...RemoteMath.diff('', '안녕하세요'), ...RemoteMath.diff('안녕하세요', '안녕')]) {
      ScreenShare.I.handle(m);
    }
    await t.pump();
    expect(ctl.text, '안녕');
    ScreenShare.I.handle({'t': 'key', 'k': 'enter'});
    await t.pump();
    expect(submitted, '안녕', reason: '엔터 = 그 칸의 보내기');

    // 뒤로: 열린 대화상자를 닫는다
    showDialog<void>(context: t.element(find.byType(ElevatedButton)), builder: (_) => const AlertDialog(content: Text('대화')));
    await t.pumpAndSettle();
    expect(find.text('대화'), findsOneWidget);
    ScreenShare.I.handle({'t': 'key', 'k': 'back'});
    await t.pumpAndSettle();
    expect(find.text('대화'), findsNothing);
  });

  testWidgets('PC 허브: 통합 키가 맞는 휴대폰만 붙고, 붙으면 크기와 화면(PNG)을 받는다', (t) async {
    SharedPreferences.setMockInitialValues({});
    late AppState hub;
    await t.runAsync(() async {
      hub = await AppState.create();
      await hub.startGateway();
    });
    addTearDown(() async => hub.gateway?.stop());
    await t.pumpWidget(pcApp(onTap: () {}, onSubmit: (_) {}));
    final url = 'ws://127.0.0.1:${hub.gateway!.port}/api/remote/screen';

    await t.runAsync(() async {
      await expectLater(WebSocket.connect(url, headers: {'authorization': 'Bearer wrong'}), throwsA(isA<WebSocketException>()));
      final ws = await WebSocket.connect(url, headers: {'authorization': 'Bearer ${hub.unifiedKey}'});
      final got = <Object>[];
      final sub = ws.listen((m) => got.add(m as Object));
      for (var i = 0; i < 50 && !got.any((m) => m is List<int>); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      expect(ScreenShare.I.viewers.value, 1);
      final size = jsonDecode(got.whereType<String>().first) as Map;
      expect(size['t'], 'size');
      expect((size['w'] as num) > 0, true);
      final png = got.whereType<List<int>>().first;
      expect(png.sublist(1, 4), utf8.encode('PNG'));
      await sub.cancel();
      await ws.close();
      for (var i = 0; i < 20 && ScreenShare.I.viewers.value > 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    expect(ScreenShare.I.viewers.value, 0, reason: '끊으면 PC 표시도 사라진다');
    await ScreenShare.I.closeAll();
  });
}
