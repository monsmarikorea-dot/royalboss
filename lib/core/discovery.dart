import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'totp.dart';
import 'trust.dart';

/// IP 주소가 바뀌어도 관리 서버(ROYALBOSS Admin)와 허브를 다시 찾는다.
///
/// 찾는 순서 (먼저 되는 것 사용):
///  1. 마지막으로 쓴 주소
///  2. 최근에 성공했던 주소들
///  3. 같은 네트워크 방송 탐색 (UDP 31601, 공유기 IP가 바뀌어도 됨)
///  4. 고정 위치(랑데부)에 관리 서버가 올려둔 현재 공개 주소 (밖에서 접속할 때)
///
/// 찾은 서버는 처음 연결한 서버의 ID와 공유 키로 확인한다(HMAC 질문-응답).
/// 확인 전에는 계정 토큰을 보내지 않으므로 가짜 서버에 토큰이 새지 않는다.
class Discovery {
  static const udpPort = 31601;
  static const magic = 'ROYALBOSS?';

  static String sign(String key, String msg) => Hmac(sha256, utf8.encode(key)).convert(utf8.encode(msg)).toString();

  /// [url]의 서버가 진짜인지 확인한다. 맞으면 서버 ID를 돌려준다.
  ///
  /// [rootPub]가 있으면(핀닝된 루트 공개키) HMAC 확인에 더해 **관리자 인증서 검증 +
  /// nonce 서명 증명**까지 통과해야 한다 → 공유 키가 새더라도 개인키 없는 가짜 관리자
  /// PC는 걸러진다.
  static Future<String?> verify(String url,
      {required String key,
      String expectId = '',
      String service = 'admin',
      String rootPub = '',
      Set<String> revoked = const {}}) async {
    try {
      final nonce = randomToken(16);
      final base = url.replaceAll(RegExp(r'/$'), '');
      final r = await http.get(Uri.parse('$base/hello?nonce=$nonce&service=$service')).timeout(const Duration(seconds: 4));
      if (r.statusCode != 200) return null;
      final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
      final id = '${j['serverId']}';
      if (expectId.isNotEmpty && id != expectId) return null;
      if (key.isNotEmpty && j['proof'] != sign(key, '$nonce:$id')) return null;
      if (rootPub.isNotEmpty) {
        if (j['cert'] == null || j['certProof'] == null) return null; // 신원 증명 안 하는 서버는 거부
        final cert = AdminCert.fromJson((j['cert'] as Map));
        if (!await AdminTrust.verifyCert(cert, rootPub, revoked: revoked)) return null;
        if (!await AdminTrust.verifyProof(cert, nonce, '${j['certProof']}')) return null;
      }
      return id;
    } catch (_) {
      return null;
    }
  }

  /// 같은 네트워크에서 방송으로 서버를 찾는다. 응답: {"service","serverId","port","scheme"}
  static Future<List<String>> lanSearch({String service = 'admin', String serverId = '', Duration wait = const Duration(seconds: 2)}) async {
    final found = <String>[];
    RawDatagramSocket? s;
    try {
      s = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      s.broadcastEnabled = true;
      s.send(utf8.encode('$magic$service'), InternetAddress('255.255.255.255'), udpPort);
      // 서브넷 방송 주소에도 보낸다 (일부 공유기는 전체 방송을 막음)
      for (final ni in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
        for (final a in ni.addresses) {
          final p = a.address.split('.');
          if (p.length == 4) s.send(utf8.encode('$magic$service'), InternetAddress('${p[0]}.${p[1]}.${p[2]}.255'), udpPort);
        }
      }
      final end = DateTime.now().add(wait);
      final sock = s;
      final done = Completer<void>();
      sock.listen((e) {
        if (e != RawSocketEvent.read) return;
        final d = sock.receive();
        if (d == null) return;
        try {
          final j = jsonDecode(utf8.decode(d.data)) as Map;
          if (j['service'] != service) return;
          if (serverId.isNotEmpty && j['serverId'] != serverId) return;
          final u = '${j['scheme'] ?? 'http'}://${d.address.address}:${j['port']}';
          if (!found.contains(u)) found.add(u);
        } catch (_) {}
      });
      Timer(end.difference(DateTime.now()), () => done.complete());
      await done.future;
    } catch (_) {
    } finally {
      s?.close();
    }
    return found;
  }

