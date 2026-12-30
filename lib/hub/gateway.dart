import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../core/discovery.dart';
import '../core/models.dart';
import '../core/router.dart';
import 'cli.dart';
import '../core/i18n.dart';

/// 허브의 로컬 API 서버.
/// - OpenAI 호환 /v1 (chat, completions, responses, models, embeddings, images, audio, usage)
/// - Anthropic 호환 /v1/messages (Claude Code·Anthropic SDK용)
/// - MCP 서버 /mcp (ChatGPT 등 MCP 클라이언트용)
/// - 휴대폰 원격 제어 /api/remote
class Gateway {
  Gateway(this.router, this.cli, this.projects, this.unifiedKey, {this.updateInfo});
  final LlmRouter router;
  final CliManager cli;
  final List<Project> Function() projects;
  final String Function() unifiedKey;
  final Future<Map<String, dynamic>?> Function()? updateInfo;
  HttpServer? _server;
  /// 기본 포트. 31415~31420은 FreeLLMAPI 데스크톱 앱이 쓰는 범위라 비워 둔다(같은 PC에서 함께 돌아야 한다).
  static const defaultPort = 31500;

  /// 이 응답이 ROYALBOSS 허브의 것임을 알리는 표식(FreeLLMapi를 찾을 때 자기 자신을 걸러낸다).
  static const marker = 'x-royalboss';
  int port = defaultPort;
  final Map<String, List<JobEvent>> jobs = {};
  Future<void> Function(Project, String, void Function(JobEvent))? runProject;
  /// 휴대폰에서 보낸 채팅 명령("클로드 연동해줘" 등)을 허브에서 실행하고 안내문을 돌려준다.
  Future<List<String>> Function(String text)? runCommand;

  /// 허브의 AI 프레임 상태를 돌려준다. [set]이 있으면(main·companion) 먼저 바꾼다.
  Future<Map<String, dynamic>> Function(Map<String, dynamic>? set)? frameSync;

  /// 휴대폰 리모트(v1.5.7): PC 상태 보내기 + 정해진 PC 기능 실행.
  Map<String, dynamic> Function()? remoteState;
  Future<Map<String, dynamic>> Function(String m, Map<String, dynamic> a)? remoteCall;

  String serverId = '';
  DiscoveryResponder? _responder;

  Future<void> start({required bool lan, int port = defaultPort, String serverId = ''}) async {
    await stop();
    this.port = port;
    this.serverId = serverId;
    _server = await HttpServer.bind(lan ? InternetAddress.anyIPv4 : InternetAddress.loopbackIPv4, port);
    this.port = _server!.port;
    _server!.listen(_handle, onError: (_) {});
    // 휴대폰이 허브 PC의 IP가 바뀌어도 다시 찾도록 같은 망 방송 탐색에 응답
    if (lan) _responder = DiscoveryResponder('hub', serverId, port)..start();
  }

  Future<void> stop() async {
    _responder?.stop();
    _responder = null;
    await _server?.close(force: true);
    _server = null;
  }

  bool get running => _server != null;

