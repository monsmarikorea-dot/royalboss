import 'dart:async';
import 'dart:convert';

import '../core/ai_board.dart';
import '../core/frame.dart';
import '../core/i18n.dart';
import '../core/session_import.dart';
import '../core/updates.dart' show appVersion;
import 'app_state.dart';

/// 휴대폰 리모트(v1.5.7): 휴대폰 앱은 PC 설치판을 조종하는 가벼운 리모컨이다.
/// 휴대폰은 자기 AI·키·로컬 AI를 쓰지 않고, PC의 상태를 받아 보여 주며 조작은 모두 PC에서 실행한다.
///  - GET  /api/remote/state?since=TAG  → PC 상태(바뀌지 않았으면 {same:true})
///  - POST /api/remote/call {m, a}         → 정해진 PC 기능만 실행
extension RemoteApi on AppState {
  /// 휴대폰에 보여 줄 PC 상태. 키·토큰 같은 비밀은 넣지 않는다.
  Map<String, dynamic> remoteState() {
    final s = savings();
    final shownChat = chat.length > 80 ? chat.sublist(chat.length - 80) : chat;
    return {
      'version': appVersion,
      'busy': busy,
      'locked': locked,
      'notice': notice,
      'current': router.current?.name,
      'lastRole': router.lastPlan?.role.name,
      'frame': {
        'main': settings.frameMain,
        'companion': settings.frameCompanion,
        'label': frame.label,
        'connected': {for (final id in AiFrame.names.keys) id: frameConnected(id)},
      },
      'local': {'up': localUp, 'models': localInstalled},
      'cli': {for (final e in cli.installed.entries) e.key: e.value},
      'running': cli.running,
      'chat': [for (final m in shownChat) {'role': m.role, 'text': m.content, 'via': m.via, 'system': m.system}],
      'projects': [
        for (final p in projects)
          {
            ...(Map.of(projectStatus(p))..remove('path')), // 폴더 경로는 휴대폰에 필요 없어 보내지 않는다
            'log': [for (final e in (jobLog[p.name] ?? const []).reversed.take(40).toList().reversed) {'text': e.text, 'kind': e.kind}],
          }
      ],
      'imported': [
        for (final p in imported.take(30))
          {
            'source': p.source,
            'sourceName': SessionImport.sourceNames[p.source] ?? p.source,
            'name': p.name,
            'sessions': [for (final x in p.sessions.take(15)) {'key': '${p.source}:${x.id}', 'title': x.title}],
          }
      ],
      'session': {'key': sessionKey, 'title': sessionTitle},
      'assign': {'auto': assignFor().auto, 'targets': assignFor().targets},
      'savings': {'saved': s.saved, 'local': s.localTokens, 'free': s.freeTokens, 'paid': s.paidTokens, 'ratio': s.ratio},
      'rules': {'upper': settings.rulesUpper, 'lower': settings.rulesLower},
    };
  }

  /// 상태의 짧은 표식(바뀌었는지 비교용).
  static String tagOf(Map<String, dynamic> state) => jsonEncode(state).hashCode.toRadixString(36);

  /// 휴대폰이 부른 PC 기능을 실행한다. 정해 둔 것만 되고, 나머지는 거절한다.
  Future<Map<String, dynamic>> remoteCall(String m, Map<String, dynamic> a) async {
    String str(String k) => '${a[k] ?? ''}'.trim();
    switch (m) {
      case 'send': // 채팅: PC 채팅에 그대로 넣는다(명령·AI 답 모두 PC에서)
        if (str('text').isEmpty) return {'ok': false};
        if (busy) return {'ok': false, 'error': T.s('PC가 앞의 일을 처리하는 중입니다')};
        unawaited(send(str('text')));
        return {'ok': true};
      case 'clearChat':
        clearChat();
        return {'ok': true};
      case 'run':
      case 'stop':
        final r = await controlProject(m == 'run' ? 'command' : 'stop', name: str('project'), prompt: str('prompt'))
            .timeout(const Duration(seconds: 2), onTimeout: () => {'ok': true, 'action': 'command'});
        return r;
      case 'openSession':
        openSession(str('key'), str('title'));
        return {'ok': true};
      case 'frameMain':
        await selectFrameMain(str('id'));
        return {'ok': true};
      case 'frameCompanion':
        await selectFrameCompanion(str('id'));
        return {'ok': true};
      case 'connect':
        unawaited(connectFrame(str('id')));
        return {'ok': true};
      case 'assign':
        final cur = assignFor();
        final t = {...cur.targets};
        final kind = str('kind'), to = str('to');
        if (SessionAssign.kinds.contains(kind) && SessionAssign.choices.contains(to)) t[kind] = to;
        await setAssign(SessionAssign(auto: a['auto'] is bool ? a['auto'] as bool : cur.auto, targets: t));
        return {'ok': true};
      case 'refreshImported':
        unawaited(refreshImported());
        return {'ok': true};
    }
    return {'ok': false, 'error': T.s('모르는 동작: {0}', [m])};
  }
}
