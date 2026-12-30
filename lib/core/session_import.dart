import 'dart:convert';
import 'dart:io';

/// v1.5.6: 이 PC에서 쓰던 유료 AI의 프로젝트·세션 목록을 그대로 가져와 왼쪽 메뉴에 보여 준다.
///
/// - Claude Code: `~/.claude/projects/<폴더>/<세션>.jsonl` (프로젝트 → 세션, 최근 순. 구성 그대로)
/// - Codex(ChatGPT): `~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl` (작업 폴더별로 묶음)
/// - Gemini CLI: `~/.gemini/tmp/<프로젝트>/chats/*.json`, `logs.json`
/// - 웹 대화(claude.ai, ChatGPT)는 약관 때문에 자동으로 긁지 않고, 사용자가 받은 "내보내기" 파일
///   (conversations.json)을 넣을 때만 읽는다.
///
/// 읽기만 한다(파일을 바꾸지 않음). 제목·경로는 이 PC 안에서만 쓰고 무료 AI로 보내지 않는다.
class ImportedSession {
  ImportedSession({required this.id, required this.title, required this.updated, this.file = ''});
  final String id;
  final String title;
  final DateTime updated;
  final String file;

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'updated': updated.toIso8601String(), 'file': file};
  static ImportedSession fromJson(Map<String, dynamic> j) => ImportedSession(
      id: '${j['id']}', title: '${j['title']}', updated: DateTime.tryParse('${j['updated']}') ?? DateTime(2000), file: '${j['file'] ?? ''}');
}

class ImportedProject {
  ImportedProject({required this.source, required this.name, this.path = '', required this.sessions});

  /// claude | codex | gemini | claude-web | chatgpt-web
  final String source;
  final String name;
  final String path;
  final List<ImportedSession> sessions;

  DateTime get updated => sessions.isEmpty ? DateTime(2000) : sessions.first.updated;

  Map<String, dynamic> toJson() => {'source': source, 'name': name, 'path': path, 'sessions': [for (final s in sessions) s.toJson()]};
  static ImportedProject fromJson(Map<String, dynamic> j) => ImportedProject(
        source: '${j['source']}',
        name: '${j['name']}',
        path: '${j['path'] ?? ''}',
        sessions: [for (final s in (j['sessions'] as List? ?? const [])) ImportedSession.fromJson((s as Map).cast<String, dynamic>())],
      );
}

class SessionImport {
  /// 출처 → 화면 이름(브랜드명이라 번역하지 않음).
  static const sourceNames = {
    'claude': 'Claude Code',
    'codex': 'Codex',
    'gemini': 'Gemini',
    'claude-web': 'claude.ai',
    'chatgpt-web': 'ChatGPT',
  };

  /// 왼쪽 메뉴의 출처 순서(Claude 먼저).
  static const order = ['claude', 'codex', 'gemini', 'claude-web', 'chatgpt-web'];

  static const maxSessionsPerProject = 300;
  static const _maxLines = 400;

  static String home() => Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'] ?? '';

  static String _sep(String a, String b) => '$a${Platform.pathSeparator}$b';

  /// 이 PC의 CLI 기록을 모두 읽는다. 없는 출처는 건너뛴다.
  static Future<List<ImportedProject>> scanAll({String? homeDir}) async {
    final h = homeDir ?? home();
    if (h.isEmpty) return [];
    return [
      ...await scanClaude(_sep(h, '.claude')),
      ...await scanCodex(_sep(h, '.codex')),
      ...await scanGemini(_sep(h, '.gemini')),
    ];
  }

  /// 파일 앞부분만 줄 단위로 읽는다(큰 기록도 빠르게).
  static Future<List<String>> _head(File f, {int lines = _maxLines}) async {
    final out = <String>[];
    try {
      final stream = f.openRead().transform(const Utf8Decoder(allowMalformed: true)).transform(const LineSplitter());
      await for (final l in stream) {
        out.add(l);
        if (out.length >= lines) break;
      }
    } catch (_) {}
    return out;
  }

  static Map<String, dynamic>? _json(String line) {
    try {
      final j = jsonDecode(line);
      return j is Map ? j.cast<String, dynamic>() : null;
    } catch (_) {
      return null;
    }
  }

