import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'keys.dart';
import 'settings.dart';

/// Free AI 두 축(FreeLLMapi · Ollama)의 연결 상태.
enum FreeState {
  /// 응답 없음(설치 안 됨 또는 꺼져 있음)
  off,

  /// 서버는 떠 있는데 통합 키가 없거나 틀림(FreeLLMapi만)
  needsKey,

  /// 바로 쓸 수 있음
  connected,
}

class FreeStatus {
  const FreeStatus(this.state, {this.url = '', this.models = const []});
  final FreeState state;
  final String url;
  final List<String> models;
  bool get ok => state == FreeState.connected;
}

/// FreeLLMapi(무료 API 통합 라우터) · Ollama(로컬 모델) 찾기·설치·실행.
///
/// FreeLLMAPI는 이 PC에서 도는 OpenAI 호환 서버다. 데스크톱 앱은 127.0.0.1:31415,
/// 서버·도커 설치는 :3001 에서 듣고, 통합 키(freellmapi-…) 하나로 인증한다.
/// 윈도우 설치는 Microsoft Store 판(서명됨 — 스마트 앱 컨트롤 통과)을 winget으로 받는다.
class FreeHub {
  FreeHub(this.settings, {http.Client? client, Duration? timeout, this.selfPort})
      : _client = client ?? http.Client(),
        _timeout = timeout ?? const Duration(milliseconds: 900);

  final Settings settings;

  /// 이 앱 자신의 허브 게이트웨이 포트(같은 OpenAI 호환 주소라 FreeLLMapi로 착각하면 안 된다).
  final int? Function()? selfPort;
  final http.Client _client;
  final Duration _timeout;

  /// 데스크톱 앱은 31415부터 비어 있는 포트를 찾아 올라간다(찾은 포트는 config.json에 저장). 서버·도커는 3001.
  static const freeLlmApiPorts = [31415, 31416, 31417, 31418, 31419, 31420, 3001];

  /// FreeLLMAPI 데스크톱 앱이 실제로 쓰는 포트를 그 앱의 설정 파일에서 읽는다(없으면 null).
  static int? readDesktopPort(String dataDir) {
    try {
      final f = File('$dataDir${Platform.pathSeparator}config.json');
      if (!f.existsSync()) return null;
      final port = (jsonDecode(f.readAsStringSync()) as Map)['port'];
      return port is int && port > 0 && port < 65536 ? port : null;
    } catch (_) {
      return null;
    }
  }

  /// FreeLLMAPI 데스크톱 앱의 데이터 폴더 후보(일반 설치 + Microsoft Store 판의 가상화된 위치).
  static List<String> desktopDataDirs([Map<String, String>? environment]) {
    final env = environment ?? Platform.environment;
    final out = <String>[];
    final appData = env['APPDATA'] ?? '';
    final sep = Platform.pathSeparator;
    if (appData.isNotEmpty) out.add('$appData${sep}FreeLLMAPI');
    final local = env['LOCALAPPDATA'] ?? '';
    if (local.isNotEmpty) {
      try {
        final pk = Directory('$local${sep}Packages');
        if (pk.existsSync()) {
          for (final d in pk.listSync().whereType<Directory>()) {
            if (d.path.toLowerCase().contains('freellmapi')) out.add('${d.path}${sep}LocalCache${sep}Roaming${sep}FreeLLMAPI');
          }
        }
      } catch (_) {}
    }
    final home = env['HOME'] ?? '';
    if (home.isNotEmpty) {
      out.add('$home/.config/FreeLLMAPI');
      out.add('$home/Library/Application Support/FreeLLMAPI');
    }
    return out;
  }

  /// 설정 파일에서 읽은 포트(테스트에서 바꿔 끼움).
  List<int> Function() desktopPorts = () => [for (final d in desktopDataDirs()) readDesktopPort(d)].whereType<int>().toList();
  static const storeId = '9PBN6G8K2B7F'; // FreeLLMAPI Microsoft Store 제품 ID
  static const ollamaPort = 11434;

  FreeStatus freeLlmApi = const FreeStatus(FreeState.off);
  FreeStatus ollama = const FreeStatus(FreeState.off);

