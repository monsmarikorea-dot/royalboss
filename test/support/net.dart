import 'dart:io';

/// 테스트는 이 PC 안(127.0.0.1)의 서버에만 실제로 붙는다.
/// 바깥 인터넷으로 나가는 연결은 바로 끊어서, 인터넷이 열린 빌드 서버와 막힌 개발 환경의 결과가 같게 한다.
/// (실제 업체 응답이 섞여 클라우드 빌드에서만 테스트가 흔들린 일이 있었다.)
class LoopbackOnly extends HttpOverrides {
  static final blocked = <String>[];

  static bool isLocal(String host) => host == 'localhost' || host == '::1' || host == '[::1]' || host.startsWith('127.');

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final c = super.createHttpClient(context);
    c.findProxy = (_) => 'DIRECT';
    c.connectionFactory = (uri, proxyHost, proxyPort) {
      if (!isLocal(uri.host)) {
        blocked.add(uri.host);
        throw SocketException('test: outside network is blocked (${uri.host})');
      }
      return Socket.startConnect(uri.host, uri.port);
    };
    return c;
  }
}