  /// 메시지 내용(문자열 또는 [{type:text,text}] 목록)에서 글자만.
  static String textOf(Object? content) {
    if (content is String) return content;
    if (content is List) {
      return content.map((c) => c is Map ? '${c['text'] ?? ''}' : (c is String ? c : '')).where((s) => s.isNotEmpty).join(' ');
    }
    if (content is Map) return textOf(content['content'] ?? content['text']);
    return '';
  }

  /// 제목으로 쓸 한 줄: 시스템이 붙인 꼬리표(<...>)나 명령 출력은 건너뛴다.
  static String? titleFrom(String text) {
    final t = text.trim();
    if (t.isEmpty || t.startsWith('<') || t.startsWith('Caveat:') || t.startsWith('#')) return null;
    final one = t.split('\n').first.trim();
    return one.length > 80 ? '${one.substring(0, 80)}…' : one;
  }

  static String baseName(String path) {
    final p = path.replaceAll('\\', '/').replaceAll(RegExp(r'/+$'), '');
    final i = p.lastIndexOf('/');
    return i < 0 ? p : p.substring(i + 1);
  }

  static Future<DateTime> _mtime(File f) async {
    try {
      return await f.lastModified();
    } catch (_) {
      return DateTime(2000);
    }
  }

  static List<ImportedProject> _sorted(Iterable<ImportedProject> ps) {
    final list = ps.where((p) => p.sessions.isNotEmpty).toList();
    for (final p in list) {
      p.sessions.sort((a, b) => b.updated.compareTo(a.updated));
      if (p.sessions.length > maxSessionsPerProject) p.sessions.removeRange(maxSessionsPerProject, p.sessions.length);
    }
    list.sort((a, b) => b.updated.compareTo(a.updated));
    return list;
  }

  // ---------------- Claude Code ----------------
  static Future<List<ImportedProject>> scanClaude(String root) async {
    final dir = Directory(_sep(root, 'projects'));
    if (!await dir.exists()) return [];
    final out = <ImportedProject>[];
    // 폴더 하나·파일 하나가 못 읽혀도(권한·잠김·긴 경로) 나머지는 계속 읽는다.
    // 하위 폴더(subagents·tool-results 등)는 세션이 아니라 건너뛴다.
    final pds = <Directory>[];
    try {
      await for (final e in dir.list(followLinks: false)) {
        if (e is Directory) pds.add(e);
      }
    } catch (_) {}
    for (final pd in pds) {
      String cwd = '';
      final sessions = <ImportedSession>[];
      try {
        await for (final f in pd.list(followLinks: false)) {
          if (f is! File || !f.path.endsWith('.jsonl')) continue;
          try {
            final s = await readClaudeSession(f);
            if (s == null) continue;
            if (cwd.isEmpty) cwd = s.$2;
            sessions.add(s.$1);
          } catch (_) {}
        }
      } catch (_) {}
      final name = cwd.isNotEmpty ? baseName(cwd) : _decodeClaudeDir(baseName(pd.path));
      out.add(ImportedProject(source: 'claude', name: name, path: cwd, sessions: sessions));
    }
    return _sorted(out);
  }

  /// `C--PROJECT-royalboss` 같은 폴더 이름에서 마지막 부분만.
  static String _decodeClaudeDir(String d) {
    final parts = d.split('-').where((s) => s.isNotEmpty).toList();
    return parts.isEmpty ? d : parts.last;
  }

  /// (세션, 작업 폴더). 요약 줄이 있으면 그것을 제목으로, 없으면 첫 사용자 말.
  static Future<(ImportedSession, String)?> readClaudeSession(File f) async {
    final lines = await _head(f);
    String? summary, first, cwd, id;
    DateTime? last;
    for (final l in lines) {
      final j = _json(l);
      if (j == null) continue;
      if (j['type'] == 'summary' && summary == null) summary = titleFrom('${j['summary'] ?? ''}');
      cwd ??= j['cwd'] as String?;
      id ??= j['sessionId'] as String?;
      final ts = DateTime.tryParse('${j['timestamp'] ?? ''}');
      if (ts != null) last = ts;
      if (first == null && j['type'] == 'user' && j['isMeta'] != true) {
        final m = j['message'];
        first = titleFrom(textOf(m is Map ? m['content'] : m));
      }
    }
    if (summary == null && first == null && id == null) return null;
    final mt = await _mtime(f);
    final sid = id ?? baseName(f.path).replaceAll('.jsonl', '');
    final updated = mt.isAfter(last ?? DateTime(2000)) ? mt : last!;
    return (ImportedSession(id: sid, title: summary ?? first ?? sid.substring(0, sid.length < 8 ? sid.length : 8), updated: updated, file: f.path), cwd ?? '');
  }