  Future<void> _handle(HttpRequest req) async {
    final res = req.response;
    res.headers.set(marker, 'hub');
    res.headers.set('access-control-allow-origin', '*');
    res.headers.set('access-control-allow-headers', 'authorization, content-type, x-api-key, anthropic-version');
    if (req.method == 'OPTIONS') {
      await res.close();
      return;
    }
    try {
      if (req.uri.path == '/hello') {
        final nonce = req.uri.queryParameters['nonce'] ?? '';
        return _json(res, 200, {'service': 'hub', 'serverId': serverId, 'proof': Discovery.sign(unifiedKey(), '$nonce:$serverId')});
      }
      final key = req.headers.value('authorization')?.replaceFirst('Bearer ', '') ?? req.headers.value('x-api-key') ?? req.uri.queryParameters['key'];
      if (key != unifiedKey()) {
        _json(res, 401, {'error': {'message': 'ROYALBOSS 통합 키가 필요합니다', 'type': 'auth'}});
        return;
      }
      final path = req.uri.path;
      final body = req.method == 'POST' ? (jsonDecode(await utf8.decodeStream(req)) as Map? ?? {}).cast<String, dynamic>() : <String, dynamic>{};

      if (path == '/v1/models' && req.method == 'GET') return _json(res, 200, _models());
      if (path == '/v1/chat/completions') return await _chat(res, body);
      if (path == '/v1/completions') {
        return await _chat(res, {...body, 'messages': [{'role': 'user', 'content': '${body['prompt']}'}]}, legacy: true);
      }
      if (path == '/v1/responses') return await _responses(res, body);
      if (path == '/v1/messages') return await _anthropic(res, body);
      if (['/v1/embeddings', '/v1/images/generations', '/v1/audio/speech', '/v1/videos/generations'].contains(path)) {
        final (code, text, via) = await router.passThrough(path.substring(3), body);
        res.statusCode = code;
        res.headers.set('x-routed-via', via);
        res.headers.contentType = ContentType.json;
        res.write(text);
        return;
      }
      if (path == '/v1/usage') return _json(res, 200, _usage());
      if (path == '/mcp') return await _mcp(res, body);
      if (path.startsWith('/api/remote/')) return await _remote(req, res, path.substring(12), body);
      _json(res, 404, {'error': {'message': '없는 주소: $path'}});
    } on NoProviderError catch (e) {
      _json(res, 503, {'error': {'message': e.message, 'type': 'no_provider'}});
    } catch (e) {
      _json(res, 500, {'error': {'message': '$e'}});
    } finally {
      await res.close();
    }
  }

  Map<String, dynamic> _models() => {
        'object': 'list',
        'data': [
          for (final id in ['auto', 'auto:fast', 'auto:free', 'auto:smart', 'auto:reliable', 'fusion', for (final n in router.settings.profiles.keys) 'auto:$n'])
            {'id': id, 'object': 'model', 'owned_by': 'royalboss'},
          for (final p in router.candidates()) ...[
            {'id': 'auto:${p.id}', 'object': 'model', 'owned_by': p.name},
            for (final m in p.models) {'id': '${p.id}/$m', 'object': 'model', 'owned_by': p.name},
          ],
        ],
      };

  List<ChatMessage> _msgs(List<dynamic> raw) => [
        for (final m in raw)
          ChatMessage('${m['role']}' == 'developer' ? 'system' : '${m['role']}',
              m['content'] is String ? m['content'] as String : m['content'] is List ? (m['content'] as List).map((c) => c['text'] ?? '').join('\n') : '',
              raw: (m as Map).cast<String, dynamic>()),
      ];

  String _strategy(String? model) {
    if (model == null || model.isEmpty || model == 'auto') return 'auto';
    if (model.startsWith('auto') || model == 'fusion') return model;
    if (model.contains('/')) return 'auto:${model.split('/').first}';
    return 'auto';
  }

  Future<void> _chat(HttpResponse res, Map<String, dynamic> body, {bool legacy = false}) async {
    const pass = ['tools', 'tool_choice', 'response_format', 'temperature', 'top_p', 'max_tokens', 'stop', 'seed'];
    final extra = {for (final k in pass) if (body[k] != null) k: body[k]};
    final r = await router.chat(_msgs(body['messages'] as List), strategy: _strategy(body['model'] as String?), extra: extra.isEmpty ? null : extra);
    final via = '${r.provider.id}/${r.model}';
    final tc = r.toolCalls;
    res.headers.set('x-routed-via', via);
    final id = 'chatcmpl-${DateTime.now().microsecondsSinceEpoch}';
    if (body['stream'] == true) {
      res.headers.contentType = ContentType('text', 'event-stream');
      res.write('data: ${jsonEncode({'id': id, 'object': 'chat.completion.chunk', 'model': via, 'choices': [{'index': 0, 'delta': {'role': 'assistant', 'content': r.text, if (tc != null) 'tool_calls': [for (final (i, t) in tc.indexed) {...(t as Map), 'index': i}]}, 'finish_reason': null}]})}\n\n');
      res.write('data: ${jsonEncode({'id': id, 'object': 'chat.completion.chunk', 'model': via, 'choices': [{'index': 0, 'delta': {}, 'finish_reason': tc != null ? 'tool_calls' : 'stop'}]})}\n\n');
      res.write('data: [DONE]\n\n');
      return;
    }
    if (legacy) {
      return _json(res, 200, {'id': id, 'object': 'text_completion', 'model': via, 'choices': [{'index': 0, 'text': r.text, 'finish_reason': 'stop'}]});
    }
    _json(res, 200, {
      'id': id, 'object': 'chat.completion', 'created': DateTime.now().millisecondsSinceEpoch ~/ 1000, 'model': via,
      'choices': [{'index': 0, 'message': {'role': 'assistant', 'content': r.text, if (tc != null) 'tool_calls': tc}, 'finish_reason': tc != null ? 'tool_calls' : 'stop'}],
      'usage': {'prompt_tokens': 0, 'completion_tokens': 0, 'total_tokens': 0},
    });
  }

