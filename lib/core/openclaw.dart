import 'dart:io';

import 'package:http/http.dart' as http;

import 'models.dart';

/// v1.5.8 OpenClaw = 최상위 지휘(사용자 12/31 요청).
///
/// OpenClaw는 모델이 아니라 에이전트다. PC에서 따로 도는 OpenClaw 게이트웨이(기본 127.0.0.1:18789)가
/// OpenAI 호환 `/v1/chat/completions`(설정에서 켜야 함)를 열어 두면, ROYALBOSS는 그 창구로
/// "총괄·일 나누기" 질문과 로컬 칸 일을 맡긴다. OpenClaw의 두뇌 모델은 OpenClaw 설정의
/// `agents.defaults.model.primary`(예: ollama/gemma4:12b)다.
///
/// OpenClaw 위에도 프로그램 규칙이 있다: 위험한 일은 유료 코딩 AI, 개인정보 차단, 호출·비용 상한.
/// 두뇌가 클라우드 모델이면 개인정보·코드는 OpenClaw에 넘기지 않는다([brainIsLocal]).
class OpenClaw {
  static const id = 'local-openclaw';
  static const name = 'OpenClaw';
  static const defaultPort = 18789;
  static const agentModel = 'openclaw/default';

  /// PC 안에서 도는 두뇌 업체 접두어. 이것만 "로컬 두뇌"로 본다.
  static const localBrains = ['ollama/', 'lmstudio/', 'llamacpp/', 'llama-cpp/', 'vllm/', 'local/', 'ds4/'];

  static bool brainIsLocal(String? primary) {
    final p = (primary ?? '').trim().toLowerCase();
    return p.isNotEmpty && localBrains.any(p.startsWith);
  }

  /// 설정 파일 위치: OPENCLAW_CONFIG_PATH → ~/.openclaw/openclaw.json
  static String configPath([Map<String, String>? env]) {
    final e = env ?? Platform.environment;
    final over = e['OPENCLAW_CONFIG_PATH'] ?? '';
    if (over.isNotEmpty) return over;
    final home = e['USERPROFILE'] ?? e['HOME'] ?? '';
    return '$home${Platform.pathSeparator}.openclaw${Platform.pathSeparator}openclaw.json';
  }

  static Provider provider(int port) => Provider(
        id: id,
        name: name,
        baseUrl: 'http://127.0.0.1:$port/v1',
        tier: Tier.keyless,
        note: '최상위 지휘 · 로컬 에이전트',
        models: [agentModel],
        quality: 60,
      );
}

/// OpenClaw 설정(JSON5)에서 필요한 값만 읽는다. JSON5 해석기를 들이지 않고 너그럽게 찾는다.
class OpenClawConfig {
  const OpenClawConfig({this.port = OpenClaw.defaultPort, this.token = '', this.httpEnabled = false, this.primary = ''});

  final int port;
  final String token;
  final bool httpEnabled;
  final String primary;

  bool get brainLocal => OpenClaw.brainIsLocal(primary);

  static OpenClawConfig parse(String text, {Map<String, String> env = const {}}) {
    // 주석 제거(문자열 안의 // 는 URL 정도라 key:"..." 추출엔 영향 없음).
    final t = text.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '').replaceAllMapped(RegExp(r'(^|\s)//[^\n]*', multiLine: true), (m) => m.group(1)!);
    String? str(String key, [String within = '']) {
      final scope = within.isEmpty ? t : (_block(t, within) ?? '');
      final m = RegExp('["\']?$key["\']?\\s*:\\s*["\']([^"\']*)["\']').firstMatch(scope);
      return m?.group(1);
    }

