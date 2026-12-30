/// v1.5.4 프로젝트 틀 자동 생성: 프로젝트를 열면 없는 문서만 만든다(있는 파일은 절대 덮어쓰지 않음).
/// 내용은 짧은 틀만(토큰 0). 이후 작업 결과·결정은 이 파일에 쌓아 다음 작업 요약에 쓴다.
library;

import 'dart:io';

class ProjectTemplates {
  static Map<String, String> files(String name) => {
        'GDD.md': '# $name — 기획서(GDD)\n\n## 목표\n\n## 핵심 기능\n\n## 화면·흐름\n\n## 범위 밖\n',
        'TASKS.md': '# 할 일\n\n| 상태 | 할 일 | 맡은 AI | 메모 |\n|---|---|---|---|\n',
        'DECISIONS.md': '# 결정 기록\n\n원문 그대로 적습니다(요약하지 않음).\n\n| 날짜 | 결정 | 이유 |\n|---|---|---|\n',
        'BUGS.md': '# 버그\n\n| 날짜 | 증상 | 재현 | 상태 |\n|---|---|---|---|\n',
        'CHANGELOG.md': '# 바뀐 내용\n\n## 아직 배포 안 함\n',
        'CLAUDE.md': '# $name\n\n- 작업 전 DECISIONS.md의 결정을 지킨다.\n- 할 일은 TASKS.md, 버그는 BUGS.md, 바뀐 내용은 CHANGELOG.md에 남긴다.\n- 비밀값(키·비밀번호)은 저장소에 넣지 않는다.\n',
      };

  /// 그 폴더에 아직 없는 틀 파일 이름(만들기 전에 사용자에게 보여 주기용).
  static List<String> missing(String path, String name) {
    final dir = Directory(path);
    if (!dir.existsSync()) return const [];
    return [
      for (final k in files(name).keys)
        if (!File('${dir.path}${Platform.pathSeparator}$k').existsSync()) k
    ];
  }

  /// 없는 파일만 만들고, 만든 파일 이름을 돌려준다. 폴더가 없거나 쓰기 실패면 빈 목록.
  static List<String> ensure(String path, String name) {
    final dir = Directory(path);
    if (!dir.existsSync()) return const [];
    final made = <String>[];
    for (final e in files(name).entries) {
      final f = File('${dir.path}${Platform.pathSeparator}${e.key}');
      if (f.existsSync()) continue;
      try {
        f.writeAsStringSync(e.value);
        made.add(e.key);
      } catch (_) {}
    }
    return made;
  }
}
