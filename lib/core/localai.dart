import 'dart:convert';
import 'dart:io' show Platform;

import 'package:http/http.dart' as http;

import 'models.dart';
import 'settings.dart';

/// 오프라인/로컬 AI 자동 탐지·연결.
///
/// "오프라인 AI 연결해줘" 한마디로, 이 PC에서 돌고 있는 로컬 모델 서버
/// (Ollama·LM Studio·llama.cpp·LocalAI·Jan·GPT4All·vLLM·text-generation-webui·
/// KoboldCpp 등)를 찾아 업체 목록에 바로 등록한다. 대부분 OpenAI 호환
/// 엔드포인트를 제공하므로 키 없이 Tier.keyless 로 연결된다.
///
/// 로컬 모델은 PC(허브)에서만 구동하므로 안드로이드에서는 기본 비활성.
/// (폰 사양상 불가 — settings.localAiOnAndroid 로만 뒤집는다.)
class LocalAI {
  LocalAI(this.settings, {http.Client? client, this.host = '127.0.0.1', Duration? timeout})
      : _client = client ?? http.Client(),
        _timeout = timeout ?? const Duration(milliseconds: 500);

  final Settings settings;
  final http.Client _client;
  final String host;
  final Duration _timeout;

  /// 이 기기에서 로컬 AI 탐지를 지원하는가. 데스크톱만 지원.
  bool get supported => settings.localAiOnAndroid || !(Platform.isAndroid || Platform.isIOS);

  /// 알려진 로컬 러너들. 포트로 구분한다.
  ///  - probe '' : OpenAI 호환 {base}/models (data[].id 가 모델)
  ///  - probe 'ollama' : Ollama {host}/api/tags (models[].name), 호출은 {host}/v1
  static const List<LocalRunner> runners = [
    LocalRunner('ollama', 'Ollama', 11434, 'ollama'),
    LocalRunner('lmstudio', 'LM Studio', 1234, ''),
    LocalRunner('llamacpp', 'llama.cpp / LocalAI', 8080, ''),
    LocalRunner('jan', 'Jan', 1337, ''),
    LocalRunner('gpt4all', 'GPT4All', 4891, ''),
    LocalRunner('vllm', 'vLLM', 8000, ''),
    LocalRunner('oobabooga', 'Text Generation WebUI', 5000, ''),
    LocalRunner('koboldcpp', 'KoboldCpp', 5001, ''),
  ];

  /// 돌고 있는 로컬 러너를 모두 찾아 Provider 로 돌려준다 (등록은 하지 않음).
  Future<List<Provider>> detect() async {
    if (!supported) return [];
    final results = await Future.wait(runners.map(_probe));
    return results.whereType<Provider>().toList();
  }

  Future<Provider?> _probe(LocalRunner r) async {
    final base = 'http://$host:${r.port}/v1';
    try {
      if (r.probe == 'ollama') {
        final res = await _client.get(Uri.parse('http://$host:${r.port}/api/tags')).timeout(_timeout);
        if (res.statusCode != 200) return null;
        final j = jsonDecode(res.body) as Map<String, dynamic>;
        final models = ((j['models'] as List?) ?? [])
            .map((m) => '${(m as Map)['name']}')
            .where((s) => s.isNotEmpty)
            .toList();
        return _provider(r, base, models);
      }
      final res = await _client.get(Uri.parse('$base/models')).timeout(_timeout);
      if (res.statusCode != 200) return null;
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      final models = ((j['data'] as List?) ?? [])
          .map((m) => '${(m as Map)['id']}')
          .where((s) => s.isNotEmpty)
          .toList();
      return _provider(r, base, models);
    } catch (_) {
      return null; // 그 포트에 아무것도 없거나 응답 안 함 → 조용히 건너뜀
    }
  }

  Provider _provider(LocalRunner r, String base, List<String> models) => Provider(
        id: 'local-${r.id}',
        name: r.name,
        baseUrl: base,
        tier: Tier.keyless,
        note: '로컬(오프라인) · 자동 감지',
        models: models,
        quality: 55, // 빠르고 비공개 → 유료 다음으로 시도
      );

  /// 탐지 → 업체 목록에 등록까지 한 번에. 등록된(또는 이미 있던) 업체를 돌려준다.
  /// addProviders 는 Catalog 의 메서드. (Catalog 를 직접 import 하지 않기 위해 콜백으로 받음.)
  Future<List<Provider>> detectAndRegister(Future<void> Function(List<Provider>) register) async {
    final found = await detect();
    if (found.isNotEmpty) await register(found);
    return found;
  }

  void close() => _client.close();
}

class LocalRunner {
  const LocalRunner(this.id, this.name, this.port, this.probe);
  final String id;
  final String name;
  final int port;
  final String probe; // '' = OpenAI 호환, 'ollama' = Ollama
}
