/// v1.5.4 작업 흐름판: 할 일마다 "분류 → 배정 → 처리 → 검사 → 검수" 단계를 한 화면에.
library;

enum FlowState { waiting, active, done, failed, skipped }

class TaskFlow {
  TaskFlow(this.id, this.project, this.task, {DateTime? at}) : at = at ?? DateTime.now();

  static const steps = ['classify', 'assign', 'run', 'check', 'review'];

  final String id, project, task;
  final DateTime at;
  final Map<String, FlowState> state = {for (final s in steps) s: FlowState.waiting};
  final Map<String, String> note = {};

  void set(String step, FlowState s, [String? n]) {
    state[step] = s;
    if (n != null) note[step] = n;
  }

  bool get finished => state.values.every((s) => s == FlowState.done || s == FlowState.skipped) || failed;
  bool get failed => state.values.contains(FlowState.failed);

  Map<String, dynamic> toJson() => {
        'id': id, 'project': project, 'task': task, 'at': at.toIso8601String(),
        'state': {for (final e in state.entries) e.key: e.value.name}, 'note': note,
      };

  static TaskFlow fromJson(Map j) {
    final f = TaskFlow('${j['id']}', '${j['project']}', '${j['task']}', at: DateTime.tryParse('${j['at']}'));
    final st = j['state'] as Map? ?? const {};
    for (final s in steps) {
      final v = FlowState.values.where((x) => x.name == st[s]).firstOrNull;
      if (v != null) f.state[s] = v;
    }
    (j['note'] as Map? ?? const {}).forEach((k, v) => f.note['$k'] = '$v');
    return f;
  }
}

/// 흐름판 목록: 최근 [max]개만 메모리에 둔다(누수 방지).
class FlowBoard {
  static const max = 50;
  final List<TaskFlow> items = [];

  TaskFlow start(String project, String task) {
    final f = TaskFlow('f${DateTime.now().microsecondsSinceEpoch}', project, task.length > 200 ? task.substring(0, 200) : task);
    items.add(f);
    if (items.length > max) items.removeRange(0, items.length - max);
    return f;
  }

  /// 검사 단계 이름(verify.dart) → 흐름판 단계. 다른 계열 AI 판정(judge)은 검수, 나머지는 검사.
  static String stepOfCheck(String stage) => stage == 'judge' ? 'review' : 'check';
}