    final gw = _block(t, 'gateway') ?? '';
    final portM = RegExp(r'''["']?port["']?\s*:\s*(\d{2,5})''').firstMatch(gw);
    final auth = _block(gw, 'auth') ?? '';
    final tokM = RegExp(r'''["']?(?:token|password)["']?\s*:\s*["']([^"']+)["']''').firstMatch(auth);
    final cc = _block(gw, 'chatCompletions') ?? '';
    final enabled = RegExp(r'''["']?enabled["']?\s*:\s*true''').hasMatch(cc);
    final model = _block(_block(_block(t, 'agents') ?? '', 'defaults') ?? '', 'model');
    var primary = model == null ? null : RegExp(r'''["']?primary["']?\s*:\s*["']([^"']+)["']''').firstMatch(model)?.group(1);
    // model: "ollama/x" 처럼 문자열 한 줄로 쓴 경우
    primary ??= str('model', 'defaults');

    final envPort = int.tryParse(env['OPENCLAW_GATEWAY_PORT'] ?? '');
    final envTok = env['OPENCLAW_GATEWAY_TOKEN'] ?? env['OPENCLAW_GATEWAY_PASSWORD'] ?? '';
    return OpenClawConfig(
      port: envPort ?? int.tryParse(portM?.group(1) ?? '') ?? OpenClaw.defaultPort,
      token: envTok.isNotEmpty ? envTok : (tokM?.group(1) ?? ''),
      httpEnabled: enabled,
      primary: primary ?? '',
    );
  }

  /// `key: { ... }` 의 중괄호 안쪽(짝 맞춤). 없으면 null.
  static String? _block(String t, String key) {
    final m = RegExp('["\']?$key["\']?\\s*:\\s*\\{').firstMatch(t);
    if (m == null) return null;
    var depth = 0;
    for (var i = m.end - 1; i < t.length; i++) {
      final c = t[i];
      if (c == '{') depth++;
      if (c == '}' && --depth == 0) return t.substring(m.end, i);
    }
    return null;
  }

  static Future<OpenClawConfig?> read({Map<String, String>? env}) async {
    final e = env ?? Platform.environment;
    try {
      final f = File(OpenClaw.configPath(e));
      if (!await f.exists()) {
        final tok = e['OPENCLAW_GATEWAY_TOKEN'] ?? '';
        return tok.isEmpty ? null : OpenClawConfig.parse('', env: e);
      }
      return OpenClawConfig.parse(await f.readAsString(), env: e);
    } catch (_) {
      return null;
    }
  }
}

enum OpenClawState { missing, httpOff, needsToken, up }

/// OpenClaw 게이트웨이를 찾아 상태를 알려 준다. 설정은 바꾸지 않는다(켜기 명령은 사용자 동의 뒤 [enableCommand]).
class OpenClawProbe {
  OpenClawProbe({http.Client? client, Duration? timeout})
      : _client = client ?? http.Client(),
        _timeout = timeout ?? const Duration(milliseconds: 800);
  final http.Client _client;
  final Duration _timeout;

  Future<OpenClawState> check(OpenClawConfig? cfg) async {
    final port = cfg?.port ?? OpenClaw.defaultPort;
    try {
      final res = await _client.get(Uri.parse('http://127.0.0.1:$port/v1/models'), headers: {
        if ((cfg?.token ?? '').isNotEmpty) 'authorization': 'Bearer ${cfg!.token}',
      }).timeout(_timeout);
      if (res.statusCode == 200 && res.body.contains('openclaw')) return OpenClawState.up;
      if (res.statusCode == 401 || res.statusCode == 403) return OpenClawState.needsToken;
      // 게이트웨이는 떠 있지만 OpenAI 호환 창구가 꺼져 있다(기본값 꺼짐).
      if (res.statusCode == 404 || res.statusCode == 405) return OpenClawState.httpOff;
      return OpenClawState.missing;
    } catch (_) {
      return OpenClawState.missing;
    }
  }

  void close() => _client.close();
}

/// 사용자가 동의하면 실행하는 OpenClaw 명령(OpenClaw 자체 CLI로 설정을 바꾼다. 파일을 직접 고치지 않음).
const enableCommand = ['config', 'set', 'gateway.http.endpoints.chatCompletions.enabled', 'true'];