  Future<void> _responses(HttpResponse res, Map<String, dynamic> body) async {
    final input = body['input'];
    final msgs = input is String ? [ChatMessage('user', input)] : _msgs(input as List);
    if (body['instructions'] is String) msgs.insert(0, ChatMessage('system', body['instructions'] as String));
    final r = await router.chat(msgs, strategy: _strategy(body['model'] as String?));
    res.headers.set('x-routed-via', '${r.provider.id}/${r.model}');
    _json(res, 200, {
      'id': 'resp_${DateTime.now().microsecondsSinceEpoch}', 'object': 'response', 'status': 'completed', 'model': '${r.provider.id}/${r.model}',
      'output': [{'type': 'message', 'role': 'assistant', 'content': [{'type': 'output_text', 'text': r.text}]}],
      'output_text': r.text,
    });
  }

  Future<void> _anthropic(HttpResponse res, Map<String, dynamic> body) async {
    final msgs = <ChatMessage>[
      if (body['system'] != null) ChatMessage('system', body['system'] is String ? body['system'] as String : (body['system'] as List).map((c) => c['text']).join('\n')),
      ..._msgs(body['messages'] as List),
    ];
    final model = '${body['model'] ?? ''}';
    final r = await router.chat(msgs, strategy: model.startsWith('claude') ? 'auto' : _strategy(model));
    res.headers.set('x-routed-via', '${r.provider.id}/${r.model}');
    _json(res, 200, {
      'id': 'msg_${DateTime.now().microsecondsSinceEpoch}', 'type': 'message', 'role': 'assistant', 'model': model,
      'content': [{'type': 'text', 'text': r.text}], 'stop_reason': 'end_turn',
      'usage': {'input_tokens': 0, 'output_tokens': 0},
    });
  }

  Map<String, dynamic> _usage() => {
        'providers': {
          for (final p in router.catalog.providers)
            if (router.usage.containsKey(p.id))
              p.id: {
                'tokens_today': router.usageOf(p.id).tokensToday,
                'remaining_ratio': router.usageOf(p.id).remainingRatio,
                'cooldown_until': router.usageOf(p.id).cooldownUntil?.toIso8601String(),
              },
        },
        'requests': router.records.length,
      };

  /// 최소 MCP 서버 (JSON-RPC over HTTP): ask_royalboss, list_models, usage.
  Future<void> _mcp(HttpResponse res, Map<String, dynamic> body) async {
    final id = body['id'];
    final method = body['method'];
    Object? result;
    if (method == 'initialize') {
      result = {'protocolVersion': '2025-06-18', 'capabilities': {'tools': {}}, 'serverInfo': {'name': 'royalboss', 'version': '1.0.0'}};
    } else if (method == 'tools/list') {
      result = {'tools': [
        {'name': 'ask_royalboss', 'description': '가장 품질 좋은 사용 가능 AI에게 질문 (자동 전환)', 'inputSchema': {'type': 'object', 'properties': {'prompt': {'type': 'string'}, 'model': {'type': 'string'}}, 'required': ['prompt']}},
        {'name': 'list_models', 'description': '지금 쓸 수 있는 모델 목록', 'inputSchema': {'type': 'object', 'properties': {}}},
        {'name': 'usage', 'description': '업체별 사용량과 쿨다운', 'inputSchema': {'type': 'object', 'properties': {}}},
      ]};
    } else if (method == 'tools/call') {
      final name = body['params']?['name'];
      final args = (body['params']?['arguments'] as Map?) ?? {};
      String text;
      if (name == 'ask_royalboss') {
        final r = await router.chat([ChatMessage('user', '${args['prompt']}')], strategy: _strategy(args['model'] as String?));
        text = '${r.text}\n\n(served by ${r.provider.name}/${r.model})';
      } else if (name == 'list_models') {
        text = jsonEncode(_models());
      } else {
        text = jsonEncode(_usage());
      }
      result = {'content': [{'type': 'text', 'text': text}]};
    } else if (method?.toString().startsWith('notifications/') ?? false) {
      res.statusCode = 202;
      return;
    }
    _json(res, 200, {'jsonrpc': '2.0', 'id': id, if (result != null) 'result': result else 'error': {'code': -32601, 'message': 'unknown method'}});
  }

