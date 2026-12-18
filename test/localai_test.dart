import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:royalboss/core/catalog.dart';
import 'package:royalboss/core/localai.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 포트별로 로컬 러너를 흉내 내는 가짜 http 클라이언트.
/// - 11434/api/tags → Ollama 두 개 모델
/// - 1234/v1/models → LM Studio(OpenAI 형식) 한 개 모델
/// - 그 밖의 포트 → 404 (아무것도 안 돎)
http.Client fakeLocal() => MockClient((req) async {
      final u = req.url;
      if (u.port == 11434 && u.path == '/api/tags') {
        return http.Response(
            jsonEncode({
              'models': [
                {'name': 'llama3:8b'},
                {'name': 'qwen2.5:7b'},
              ]
            }),
            200);
      }
      if (u.port == 1234 && u.path == '/v1/models') {
        return http.Response(jsonEncode({'data': [{'id': 'local-model-13b'}]}), 200);
      }
      return http.Response('not found', 404);
    });

Future<(Settings, Catalog)> setup() async {
  SharedPreferences.setMockInitialValues({});
  final s = await Settings.load();
  await s.setString('catalog.md', '# Quick Reference\n'); // rootBundle(에셋) 대신 사용
  final c = Catalog(s);
  await c.load();
  return (s, c);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('실행 중인 로컬 AI만 찾아낸다 (Ollama + LM Studio)', () async {
    final (s, _) = await setup();
    final local = LocalAI(s, client: fakeLocal(), timeout: const Duration(seconds: 2));
    final found = await local.detect();
    local.close();

    final byId = {for (final p in found) p.id: p};
    expect(byId.keys.toSet(), {'local-ollama', 'local-lmstudio'});
    // 안 돌던 포트(llama.cpp 8080 등)는 제외
    expect(byId.containsKey('local-llamacpp'), isFalse);

    final ollama = byId['local-ollama']!;
    expect(ollama.tier, Tier.keyless); // 키 없이 바로 연결
    expect(ollama.needsKey, isFalse);
    expect(ollama.models, ['llama3:8b', 'qwen2.5:7b']);
    expect(ollama.baseUrl, 'http://127.0.0.1:11434/v1'); // OpenAI 호환 주소

    expect(byId['local-lmstudio']!.models, ['local-model-13b']);
  });

  test('탐지 결과를 업체 목록에 등록한다', () async {
    final (s, c) = await setup();
    final before = c.providers.length;
    final local = LocalAI(s, client: fakeLocal(), timeout: const Duration(seconds: 2));
    final found = await local.detectAndRegister(c.addProviders);
    local.close();

    expect(found.length, 2);
    expect(c.byId('local-ollama'), isNotNull);
    expect(c.byId('local-ollama')!.needsKey, isFalse);
    expect(c.providers.length, before + 2);

    // 다시 등록해도 중복되지 않는다 (같은 id 교체)
    final local2 = LocalAI(s, client: fakeLocal(), timeout: const Duration(seconds: 2));
    await local2.detectAndRegister(c.addProviders);
    local2.close();
    expect(c.providers.where((p) => p.id == 'local-ollama').length, 1);
  });

  test('데스크톱에서는 지원됨 (안드로이드 제외는 플래그로만 해제)', () async {
    final (s, _) = await setup();
    // 테스트는 데스크톱(Linux)에서 도므로 supported=true
    expect(LocalAI(s).supported, isTrue);
    // 안드로이드 허용 플래그 기본값은 꺼짐
    expect(s.localAiOnAndroid, isFalse);
  });
}
