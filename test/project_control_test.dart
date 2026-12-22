import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/hub/cli.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  final a = await AppState.create();
  a.catalog.providers.clear();
  return a;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('앱이 Claude 제어 (리버스 커맨드: import/command/stop/status)', () {
    test('import → 프로젝트 등록, 중복 import는 같은 프로젝트', () async {
      final a = await fresh();
      final r1 = await a.controlProject('import', path: '/tmp/shop/');
      expect(r1['ok'], isTrue);
      expect(a.projects.length, 1);
      final r2 = await a.controlProject('import', path: '/tmp/shop');
      expect(r2['ok'], isTrue);
      expect(a.projects.length, 1, reason: '경로 정규화·중복 제거');
    });

    test('command → 주입된 러너로 실행되고 상태에 반영', () async {
      final a = await fresh();
      await a.controlProject('import', path: '/tmp/shop');
      final ran = <String>[];
      a.projectRunner = (p, prompt) async* {
        ran.add(prompt);
        yield JobEvent('진행');
        yield JobEvent('완료', kind: 'done');
      };
      final r = await a.controlProject('command', name: 'shop', prompt: '결제 버그 고쳐줘');
      expect(r['ok'], isTrue);
      expect(ran.single, '결제 버그 고쳐줘');
      final st = await a.controlProject('status', name: 'shop');
      expect((st['project'] as Map)['logLines'], greaterThan(0));
      expect((st['project'] as Map)['lastKind'], 'done');
    });

    test('없는 프로젝트에 명령하면 오류', () async {
      final a = await fresh();
      final r = await a.controlProject('command', name: '없음', prompt: '해줘');
      expect(r['ok'], isFalse);
      expect(r['error'], contains('찾을 수 없'));
    });

    test('빈 프롬프트 거절', () async {
      final a = await fresh();
      await a.controlProject('import', path: '/tmp/shop');
      final r = await a.controlProject('command', name: 'shop', prompt: '  ');
      expect(r['ok'], isFalse);
    });

    test('stop → 중지 개수 반환, list/status 요약', () async {
      final a = await fresh();
      await a.controlProject('import', path: '/tmp/a');
      await a.controlProject('import', path: '/tmp/b');
      final list = await a.controlProject('list');
      expect((list['projects'] as List).length, 2);
      final stop = await a.controlProject('stop');
      expect(stop['ok'], isTrue);
      expect(stop['stopped'], isA<int>());
    });

    test('remove → 목록에서 제거', () async {
      final a = await fresh();
      await a.controlProject('import', path: '/tmp/a');
      final r = await a.controlProject('remove', name: 'a');
      expect(r['ok'], isTrue);
      expect(a.projects, isEmpty);
    });

    test('모르는 동작 거절', () async {
      final a = await fresh();
      final r = await a.controlProject('날아라');
      expect(r['ok'], isFalse);
    });

    test('원격 명령 project로도 같은 표면 호출', () async {
      final a = await fresh();
      final out = await a.remoteCommandForTest('project', {'action': 'import', 'path': '/tmp/z'});
      expect(out, contains('"ok":true'));
      expect(a.projects.single.name, 'z');
    });
  });
}
