import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:royalboss/hub/cli.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  final a = await AppState.create();
  a.catalog.providers.clear(); // 자가진단의 AI 호출이 네트워크를 타지 않게(휴리스틱 경로)
  return a;
}

Project proj() => Project('shop', '/tmp/shop', order: ['claude', 'gemini', 'codex']);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('작업 자가복구 (무한루프·반복실패 → 진단·수정·재개, 완전 자율)', () {
    test('반복 실패하면 접근을 바꿔 자동 재시도하고, 성공하면 이어서 끝낸다', () async {
      final a = await fresh();
      var calls = 0;
      a.projectRunner = (p, prompt) async* {
        calls++;
        if (calls <= 2) {
          yield JobEvent('시도 중');
          yield JobEvent('오류: 실패', kind: 'error');
        } else {
          yield JobEvent('진행');
          yield JobEvent('완료', kind: 'done');
        }
      };
      final events = <JobEvent>[];
      await a.runProject(proj(), '결제 버그 고쳐줘', sink: events.add);
      expect(calls, 3, reason: '2번 실패 후 3번째에 성공 — 중간에 멈추지 않음');
      expect(events.any((e) => e.kind == 'done'), isTrue);
      expect(events.any((e) => e.kind == 'info' && e.text.contains('자동 재시도')), isTrue);
    });

    test('같은 출력이 계속 반복되면(무한루프) 중단하고 접근을 바꿔 재개한다', () async {
      final a = await fresh();
      a.settings.loopRepeatLimit = 6;
      var calls = 0;
      a.projectRunner = (p, prompt) async* {
        calls++;
        if (calls == 1) {
          for (var i = 0; i < 10; i++) {
            yield JobEvent('같은 말 반복'); // 진척 없는 루프
          }
        } else {
          yield JobEvent('완료', kind: 'done');
        }
      };
      final events = <JobEvent>[];
      await a.runProject(proj(), '테스트 추가해줘', sink: events.add);
      expect(calls, 2, reason: '루프 감지 후 재시도 → 성공');
      expect(events.any((e) => e.text.contains('무한루프')), isTrue);
    });

    test('복구 상한을 넘기면 묻지 않고 멈춘 뒤 원인을 사후 보고한다', () async {
      final a = await fresh();
      a.settings.autoFixAttempts = 2;
      var calls = 0;
      a.projectRunner = (p, prompt) async* {
        calls++;
        yield JobEvent('오류: 계속 실패', kind: 'error');
      };
      final events = <JobEvent>[];
      await a.runProject(proj(), '배포해줘', sink: events.add);
      expect(calls, 3, reason: '최초 1 + 재시도 2 = 3회 후 포기');
      expect(events.any((e) => e.kind == 'error' && e.text.contains('중단')), isTrue);
      expect(a.router.auditLog.any((m) => m['action'] == 'auto_recover_gaveup'), isTrue);
    });

    test('사용자가 직접 멈춘 것은 자동 재시도하지 않는다', () async {
      final a = await fresh();
      var calls = 0;
      a.projectRunner = (p, prompt) async* {
        calls++;
        yield JobEvent('사용자가 작업을 멈췄습니다', kind: 'error');
      };
      await a.runProject(proj(), '그만', sink: (_) {});
      expect(calls, 1, reason: '의도된 중단은 복구 대상 아님');
    });

    test('다른 언어에서도 사용자가 멈춘 것·보안 중단은 재시도하지 않는다', () async {
      for (final lang in ['en', 'ja', 'zh', 'de']) {
        for (final ko in ['사용자가 작업을 멈췄습니다', '보안: 디버거가 감지되어 실행을 멈췄습니다.']) {
          final a = await fresh();
          a.settings.lang = lang;
          T.lang = lang;
          addTearDown(() => T.lang = 'ko');
          var calls = 0;
          a.projectRunner = (p, prompt) async* {
            calls++;
            yield JobEvent(T.s(ko), kind: 'error'); // 실제 실행기가 내는 그 언어 문구
          };
          await a.runProject(proj(), 'stop', sink: (_) {});
          expect(calls, 1, reason: '$lang / $ko');
          expect(T.s(ko), isNot(ko), reason: '$lang 번역이 있어야 한다');
        }
      }
    });

    test('자가복구를 끄면 재시도하지 않는다', () async {
      final a = await fresh();
      a.settings.autoRecover = false;
      var calls = 0;
      a.projectRunner = (p, prompt) async* {
        calls++;
        yield JobEvent('오류: 실패', kind: 'error');
      };
      await a.runProject(proj(), '빌드', sink: (_) {});
      expect(calls, 1);
    });
  });

  group('프로젝트 가져오기 → 거꾸로 명령 (Claude Code 등)', () {
    test('경로로 프로젝트를 연결하고 @이름으로 명령을 보낸다', () async {
      final a = await fresh();
      final p = a.addProject('/tmp/myshop');
      expect(a.projects.map((x) => x.name), contains('myshop'));
      String? gotPrompt;
      a.projectRunner = (proj, prompt) async* {
        gotPrompt = prompt;
        yield JobEvent('했음');
        yield JobEvent('완료', kind: 'done');
      };
      await a.send('@myshop 로그인 버그 고쳐줘');
      expect(gotPrompt, '로그인 버그 고쳐줘', reason: '가져온 프로젝트에 거꾸로 명령이 전달됨');
      expect(p.order.isNotEmpty, isTrue, reason: '전환할 AI 순서가 있음');
    });
  });
}