  /// 랑데부(고정 주소의 작은 JSON)에서 현재 공개 주소를 읽는다. 서명이 맞아야 쓴다.
  static Future<String?> rendezvous(String url, {required String key, String serverId = ''}) async {
    if (url.isEmpty) return null;
    try {
      final r = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 8));
      if (r.statusCode != 200) return null;
      final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
      final u = '${j['url']}', id = '${j['serverId']}', at = '${j['at']}';
      if (serverId.isNotEmpty && id != serverId) return null;
      if (key.isNotEmpty && j['sig'] != sign(key, '$u|$id|$at')) return null;
      return u;
    } catch (_) {
      return null;
    }
  }

  /// 위 순서대로 찾아서 확인된 첫 주소를 돌려준다.
  static Future<String?> find({
    required String current,
    required List<String> known,
    required String key,
    required String serverId,
    String rendezvousUrl = '',
    String service = 'admin',
    String rootPub = '',
    Set<String> revoked = const {},
  }) async {
    final tried = <String>{};
    Future<String?> tryUrl(String u) async {
      if (u.isEmpty || !tried.add(u)) return null;
      return await verify(u, key: key, expectId: serverId, service: service, rootPub: rootPub, revoked: revoked) != null
          ? u
          : null;
    }

    for (final u in [current, ...known]) {
      final ok = await tryUrl(u);
      if (ok != null) return ok;
    }
    for (final u in await lanSearch(service: service, serverId: serverId)) {
      final ok = await tryUrl(u);
      if (ok != null) return ok;
    }
    final r = await rendezvous(rendezvousUrl, key: key, serverId: serverId);
    if (r != null) return tryUrl(r);
    return null;
  }
}

/// 서버 쪽: 방송 탐색에 응답한다 (관리 서버와 허브가 함께 씀).
class DiscoveryResponder {
  DiscoveryResponder(this.service, this.serverId, this.port);
  final String service, serverId;
  final int port;
  RawDatagramSocket? _s;

  Future<void> start() async {
    try {
      _s = await RawDatagramSocket.bind(InternetAddress.anyIPv4, Discovery.udpPort, reuseAddress: true);
      _s!.listen((e) {
        if (e != RawSocketEvent.read) return;
        final d = _s!.receive();
        if (d == null) return;
        final msg = utf8.decode(d.data, allowMalformed: true);
        if (msg != '${Discovery.magic}$service') return;
        _s!.send(utf8.encode(jsonEncode({'service': service, 'serverId': serverId, 'port': port, 'scheme': 'http'})), d.address, d.port);
      });
    } catch (_) {
      // 포트를 못 열면(다른 프로그램 사용 중) 방송 탐색만 빠지고 나머지는 동작
    }
  }

  void stop() => _s?.close();
}

/// 관리 서버 쪽: 공개 주소가 바뀌면 랑데부 위치(GitHub Gist)에 서명해서 올린다.
class RendezvousPublisher {
  /// [gistId]와 [token]이 있으면 Gist의 royalboss.json 파일을 고친다.
  static Future<bool> publishGist({required String gistId, required String token, required String url, required String serverId, required String key}) async {
    if (gistId.isEmpty || token.isEmpty) return false;
    final at = DateTime.now().toUtc().toIso8601String();
    final content = jsonEncode({'url': url, 'serverId': serverId, 'at': at, 'sig': Discovery.sign(key, '$url|$serverId|$at')});
    try {
      final r = await http.patch(Uri.parse('https://api.github.com/gists/$gistId'),
          headers: {'authorization': 'Bearer $token', 'accept': 'application/vnd.github+json'},
          body: jsonEncode({'files': {'royalboss.json': {'content': content}}})).timeout(const Duration(seconds: 15));
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