  bool get desktop => Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  /// 지금 설정된 주소 → 알려진 포트 순으로 FreeLLMapi를 찾는다. 찾으면 주소를 설정에 반영한다.
  Future<FreeStatus> probeFreeLlmApi() async {
    final urls = <String>{
      settings.freeLlmApiUrl.replaceAll(RegExp(r'/+$'), ''),
      for (final p in desktopPorts()) 'http://127.0.0.1:$p',
      for (final p in freeLlmApiPorts) 'http://127.0.0.1:$p',
    }.where((u) => u.isNotEmpty);
    final key = KeyStore.get('freellmapi');
    final self = selfPort?.call();
    for (final u in urls) {
      try {
        if (self != null && Uri.parse(u).port == self) continue; // 내 허브
        final r = await _client
            .get(Uri.parse('$u/v1/models'), headers: {if (key.isNotEmpty) 'authorization': 'Bearer $key'}).timeout(_timeout);
        // 다른 ROYALBOSS(예전 버전 포함)가 그 포트에 떠 있는 경우도 거른다.
        if (r.headers.containsKey('x-royalboss') || r.body.contains('ROYALBOSS')) continue;
        if (r.statusCode == 200) {
          List<String> models = const [];
          try {
            final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
            models = ((j['data'] as List?) ?? []).map((m) => '${(m as Map)['id']}').where((s) => s.isNotEmpty).toList();
          } catch (_) {}
          settings.freeLlmApiUrl = u;
          // 키 없이 200이면 아직 쓸 수 없다(대화 호출은 통합 키가 필요).
          return freeLlmApi = FreeStatus(key.isEmpty ? FreeState.needsKey : FreeState.connected, url: u, models: models);
        }
        if (r.statusCode == 401 || r.statusCode == 403) {
          settings.freeLlmApiUrl = u;
          return freeLlmApi = FreeStatus(FreeState.needsKey, url: u);
        }
      } catch (_) {
        // 그 주소에 아무것도 없음 → 다음
      }
    }
    return freeLlmApi = const FreeStatus(FreeState.off);
  }

  Future<FreeStatus> probeOllama() async {
    final u = 'http://127.0.0.1:$ollamaPort';
    try {
      final r = await _client.get(Uri.parse('$u/api/tags')).timeout(_timeout);
      if (r.statusCode == 200) {
        final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
        final models = ((j['models'] as List?) ?? []).map((m) => '${(m as Map)['name']}').where((s) => s.isNotEmpty).toList();
        return ollama = FreeStatus(FreeState.connected, url: u, models: models);
      }
    } catch (_) {}
    return ollama = const FreeStatus(FreeState.off);
  }

  Future<void> probeAll() async {
    await Future.wait([probeFreeLlmApi(), probeOllama()]);
  }

  Future<ProcessResult> _ps(String script) =>
      Process.run('powershell', ['-NoProfile', '-NonInteractive', '-Command', script], stdoutEncoding: utf8, stderrEncoding: utf8);

  /// 설치(윈도우): winget. 이미 있으면 winget이 알아서 넘어간다. 진행 문구를 흘려보낸다.
  Stream<String> install(String which) async* {
    if (!Platform.isWindows) {
      yield 'unsupported';
      return;
    }
    final cmd = which == 'ollama'
        ? 'winget install -e --id Ollama.Ollama --silent --accept-source-agreements --accept-package-agreements'
        : 'winget install --id $storeId --source msstore --accept-source-agreements --accept-package-agreements';
    yield 'installing';
    final r = await Process.run('cmd', ['/c', cmd], stdoutEncoding: utf8, stderrEncoding: utf8);
    yield r.exitCode == 0 ? 'installed' : 'failed:${'${r.stderr}${r.stdout}'.trim().split('\n').last}';
  }

  /// 실행(윈도우): 시작 메뉴에 등록된 앱을 이름으로 찾아 띄운다(스토어판·설치판 모두 됨).
  Future<bool> launch(String which) async {
    if (!Platform.isWindows) return false;
    final name = which == 'ollama' ? 'Ollama' : 'FreeLLMAPI';
    final r = await _ps(
        "\$a = Get-StartApps | Where-Object { \$_.Name -like '*$name*' } | Select-Object -First 1; "
        "if (\$a) { Start-Process ('shell:AppsFolder\\' + \$a.AppID); 'ok' } else { 'none' }");
    return '${r.stdout}'.contains('ok');
  }

  /// 끝내기(윈도우): 그 앱의 프로세스를 닫는다(비활성화했을 때 자원을 돌려주기 위해).
  Future<void> stop(String which) async {
    if (!Platform.isWindows) return;
    final image = which == 'ollama' ? 'ollama*' : 'FreeLLMAPI*';
    await _ps("Get-Process -Name '$image' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue");
  }

  /// 실행 후 떠오를 때까지 잠깐 기다리며 다시 찾는다.
  Future<FreeStatus> waitFor(String which, {int tries = 10, Duration gap = const Duration(seconds: 2)}) async {
    var st = const FreeStatus(FreeState.off);
    for (var i = 0; i < tries; i++) {
      st = which == 'ollama' ? await probeOllama() : await probeFreeLlmApi();
      if (st.state != FreeState.off) break;
      await Future<void>.delayed(gap);
    }
    return st;
  }

  void close() => _client.close();
}