  Future<void> _remote(HttpRequest req, HttpResponse res, String sub, Map<String, dynamic> body) async {
    if (sub == 'status') {
      final cur = router.current;
      return _json(res, 200, {'current': cur?.name, 'next': router.nextAfter(cur)?.name, 'running': cli.running, 'installed': cli.installed});
    }
    if (sub == 'chat') {
      final r = await router.chat(_msgs(body['messages'] as List));
      return _json(res, 200, {'text': r.text, 'via': '${r.provider.name}/${r.model}', 'masked': r.masked.map((f) => f.kind).toList()});
    }
    // AI 프레임: 휴대폰이 PC(허브)의 프레임을 보고 바꾼다. POST에 main/companion이 있으면 바꾼 뒤 상태를 돌려준다.
    if (sub == 'frame') {
      return _json(res, 200, await frameSync?.call(req.method == 'POST' ? body : null) ?? {});
    }
    if (sub == 'state' && remoteState != null) {
      final st = remoteState!();
      final tag = jsonEncode(st).hashCode.toRadixString(36);
      if (req.uri.queryParameters['since'] == tag) return _json(res, 200, {'same': true, 'tag': tag});
      return _json(res, 200, {...st, 'tag': tag});
    }
    if (sub == 'call' && remoteCall != null) {
      final a = body['a'];
      return _json(res, 200, await remoteCall!('${body['m']}', a is Map ? a.cast<String, dynamic>() : <String, dynamic>{}));
    }
    if (sub == 'command') {
      final out = await runCommand?.call('${body['text']}') ?? [];
      return _json(res, 200, {'messages': out});
    }
    if (sub == 'projects') return _json(res, 200, {'projects': projects().map((p) => p.toJson()).toList()});
    if (sub == 'run') {
      final p = projects().firstWhere((x) => x.name == body['project'], orElse: () => throw StateError(T.s('프로젝트가 없습니다')));
      final id = 'job${DateTime.now().millisecondsSinceEpoch}';
      jobs[id] = [];
      unawaited(runProject?.call(p, '${body['prompt']}', (e) => jobs[id]!.add(e)));
      return _json(res, 200, {'job': id});
    }
    if (sub.startsWith('jobs/')) {
      final ev = jobs[sub.substring(5)] ?? [];
      return _json(res, 200, {'events': ev.map((e) => {'text': e.text, 'kind': e.kind}).toList()});
    }
    if (sub == 'update') return _json(res, 200, await updateInfo?.call() ?? {});
    if (sub == 'update/apk') {
      final info = await updateInfo?.call();
      final path = info?['android']?['path'] as String?;
      if (path == null || !File(path).existsSync()) return _json(res, 404, {'error': 'APK 없음'});
      res.headers.contentType = ContentType('application', 'vnd.android.package-archive');
      res.headers.set('content-disposition', 'attachment; filename="ROYALBOSS.apk"');
      await res.addStream(File(path).openRead());
      return;
    }
    _json(res, 404, {'error': T.s('없는 주소')});
  }

  void _json(HttpResponse res, int code, Object body) {
    res.statusCode = code;
    res.headers.contentType = ContentType.json;
    res.write(jsonEncode(body));
  }
}
