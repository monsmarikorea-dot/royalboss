import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'support/net.dart';

void main() {
  test('테스트 중 바깥 인터넷 연결은 끊기고, 이 PC 안 서버에는 붙는다', () async {
    expect(HttpOverrides.current, isA<LoopbackOnly>(), reason: 'flutter_test_config.dart가 모든 테스트에 건다');
    await expectLater(http.get(Uri.parse('https://api.groq.com/openai/v1/models')), throwsA(isA<Exception>()));
    expect(LoopbackOnly.blocked, contains('api.groq.com'));

    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((r) => r.response
      ..write('ok')
      ..close());
    final r = await http.get(Uri.parse('http://127.0.0.1:${server.port}/'));
    expect(r.body, 'ok');
    await server.close(force: true);
  });

  test('주소 구분', () {
    for (final h in ['127.0.0.1', '127.1.2.3', 'localhost', '::1']) {
      expect(LoopbackOnly.isLocal(h), true, reason: h);
    }
    for (final h in ['api.groq.com', '192.168.0.7', '10.0.0.1', 'ai-gateway.kilo.ai']) {
      expect(LoopbackOnly.isLocal(h), false, reason: h);
    }
  });
}
