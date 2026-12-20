import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:royalboss/core/catalog.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/router.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(Settings, Catalog)> base() async {
  SharedPreferences.setMockInitialValues({});
  final s = await Settings.load();
  return (s, Catalog(s));
}

LlmRouter withMock(Catalog c, Settings s, void Function(http.Request) cap, {Object body = const {'data': [{'id': 'm1'}, {'id': 'm2'}]}}) {
  return LlmRouter(c, s)
    ..cacheEnabled = false
    ..client = MockClient((req) async {
      cap(req);
      return http.Response(jsonEncode(body), 200);
    });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('API 연결 방식 (업체 종류별 헤더·키·모델)', () {
    test('Anthropic 종류는 x-api-key + anthropic-version 헤더로 연결', () async {
      final (s, c) = await base();
      final p = Provider(id: 'claude', name: 'Claude', baseUrl: 'https://api.anthropic.com/v1', kind: ApiKind.anthropic, tier: Tier.premium);
      c.providers..clear()..add(p);
      http.Request? req;
      final r = withMock(c, s, (q) => req = q);
      final ids = await r.listModels(p);
      expect(ids, ['m1', 'm2']);
      expect(req!.headers.containsKey('x-api-key'), isTrue);
      expect(req!.headers.containsKey('anthropic-version'), isTrue);
    });

    test('키 없는 무료 업체는 공용 키(anonKey)로 연결', () async {
      final (s, c) = await base();
      final p = Provider(id: 'horde', name: 'Horde', baseUrl: 'https://h/v1', tier: Tier.keyless, anonKey: '0000000000');
      c.providers..clear()..add(p);
      http.Request? req;
      final r = withMock(c, s, (q) => req = q);
      await r.listModels(p);
      expect(req!.headers['authorization'], 'Bearer 0000000000');
    });

    test('키·공용키 모두 없으면 인증 헤더 없이 연결(완전 무키)', () async {
      final (s, c) = await base();
      final p = Provider(id: 'open', name: 'Open', baseUrl: 'https://o/v1', tier: Tier.keyless);
      c.providers..clear()..add(p);
      http.Request? req;
      final r = withMock(c, s, (q) => req = q);
      await r.listModels(p);
      expect(req!.headers.containsKey('authorization'), isFalse);
    });

    test('모델 목록이 {data:[...]} 든 바로 배열이든 읽는다', () async {
      final (s, c) = await base();
      final p = Provider(id: 'x', name: 'X', baseUrl: 'https://x/v1', tier: Tier.keyless);
      c.providers..clear()..add(p);
      final r = withMock(c, s, (_) {}, body: [{'id': 'bare-a'}, {'id': 'bare-b'}]);
      expect(await r.listModels(p), ['bare-a', 'bare-b']);
    });
  });
}
