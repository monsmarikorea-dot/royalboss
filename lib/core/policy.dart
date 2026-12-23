import 'frame_menus.dart';
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'discovery.dart';
import 'settings.dart';
import 'i18n.dart';

/// 관리 서버에 로그인한 계정의 권한. 서버가 허락하지 않으면 잠긴 상태로 둔다.
class Policy {
  Policy(this.settings);
  final Settings settings;
  Map<String, dynamic> perms = {};
  String name = '';
  // 처음 문구는 읽는 순간의 언어로 보여 준다(언어 설정을 읽기 전에 굳지 않게).
  String? _status;
  String get status => _status ?? T.s('관리 서버 미연결');
  set status(String v) => _status = v;

  bool get connected => settings.adminUrl.isNotEmpty && settings.accountToken.isNotEmpty;
  // 관리 서버가 계정을 통제할 때만 승인을 요구한다. 서버 미연결(단독 사용)이면 자유롭게 실행.
  bool get canRunProjects => !connected || perms['runProjects'] == true;
  bool get autoAppUpdate => perms['appUpdate'] == true;

  Uri _u(String p) => Uri.parse('${settings.adminUrl.replaceAll(RegExp(r'/$'), '')}$p');
  Map<String, String> get _h => {'content-type': 'application/json', 'authorization': 'Bearer ${settings.accountToken}'};

  Future<String> login(String url, String account, String password) async {
    settings.adminUrl = url.trim();
    final r = await http
        .post(_u('/api/login'), headers: {'content-type': 'application/json'}, body: jsonEncode({'account': account, 'password': password}))
        .timeout(const Duration(seconds: 15));
    final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
    if (r.statusCode != 200) throw Exception(j['error']);
    settings.account = account;
    settings.accountToken = j['token'] as String;
    settings.adminServerId = '${j['serverId'] ?? ''}';
    settings.adminKey = '${j['serverKey'] ?? ''}';
    // 관리자 PC 신원 검증용 루트 공개키 핀닝.
    // 처음이면 심어 두고, 이미 있는데 다르면 가짜 서버 의심 → 연결 거부.
    final root = '${j['rootKey'] ?? ''}';
    if (root.isNotEmpty) {
      if (settings.adminRootKey.isEmpty) {
        settings.adminRootKey = root;
      } else if (settings.adminRootKey != root) {
        throw Exception(T.s('이 관리 서버의 신원 키가 기존에 신뢰한 키와 다릅니다. 가짜 서버일 수 있어 연결을 멈췄습니다.'));
      }
    }
    _remember(settings.adminUrl);
    _rememberExtra(j);
    await settings.save();
    _apply(j);
    return T.s('{0} 계정으로 연결했습니다', [j['name']]);
  }

  void _remember(String url) {
    if (url.isEmpty) return;
    settings.adminKnownUrls = [url, ...settings.adminKnownUrls.where((u) => u != url)].take(6).toList();
  }

  void _rememberExtra(Map j) {
    final pub = '${j['publicUrl'] ?? ''}';
    if (pub.isNotEmpty && !settings.adminKnownUrls.contains(pub)) settings.adminKnownUrls.add(pub);
    final rv = '${j['rendezvous'] ?? ''}';
    if (rv.isNotEmpty) settings.adminRendezvous = rv;
  }

  /// IP가 바뀌어 연결이 끊기면 관리 서버를 다시 찾는다. 찾으면 true.
  Future<bool> rediscover() async {
    if (settings.adminServerId.isEmpty) return false;
    status = T.s('관리 서버 다시 찾는 중…');
    final u = await Discovery.find(
        current: settings.adminUrl, known: settings.adminKnownUrls, key: settings.adminKey,
        serverId: settings.adminServerId, rendezvousUrl: settings.adminRendezvous,
        rootPub: settings.adminRootKey, revoked: settings.adminRevoked.toSet());
    if (u == null) return false;
    settings.adminUrl = u;
    _remember(u);
    await settings.save();
    return true;
  }

  void _apply(Map j) {
    perms = (j['perms'] as Map).cast<String, dynamic>();
    name = '${j['name']}';
    settings.piiAllowed = (perms['piiProviders'] as List? ?? []).cast<String>();
    settings.frameMenus = FrameMenus.clean(perms['frameMenus']);
    status = T.s('{0} 계정 연결됨', [name]);
  }

  /// 서버의 최신 권한을 받아온다. 연결이 안 되면 개인정보 허용은 모두 잠근다.
  Future<void> sync() async {
    if (!connected) {
      settings.piiAllowed = [];
      return;
    }
    try {
      http.Response r;
      try {
        r = await http.get(_u('/api/me'), headers: _h).timeout(const Duration(seconds: 10));
      } catch (_) {
        if (!await rediscover()) rethrow;
        r = await http.get(_u('/api/me'), headers: _h).timeout(const Duration(seconds: 10));
      }
      if (r.statusCode == 200) {
        final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
        _apply(j);
        _rememberExtra(j);
        await settings.save();
      } else {
        settings.piiAllowed = [];
        status = T.s('관리 서버 인증 실패');
      }
    } catch (_) {
      settings.piiAllowed = [];
      status = T.s('관리 서버에 연결할 수 없음');
    }
  }

  /// 기능 개선 요청 보내기. 서버에 못 보내면 false (호출 쪽에서 나중에 다시 보냄).
  Future<bool> sendFeedback(String text, String device) async {
    if (!connected) return false;
    try {
      final r = await http.post(_u('/api/feedback'), headers: _h, body: jsonEncode({'text': text, 'device': device})).timeout(const Duration(seconds: 10));
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// 승인을 요청하고, 관리자가 결정할 때까지 기다린다 (최대 [wait]).
  Future<bool> requestAndWait(String type, String detail, {Duration wait = const Duration(minutes: 30), void Function(String)? onStatus}) async {
    if (!connected) throw Exception(T.s('관리 서버에 연결된 계정이 없습니다. 설정 → 관리 서버에서 로그인하세요.'));
    final r = await http.post(_u('/api/requests'), headers: _h, body: jsonEncode({'type': type, 'detail': detail}));
    final id = (jsonDecode(utf8.decode(r.bodyBytes)) as Map)['id'];
    onStatus?.call(T.s('관리자 승인을 기다리는 중입니다'));
    final end = DateTime.now().add(wait);
    while (DateTime.now().isBefore(end)) {
      await Future<void>.delayed(const Duration(seconds: 5));
      try {
        final s = await http.get(_u('/api/requests/$id'), headers: _h);
        final st = (jsonDecode(utf8.decode(s.bodyBytes)) as Map)['status'];
        if (st == 'approved') {
          await sync();
          return true;
        }
        if (st == 'denied') return false;
      } catch (_) {}
    }
    return false;
  }
}