  // ---------------- Codex ----------------
  static Future<List<ImportedProject>> scanCodex(String root) async {
    final dir = Directory(_sep(root, 'sessions'));
    if (!await dir.exists()) return [];
    final byCwd = <String, List<ImportedSession>>{};
    await for (final f in dir.list(recursive: true)) {
      if (f is! File || !f.path.endsWith('.jsonl')) continue;
      final r = await readCodexSession(f);
      if (r == null) continue;
      byCwd.putIfAbsent(r.$2, () => []).add(r.$1);
    }
    return _sorted(byCwd.entries.map((e) => ImportedProject(source: 'codex', name: e.key.isEmpty ? 'Codex' : baseName(e.key), path: e.key, sessions: e.value)));
  }

  static Future<(ImportedSession, String)?> readCodexSession(File f) async {
    final lines = await _head(f);
    String? id, cwd, first;
    for (final l in lines) {
      final j = _json(l);
      if (j == null) continue;
      final p = j['payload'] is Map ? (j['payload'] as Map).cast<String, dynamic>() : j;
      id ??= (p['id'] ?? j['id']) as String?;
      cwd ??= p['cwd'] as String?;
      if (first == null) {
        if (p['type'] == 'message' && p['role'] == 'user') first = titleFrom(textOf(p['content']));
        if (p['type'] == 'user_message') first = titleFrom('${p['message'] ?? ''}');
      }
      if (first != null && cwd != null && id != null) break;
    }
    if (id == null && first == null) return null;
    final sid = id ?? baseName(f.path).replaceAll('.jsonl', '');
    return (ImportedSession(id: sid, title: first ?? baseName(f.path), updated: await _mtime(f), file: f.path), cwd ?? '');
  }

  // ---------------- Gemini CLI ----------------
  static Future<List<ImportedProject>> scanGemini(String root) async {
    final dir = Directory(_sep(root, 'tmp'));
    if (!await dir.exists()) return [];
    final out = <ImportedProject>[];
    await for (final pd in dir.list()) {
      if (pd is! Directory) continue;
      final hash = baseName(pd.path);
      var path = '';
      final rootFile = File(_sep(pd.path, '.project_root'));
      if (await rootFile.exists()) path = (await rootFile.readAsString()).trim();
      final sessions = <String, ImportedSession>{};
      final chats = Directory(_sep(pd.path, 'chats'));
      if (await chats.exists()) {
        await for (final f in chats.list()) {
          if (f is! File || !f.path.endsWith('.json')) continue;
          try {
            final j = jsonDecode(await f.readAsString());
            if (j is! Map) continue;
            final msgs = (j['messages'] as List? ?? const []);
            String? first;
            for (final m in msgs) {
              if (m is Map && m['type'] == 'user') {
                first = titleFrom(textOf(m['content']));
                if (first != null) break;
              }
            }
            final id = '${j['sessionId'] ?? baseName(f.path)}';
            sessions[id] = ImportedSession(
                id: id, title: first ?? id, updated: DateTime.tryParse('${j['lastUpdated'] ?? ''}') ?? await _mtime(f), file: f.path);
          } catch (_) {}
        }
      }
      final logs = File(_sep(pd.path, 'logs.json'));
      if (await logs.exists()) {
        try {
          final j = jsonDecode(await logs.readAsString());
          if (j is List) {
            for (final m in j) {
              if (m is! Map || m['type'] != 'user') continue;
              final id = '${m['sessionId'] ?? ''}';
              if (id.isEmpty) continue;
              final ts = DateTime.tryParse('${m['timestamp'] ?? ''}') ?? DateTime(2000);
              final old = sessions[id];
              if (old == null) {
                sessions[id] = ImportedSession(id: id, title: titleFrom('${m['message'] ?? ''}') ?? id, updated: ts, file: logs.path);
              } else if (ts.isAfter(old.updated)) {
                sessions[id] = ImportedSession(id: id, title: old.title, updated: ts, file: old.file);
              }
            }
          }
        } catch (_) {}
      }
      final name = path.isNotEmpty ? baseName(path) : 'Gemini ${hash.length > 8 ? hash.substring(0, 8) : hash}';
      out.add(ImportedProject(source: 'gemini', name: name, path: path, sessions: sessions.values.toList()));
    }
    return _sorted(out);
  }

