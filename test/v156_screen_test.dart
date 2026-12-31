import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/ai_board.dart';
import 'package:royalboss/core/roles.dart';
import 'package:royalboss/core/session_import.dart';

/// v1.5.6: 쓰던 프로젝트·세션 가져오기, 상단 AI 지휘판, 세션별 AI 배정.
void main() {
  late Directory home;
  setUp(() async => home = await Directory.systemTemp.createTemp('rb156'));
  tearDown(() async => home.delete(recursive: true));

  File put(String rel, String body) {
    final f = File('${home.path}/$rel'.replaceAll('/', Platform.pathSeparator));
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(body);
    return f;
  }

  String jl(List<Map<String, dynamic>> rows) => rows.map(jsonEncode).join('\n');

  test('Claude Code: 프로젝트 → 세션 구성 그대로, 제목은 요약 줄 또는 첫 사용자 말, 최근 순', () async {
    put('.claude/projects/C--PROJECT-royalboss/a1.jsonl', jl([
      {'type': 'summary', 'summary': '로얄보스 화면 맞추기'},
      {'type': 'user', 'sessionId': 'a1', 'cwd': r'D:\PROJECT\royalboss', 'timestamp': '2026-12-30T07:00:00Z', 'message': {'role': 'user', 'content': '안녕'}},
    ]));
    put('.claude/projects/C--PROJECT-royalboss/b2.jsonl', jl([
      {'type': 'user', 'sessionId': 'b2', 'cwd': r'D:\PROJECT\royalboss', 'timestamp': '2026-12-29T01:00:00Z', 'isMeta': true, 'message': {'content': '<command-name>/init</command-name>'}},
      {'type': 'user', 'sessionId': 'b2', 'cwd': r'D:\PROJECT\royalboss', 'timestamp': '2026-12-29T01:00:01Z', 'message': {'content': [{'type': 'text', 'text': '설치 프로그램 만들어줘\n자세히'}]}},
    ]));
    put('.claude/projects/C--PROJECT-game/c3.jsonl', jl([
      {'type': 'user', 'sessionId': 'c3', 'cwd': '/home/u/game', 'message': {'content': '<system-reminder>x</system-reminder>'}},
      {'type': 'user', 'sessionId': 'c3', 'cwd': '/home/u/game', 'message': {'content': '전투 시스템'}},
    ]));
    put('.claude/projects/C--PROJECT-game/broken.jsonl', 'not json\n{');
    final ps = await SessionImport.scanClaude('${home.path}${Platform.pathSeparator}.claude');
    expect(ps.map((p) => p.name).toSet(), {'royalboss', 'game'});
    final rb = ps.firstWhere((p) => p.name == 'royalboss');
    expect(rb.sessions.map((s) => s.title).toSet(), {'로얄보스 화면 맞추기', '설치 프로그램 만들어줘'});
    expect(rb.path, r'D:\PROJECT\royalboss');
    expect(ps.firstWhere((p) => p.name == 'game').sessions.single.title, '전투 시스템', reason: '시스템 꼬리표는 제목으로 쓰지 않는다');
  });

  test('Codex: 작업 폴더별로 묶고 환경 꼬리표는 건너뛴다', () async {
    put('.codex/sessions/2026/12/30/rollout-1.jsonl', jl([
      {'type': 'session_meta', 'payload': {'id': 's1', 'cwd': '/w/royalboss'}},
      {'type': 'response_item', 'payload': {'type': 'message', 'role': 'user', 'content': [{'type': 'input_text', 'text': '<environment_context>..'}]}},
      {'type': 'response_item', 'payload': {'type': 'message', 'role': 'user', 'content': [{'type': 'input_text', 'text': '검수해 줘'}]}},
    ]));
    put('.codex/sessions/2026/12/29/rollout-2.jsonl', jl([
      {'type': 'session_meta', 'payload': {'id': 's2', 'cwd': '/w/royalboss'}},
      {'type': 'event_msg', 'payload': {'type': 'user_message', 'message': '테스트 돌려'}},
    ]));
    final ps = await SessionImport.scanCodex('${home.path}${Platform.pathSeparator}.codex');
    expect(ps.single.name, 'royalboss');
    expect(ps.single.sessions.map((s) => s.title).toSet(), {'검수해 줘', '테스트 돌려'});
  });

  test('Gemini CLI: chats 폴더와 logs.json을 합치고, 프로젝트 경로가 있으면 이름으로', () async {
    put('.gemini/tmp/abcdef123456/.project_root', '/w/music');
    put('.gemini/tmp/abcdef123456/chats/session-1.json',
        jsonEncode({'sessionId': 'g1', 'lastUpdated': '2026-12-30T00:00:00Z', 'messages': [{'type': 'user', 'content': '가사 정리'}]}));
    put('.gemini/tmp/abcdef123456/logs.json', jsonEncode([
      {'sessionId': 'g2', 'type': 'user', 'message': '리서치', 'timestamp': '2026-12-28T00:00:00Z'},
    ]));
    final ps = await SessionImport.scanGemini('${home.path}${Platform.pathSeparator}.gemini');
    expect(ps.single.name, 'music');
    expect(ps.single.sessions.first.title, '가사 정리', reason: '최근 순');
    expect(ps.single.sessions.length, 2);
  });

  test('scanAll: 기록이 없는 출처는 건너뛰고, 빈 홈에서도 오류 없이 빈 목록', () async {
    expect(await SessionImport.scanAll(homeDir: home.path), isEmpty);
  });

  test('웹 내보내기: claude.ai(프로젝트 이름 연결)와 ChatGPT conversations.json', () {
    final claude = jsonEncode([
      {'uuid': 'u1', 'name': '', 'updated_at': '2026-12-01T00:00:00Z', 'project_uuid': 'p1', 'chat_messages': [{'sender': 'human', 'text': '첫 질문'}]},
      {'uuid': 'u2', 'name': '이름 있음', 'updated_at': '2026-12-02T00:00:00Z'},
    ]);
    final ps = SessionImport.parseExport(claude, claudeProjects: SessionImport.parseClaudeProjects(jsonEncode([{'uuid': 'p1', 'name': 'ROYALGAME'}])));
    expect(ps.map((p) => p.name).toSet(), {'ROYALGAME', 'claude.ai'});
    expect(ps.firstWhere((p) => p.name == 'ROYALGAME').sessions.single.title, '첫 질문');
    final gpt = SessionImport.parseExport(jsonEncode([{'id': 'c1', 'title': '회의 정리', 'update_time': 1798600000.5, 'mapping': {}}]));
    expect(gpt.single.source, 'chatgpt-web');
    expect(gpt.single.sessions.single.title, '회의 정리');
    expect(SessionImport.parseExport('{"x":1}'), isEmpty);
    expect(SessionImport.parseExport('깨진'), isEmpty);
  });

  test('저장·불러오기 왕복, 출처 순서는 Claude 먼저', () {
    final ps = [
      ImportedProject(source: 'gemini', name: 'g', sessions: [ImportedSession(id: '1', title: 't', updated: DateTime(2026))]),
      ImportedProject(source: 'claude', name: 'c', sessions: [ImportedSession(id: '2', title: 't', updated: DateTime(2026))]),
    ];
    final back = SessionImport.decode(SessionImport.encode(ps));
    expect(SessionImport.bySource(back).keys.toList(), ['claude', 'gemini']);
    expect(SessionImport.decode('깨짐'), isEmpty);
  });

  test('지휘판: 로컬 AI가 맨 위, 하위 규칙은 유료 3사에만, 방금 일한 AI에 불', () {
    final n = AiBoard.build(const BoardInput(
      localMain: 'gemma4:12b',
      localSecond: 'qwen3.5:4b',
      localUp: true,
      cli: {'claude': (true, true), 'codex': (true, false), 'gemini': (false, false)},
      freeLlmApi: true,
      upperRules: 3,
      lowerRules: 2,
      lastRole: TaskRole.code,
      lastProvider: 'cli-claude',
    ));
    expect(n.first.id, 'openclaw', reason: 'v1.5.8: 로컬 모델 줄 맨 위는 OpenClaw');
    expect(AiBoard.commander(n).id, 'local', reason: 'OpenClaw를 고르기 전엔 로컬 AI가 총괄');
    expect(n.where((x) => x.tier == BoardTier.top).length, 3);
    expect(n.firstWhere((x) => x.id == 'claude').rules, 5);
    expect(n.firstWhere((x) => x.id == 'freellmapi').rules, 3);
    expect(n.firstWhere((x) => x.id == 'claude').active, isTrue);
    expect(n.firstWhere((x) => x.id == 'codex').state, NodeState.idle);
    expect(n.firstWhere((x) => x.id == 'gemini').state, NodeState.off);
    expect(AiBoard.summary(n), contains('Claude Code'));
    final none = AiBoard.build(const BoardInput());
    expect(none.firstWhere((x) => x.id == 'local').state, NodeState.off, reason: '로컬 AI 설치 전');
  });

  test('세션 AI 배정: 자동은 분류 그대로(기획만 고른 곳), 수동은 고른 곳, 위험한 일은 절대 내리지 않음', () {
    const easyCode = TaskPlan(TaskRole.code, 1);
    final auto = SessionAssign();
    expect(auto.apply(easyCode, '버튼 색 고쳐').role, TaskRole.code, reason: '자동이면 분류 그대로');
    expect(auto.apply(const TaskPlan(TaskRole.free, 1), '새 게임 기획 정리').role, TaskRole.code, reason: '기획 기본은 유료');
    final manual = SessionAssign(auto: false, targets: {'codeEasy': 'local', 'image': 'paid', 'research': 'local'});
    expect(manual.apply(easyCode, '버튼 색 고쳐').role, TaskRole.local);
    expect(manual.apply(const TaskPlan(TaskRole.free, 1), '로고 이미지 만들어').role, TaskRole.code);
    expect(manual.apply(const TaskPlan(TaskRole.free, 1), '경쟁사 조사').role, TaskRole.local);
    const risky = TaskPlan(TaskRole.code, 3, risky: true);
    final down = SessionAssign(auto: false, targets: {for (final k in SessionAssign.kinds) k: 'free'});
    expect(down.apply(risky, '운영 서버 배포').role, TaskRole.code);
    final back = SessionAssign.decode(manual.encode());
    expect(back.auto, isFalse);
    expect(back.targets['codeEasy'], 'local');
    expect(SessionAssign.decode('x').auto, isTrue);
  });
}
