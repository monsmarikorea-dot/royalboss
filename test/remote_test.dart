import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/hub/cli.dart' show Project;
import 'package:royalboss/ui/remote_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/net.dart';

/// v1.5.7 휴대폰 리모컨: 휴대폰은 PC 상태를 받아 같은 메뉴로 보여 주고, 조작은 PC에서 실행된다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  test('PC(허브) ↔ 휴대폰: 상태 받기, 바뀐 때만 내용, 채팅·프레임·AI 배정·프로젝트 조작이 PC에서 실행', () async {
    SharedPreferences.setMockInitialValues({});
    final hub = await AppState.create();
    await hub.startGateway();
    addTearDown(() async => hub.gateway?.stop());
    hub.projects.add(Project('demo', '/tmp/demo'));
    hub.settings.setRules('1', ['상위 규칙 하나'], ['하위 규칙 하나']);

    final phone = await AppState.create();
    phone.settings
      ..hubUrl = 'http://127.0.0.1:${hub.gateway!.port}'
      ..hubToken = hub.unifiedKey;
    final link = RemoteLink(phone);
    addTearDown(link.dispose);

    await link.poll();
    expect(link.online, true);
    expect((link.state['projects'] as List).first['name'], 'demo');
    expect(link.state.containsKey('unifiedKey'), false);
    expect(jsonEncode(link.state).contains('/tmp/demo'), false, reason: '폴더 경로는 보내지 않는다');
    expect(link.state['rules'], {'upper': ['상위 규칙 하나'], 'lower': ['하위 규칙 하나']}, reason: '규칙 전문을 휴대폰에서 본다');
    expect(jsonEncode(link.state).contains(hub.unifiedKey), false, reason: '키·토큰은 휴대폰에 보내지 않는다');

    // 바뀌지 않았으면 내용 없이 표식만
    final tag = link.tag;
    final r = await http.get(Uri.parse('${phone.settings.hubUrl}/api/remote/state?since=$tag'),
        headers: {'authorization': 'Bearer ${hub.unifiedKey}'});
    expect(jsonDecode(r.body), {'same': true, 'tag': tag});

    // 채팅: PC 채팅에 들어가고 PC가 처리
    expect((await link.call('send', {'text': '도움말'}))['ok'], true);
    for (var i = 0; i < 50 && hub.busy; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(hub.chat.any((m) => m.role == 'user' && m.content == '도움말'), true);
    await link.poll();
    expect((link.state['chat'] as List).any((m) => m['text'] == '도움말'), true);

    // 지휘판: 메인 AI·AI 배정을 휴대폰에서 바꾸면 PC 설정이 바뀐다
    await link.call('frameMain', {'id': 'gemini'});
    expect(hub.settings.frameMain, 'gemini');
    await link.call('assign', {'auto': false});
    await link.call('assign', {'kind': 'codeEasy', 'to': 'paid'});
    expect(hub.assignFor().auto, false);
    expect(hub.assignFor().targets['codeEasy'], 'paid');
    await link.call('assign', {'kind': 'codeEasy', 'to': 'hacker'});
    expect(hub.assignFor().targets['codeEasy'], 'paid', reason: '엉뚱한 값은 무시');

    // 세션 열기·정해지지 않은 동작은 거절
    await link.call('openSession', {'key': 'claude:abc', 'title': '쓰던 세션'});
    expect(hub.sessionKey, 'claude:abc');
    expect((await link.call('saveKey', {'id': 'x'}))['ok'], false);
    expect((await link.call('stop'))['ok'], true);

    // 키가 틀리면 붙지 않는다
    phone.settings.hubToken = 'wrong';
    link.tag = '';
    await link.poll();
    expect(link.online, false);
  });

  testWidgets('휴대폰 화면: PC와 같은 메뉴, 보낸 말은 PC로', (t) async {
    final calls = <Map>[];
    final state = {
      'tag': 'a',
      'busy': false,
      'current': 'Gemini',
      'frame': {'main': 'gemini', 'companion': '', 'label': 'Gemini', 'connected': {'gemini': true}},
      'chat': [
        {'role': 'assistant', 'text': 'PC에서 온 답', 'via': 'gemini', 'system': false}
      ],
      'projects': [
        {'name': 'demo', 'running': false, 'log': []}
      ],
      'imported': [],
      'session': {'key': '', 'title': ''},
      'assign': {'auto': true, 'targets': {}},
      'local': {'up': true, 'models': ['gemma4:12b']},
      'savings': {'saved': 1234, 'local': 1000, 'free': 234, 'paid': 10, 'ratio': 0.99},
      'rules': {'upper': ['개인정보는 무료 AI로 보내지 않는다'], 'lower': []},
    };
    final client = MockClient((req) async {
      if (req.url.path.endsWith('/call')) {
        calls.add(jsonDecode(req.body) as Map);
        return http.Response(jsonEncode({'ok': true}), 200);
      }
      return http.Response.bytes(utf8.encode(jsonEncode(state)), 200);
    });
    SharedPreferences.setMockInitialValues({});
    late AppState phone;
    await t.runAsync(() async => phone = await AppState.create());
    phone.settings
      ..hubUrl = 'http://127.0.0.1:1'
      ..hubToken = 'k';
    final link = RemoteLink(phone, client: client);
    await t.pumpWidget(MaterialApp(home: RemoteApp(phone, link: link)));
    await t.runAsync(() => link.poll());
    await t.pump();
    expect(find.text('PC에서 온 답'), findsOneWidget);
    expect(find.textContaining('Gemini'), findsWidgets);

    await t.enterText(find.byKey(const Key('remote-chat-input')), '프로젝트 상태 알려줘');
    await t.runAsync(() async {
      await t.tap(find.byIcon(Icons.send));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    expect(calls.last, {'m': 'send', 'a': {'text': '프로젝트 상태 알려줘'}});

    for (final label in ['프로젝트', '지휘판', '토큰', '설정']) {
      await t.tap(find.text(label).last);
      await t.pump();
    }
    await t.tap(find.text('토큰').last);
    await t.pump();
    expect(find.text('1234'), findsOneWidget);
    await t.tap(find.text('지휘판').last);
    await t.pump();
    expect(find.text('gemma4:12b'), findsOneWidget);
    await t.scrollUntilVisible(find.byKey(const Key('remote-rules')), 200);
    await t.tap(find.byKey(const Key('remote-rules')));
    await t.pumpAndSettle();
    expect(find.text('• 개인정보는 무료 AI로 보내지 않는다'), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    link.dispose();
  });
}