  // ---------------- 웹 대화 내보내기 파일 ----------------
  /// claude.ai 또는 ChatGPT의 conversations.json(데이터 내보내기)을 읽는다. 형식을 모르면 빈 목록.
  static List<ImportedProject> parseExport(String json, {Map<String, String> claudeProjects = const {}}) {
    Object? j;
    try {
      j = jsonDecode(json);
    } catch (_) {
      return [];
    }
    if (j is! List || j.isEmpty) return [];
    final sample = j.firstWhere((e) => e is Map, orElse: () => null);
    if (sample is! Map) return [];
    // ChatGPT: {id, title, create_time, update_time(초), mapping}
    if (sample.containsKey('mapping') || sample.containsKey('update_time')) {
      final s = <ImportedSession>[];
      for (final c in j) {
        if (c is! Map) continue;
        final t = c['update_time'] ?? c['create_time'];
        final when = t is num ? DateTime.fromMillisecondsSinceEpoch((t * 1000).round()) : DateTime(2000);
        s.add(ImportedSession(id: '${c['id'] ?? c['conversation_id'] ?? s.length}', title: titleFrom('${c['title'] ?? ''}') ?? '(제목 없음)', updated: when));
      }
      return _sorted([ImportedProject(source: 'chatgpt-web', name: 'ChatGPT', sessions: s)]);
    }
    // claude.ai: {uuid, name, created_at, updated_at, chat_messages, project_uuid?}
    if (sample.containsKey('chat_messages') || sample.containsKey('uuid')) {
      final groups = <String, List<ImportedSession>>{};
      for (final c in j) {
        if (c is! Map) continue;
        String? title = titleFrom('${c['name'] ?? ''}');
        if (title == null) {
          for (final m in (c['chat_messages'] as List? ?? const [])) {
            if (m is Map && m['sender'] == 'human') {
              title = titleFrom(textOf(m['text'] ?? m['content']));
              if (title != null) break;
            }
          }
        }
        final proj = claudeProjects['${c['project_uuid'] ?? ''}'] ?? 'claude.ai';
        groups.putIfAbsent(proj, () => []).add(ImportedSession(
            id: '${c['uuid'] ?? groups.length}', title: title ?? '(제목 없음)', updated: DateTime.tryParse('${c['updated_at'] ?? c['created_at'] ?? ''}') ?? DateTime(2000)));
      }
      return _sorted(groups.entries.map((e) => ImportedProject(source: 'claude-web', name: e.key, sessions: e.value)));
    }
    return [];
  }

  /// claude.ai 내보내기의 projects.json → {uuid: 이름}.
  static Map<String, String> parseClaudeProjects(String json) {
    try {
      final j = jsonDecode(json);
      if (j is! List) return {};
      return {for (final p in j) if (p is Map && p['uuid'] != null) '${p['uuid']}': '${p['name'] ?? p['uuid']}'};
    } catch (_) {
      return {};
    }
  }

  /// 출처 순서대로 묶는다(왼쪽 메뉴용).
  static Map<String, List<ImportedProject>> bySource(List<ImportedProject> all) {
    final m = <String, List<ImportedProject>>{};
    for (final s in order) {
      final l = all.where((p) => p.source == s).toList();
      if (l.isNotEmpty) m[s] = l;
    }
    return m;
  }

  static String encode(List<ImportedProject> ps) => jsonEncode([for (final p in ps) p.toJson()]);
  static List<ImportedProject> decode(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      return [for (final p in jsonDecode(raw) as List) ImportedProject.fromJson((p as Map).cast<String, dynamic>())];
    } catch (_) {
      return [];
    }
  }
}
