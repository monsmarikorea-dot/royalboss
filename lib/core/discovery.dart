import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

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

  /// 같은 PC에 설치된 관리 서버를 찾는 루프백 기본 후보(기본 포트 31600).
  static List<String> loopbackCandidates({int adminPort = 31600}) =>
      ['http://127.0.0.1:$adminPort'];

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
  /// [prober]를 넣으면 verify 대신 그걸로 확인한다(테스트·주입용).
  static Future<String?> find({
    required String current,
    required List<String> known,
    required String key,
    required String serverId,
    String rendezvousUrl = '',
    String service = 'admin',
    String rootPub = '',
    Set<String> revoked = const {},
    Future<String?> Function(String url)? prober,
  }) async {
    final probe = prober ??
        (String u) async =>
            await verify(u, key: key, expectId: serverId, service: service, rootPub: rootPub, revoked: revoked) != null ? u : null;
    final tried = <String>{};
    Future<String?> tryUrl(String u) async {
      if (u.isEmpty || !tried.add(u)) return null;
      return probe(u);
    }

    for (final u in [current, ...known]) {
      final ok = await tryUrl(u);
      if (ok != null) return ok;
    }
    // 같은 PC 공존: 서버와 클라이언트가 한 PC에 있으면 UDP 방송이 서로 경합할 수 있으므로
    // 루프백 기본 주소(관리 서버 31600)를 먼저 시도해 안정적으로 로컬 서버를 찾는다.
    if (service == 'admin') {
      for (final u in loopbackCandidates()) {
        final ok = await tryUrl(u);
        if (ok != null) return ok;
      }
    }
    for (final u in await lanSearch(service: service, serverId: serverId)) {
      final ok = await tryUrl(u);
      if (ok != null) return ok;
    }
    final r = await rendezvous(rendezvousUrl, key: key, serverId: serverId);
    if (r != null) return tryUrl(r);
    return null;
  }

  /// 페이크 서버 디코이 (개발 수칙 3-1, 리버싱 방해).
  ///
  /// 디스크에 저장되는 후보 목록에 진짜 주소를 **그럴듯한 가짜 주소들 사이에 섞어** 둔다.
  /// 리버서가 설정 파일만 봐서는 어느 것이 진짜인지 알 수 없다. 실제 접속 시 [find]/[verify]가
  /// 관리자 인증서 + nonce 서명으로 가짜를 전부 걸러내므로(개인키 없는 서버는 통과 불가)
  /// 디코이가 섞여 있어도 **안전하게** 진짜 서버에만 붙는다.
  ///
  /// 결정적 셔플을 위해 [seed]를 넘길 수 있다(테스트·재현용). 실사용은 생략(난수).
  static List<String> blendDecoys(List<String> real, {int count = 6, int? seed}) {
    final rnd = Random(seed);
    const hosts = [
      'api.gateway', 'edge', 'relay', 'hub', 'node', 'mesh', 'rb', 'ctl', 'sync', 'core'
    ];
    const tlds = ['.net', '.io', '.app', '.cloud', '.dev'];
    final out = <String>[...real.where((u) => u.trim().isNotEmpty)];
    final seen = out.toSet();
    var guard = 0;
    while (out.length < real.length + count && guard++ < 200) {
      final h = hosts[rnd.nextInt(hosts.length)];
      final n = 1000 + rnd.nextInt(60000);
      final url = 'https://$h-${rnd.nextInt(900) + 100}${tlds[rnd.nextInt(tlds.length)]}:$n';
      if (seen.add(url)) out.add(url);
    }
    for (var i = out.length - 1; i > 0; i--) {
      final j = rnd.nextInt(i + 1);
      final t = out[i];
      out[i] = out[j];
      out[j] = t;
    }
    return out;
  }

  /// 서버가 여러 대일 때: 확인된 서버 중 **장애가 적은(부하 낮고 빠른)** 서버를 고른다.
  /// (dev 수칙: 다중 서버면 장애 적은 서버 자동 선택.)
  static String? pickBest(List<ServerHealth> up) {
    final ok = up.where((h) => h.ok).toList();
    if (ok.isEmpty) return null;
    ok.sort((a, b) {
      final c = a.load.compareTo(b.load); // 부하 낮은 곳 먼저
      return c != 0 ? c : a.rttMs.compareTo(b.rttMs); // 같으면 더 빠른 곳
    });
    return ok.first.url;
  }

  /// 후보들을 동시에 점검해 가장 건강한 서버를 고른다. [healthProbe]는 테스트 주입용.
  static Future<String?> findBest({
    required String current,
    required List<String> known,
    required String key,
    required String serverId,
    String service = 'admin',
    String rootPub = '',
    Set<String> revoked = const {},
    Future<ServerHealth> Function(String url)? healthProbe,
  }) async {
    final cands = <String>{if (current.isNotEmpty) current, ...known.where((u) => u.isNotEmpty)};
    for (final u in await lanSearch(service: service, serverId: serverId)) {
      cands.add(u);
    }
    if (cands.isEmpty) return null;
    final probe = healthProbe ?? (String u) => _probeHealth(u, key: key, serverId: serverId, service: service, rootPub: rootPub, revoked: revoked);
    final results = await Future.wait(cands.map(probe));
    return pickBest(results);
  }

  static Future<ServerHealth> _probeHealth(String url,
      {required String key, required String serverId, String service = 'admin', String rootPub = '', Set<String> revoked = const {}}) async {
    final t = DateTime.now();
    double load = 0;
    try {
      final base = url.replaceAll(RegExp(r'/$'), '');
      final r = await http.get(Uri.parse('$base/hello?nonce=${randomToken(8)}&service=$service')).timeout(const Duration(seconds: 4));
      if (r.statusCode == 200) {
        final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
        load = (j['load'] is num) ? (j['load'] as num).toDouble() : 0;
      }
    } catch (_) {}
    final verified = await verify(url, key: key, expectId: serverId, service: service, rootPub: rootPub, revoked: revoked);
    return ServerHealth(url, ok: verified != null, rttMs: DateTime.now().difference(t).inMilliseconds, load: load);
  }
}

/// 서버 한 대의 건강 상태(다중 서버 중 최선 선택용).
class ServerHealth {
  ServerHealth(this.url, {required this.ok, this.rttMs = 0, this.load = 0});
  final String url;
  final bool ok;
  final int rttMs;
  final double load; // 0~1 (서버가 /hello로 알려주는 부하). 모르면 0.
}

/// 서버 쪽: 방송 탐색에 응답한다 (관리 서버와 허브가 함께 씀).
class DiscoveryResponder {
  DiscoveryResponder(this.service, this.serverId, this.port);
  final String service, serverId;
  final int port;
  RawDatagramSocket? _s;

  Future<void> start() async {
    try {
      // reusePort: 같은 PC에서 서버·클라이언트(admin·hub) 두 응답자가 공존해도 바인드 경합을 줄인다.
      _s = await RawDatagramSocket.bind(InternetAddress.anyIPv4, Discovery.udpPort,
          reuseAddress: true, reusePort: true);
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
