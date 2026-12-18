import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/themes.dart';

/// 디자인 시스템 회귀 방지: 20개 테마가 모두 실제로 렌더되는지(런타임 오류 없이) 확인.
/// buildTheme 가 쓰는 컴포넌트 테마(Navigation/Chip/Input/Button 등)가 흔한 위젯과
/// 충돌 없이 그려지는지 매 빌드마다 검증한다.
void main() {
  testWidgets('20개 테마 개수·밝기 구성이 유지된다', (t) async {
    expect(themes.length, 20, reason: '테스트·clamp(0,19)·"1~20" 안내가 20개를 전제로 함');
    expect(themes.where((x) => x.dark).length, 10);
    expect(themes.where((x) => !x.dark).length, 10);
    expect(themes.first.name, 'Royal', reason: '기본(0번)은 시그니처 테마');
  });

  testWidgets('모든 테마가 흔한 위젯과 함께 오류 없이 렌더된다', (t) async {
    for (var i = 0; i < themes.length; i++) {
      await t.pumpWidget(MaterialApp(
        theme: buildTheme(i, 1.0),
        home: Scaffold(
          appBar: AppBar(title: const Text('ROYALBOSS')),
          body: Column(children: const [
            Card(child: ListTile(title: Text('card'))),
            Chip(label: Text('chip')),
            Padding(padding: EdgeInsets.all(8), child: TextField()),
          ]),
          floatingActionButton: FilledButton(onPressed: null, child: const Text('go')),
          bottomNavigationBar: NavigationBar(destinations: const [
            NavigationDestination(icon: Icon(Icons.chat), label: 'a'),
            NavigationDestination(icon: Icon(Icons.key), label: 'b'),
          ]),
        ),
      ));
      // pumpWidget 이 예외를 던지면 테스트가 바로 실패하므로, 여기 도달 = 렌더 성공.
      expect(find.text('ROYALBOSS'), findsOneWidget, reason: '테마 $i (${themes[i].name}) 렌더 실패');
    }
  });

  testWidgets('글자 크기 배율을 적용해도 렌더된다', (t) async {
    for (final scale in [0.85, 1.0, 1.45]) {
      await t.pumpWidget(MaterialApp(theme: buildTheme(0, scale), home: const Scaffold(body: Text('x'))));
      expect(find.text('x'), findsOneWidget);
    }
  });
}
