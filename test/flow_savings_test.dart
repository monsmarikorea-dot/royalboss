import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/flow.dart';
import 'package:royalboss/core/project_templates.dart';
import 'package:royalboss/core/router.dart';
import 'package:royalboss/core/savings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 12, 30, 15);
  bool paid(String id) => id == 'claude' || id == 'cli-claude';

  group('아낀 토큰(추정)', () {
    test('로컬·무료·유료를 나누고 이번 달만, 실패·0토큰은 뺀다', () {
      final recs = [
        RequestRecord(now, 'local-ollama', 'gemma4:12b', true, 1, 1000),
        RequestRecord(now, 'groq', 'x', true, 1, 2000),
        RequestRecord(now, 'claude', 'x', true, 1, 1000),
        RequestRecord(now, 'groq', 'x', false, 1, 9000),
        RequestRecord(DateTime(2026, 11, 30), 'groq', 'x', true, 1, 9000),
      ];
      final r = Savings.compute(recs, paid, now: now, summarySaved: 500);
      expect(r.localTokens, 1000);
      expect(r.freeTokens, 2000);
      expect(r.paidTokens, 1000);
      expect(r.saved, 3500);
      expect(r.ratio, closeTo(0.75, 0.001));
      expect(Savings.compute(const [], paid, now: now).ratio, 0);
    });

    test('요약 절약 누적은 달이 바뀌면 0부터', () {
      var raw = Savings.addMonthly(null, now, 300);
      raw = Savings.addMonthly(raw, now, 200);
      expect(Savings.readMonthly(raw, now), 500);
      expect(Savings.readMonthly(raw, DateTime(2027, 1, 2)), 0);
      expect(Savings.addMonthly(raw, now, -50), '2026-12:500', reason: '음수는 더하지 않음');
      expect(Savings.short(12345), '12.3K');
      expect(Savings.short(1234567), '1.2M');
      expect(Savings.short(999), '999');
    });

    test('앱: 메이저 3사는 유료, 로컬은 로컬', () async {
      SharedPreferences.setMockInitialValues({});
      final a = await AppState.create();
      expect(a.isPaidProvider('cli-claude'), isTrue);
      expect(a.isPaidProvider('chatgpt'), isTrue);
      expect(a.isPaidProvider('local-ollama'), isFalse);
      a.router.records.add(RequestRecord(DateTime.now(), 'local-ollama', 'm', true, 1, 400));
      expect(a.savings().localTokens, 400);
    });
  });

  group('작업 흐름판', () {
    test('단계 5개, 실패·완료 판단, 저장·복원, 50개 상한', () {
      final b = FlowBoard();
      final f = b.start('P', '할 일')
        ..set('classify', FlowState.done)
        ..set('assign', FlowState.done, '무료')
        ..set('run', FlowState.done)
        ..set('check', FlowState.done)
        ..set('review', FlowState.skipped);
      expect(TaskFlow.steps, ['classify', 'assign', 'run', 'check', 'review']);
      expect(f.finished, isTrue);
      expect(f.failed, isFalse);
      final g = TaskFlow.fromJson(f.toJson());
      expect(g.state['review'], FlowState.skipped);
      expect(g.note['assign'], '무료');
      f.set('check', FlowState.failed);
      expect(f.failed, isTrue);
      for (var i = 0; i < 60; i++) {
        b.start('P', '$i');
      }
      expect(b.items.length, FlowBoard.max);
      expect(FlowBoard.stepOfCheck('judge'), 'review');
      expect(FlowBoard.stepOfCheck('test'), 'check');
    });
  });

  group('프로젝트 틀', () {
    test('없는 파일만 만들고 있는 파일은 그대로', () {
      final d = Directory.systemTemp.createTempSync('rbtpl');
      addTearDown(() => d.deleteSync(recursive: true));
      File('${d.path}/CLAUDE.md').writeAsStringSync('내 규칙');
      final made = ProjectTemplates.ensure(d.path, 'game');
      expect(made, containsAll(['GDD.md', 'TASKS.md', 'DECISIONS.md', 'BUGS.md', 'CHANGELOG.md']));
      expect(made, isNot(contains('CLAUDE.md')));
      expect(File('${d.path}/CLAUDE.md').readAsStringSync(), '내 규칙');
      expect(ProjectTemplates.ensure(d.path, 'game'), isEmpty, reason: '두 번째는 아무것도 안 만듦');
      expect(ProjectTemplates.ensure('${d.path}/없는폴더', 'x'), isEmpty);
    });
  });
}
