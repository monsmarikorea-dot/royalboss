import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'catalog.dart';
import 'incidents.dart';
import 'policy.dart';
import 'settings.dart';
import 'i18n.dart';

/// 관리 서버와 60~90초마다 주고받는다.
/// - 기기 상태 보고, 원격 명령 받기/실행/결과 보고
/// - 권한(개인정보 허용 등) 즉시 반영
/// - 관리 서버가 찾은 새 API 업체 소식 받기 → 키 화면 알림
/// - 연결이 끊기면(IP 변경 등) 관리 서버를 자동으로 다시 찾음
class Heartbeat {
  Heartbeat(this.settings, this.policy, this.catalog, {required this.onCommand, required this.status, this.onNews});
  final Settings settings;
  final Policy policy;
  final Catalog catalog;

  /// 원격 명령 실행. 결과 문자열을 돌려주고, 실패하면 예외.
  final Future<String> Function(String cmd, Map<String, dynamic> args) onCommand;
  final Map<String, dynamic> Function() status;
  final void Function(int added)? onNews;
  Timer? _t;
  int _fails = 0;
  String lastResult = '';

  String get deviceId {
    var id = settings.getString('deviceId');
    if (id == null || id.isEmpty) {
      id = '${Platform.localHostname}-${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}';
      settings.setString('deviceId', id);
    }
    return id;
  }

  void start() {
    _t?.cancel();
    _t = Timer.periodic(const Duration(seconds: 75), (_) => beat());
    Future<void>.delayed(const Duration(seconds: 3), beat);
  }

  void stop() => _t?.cancel();

  Future<void> beat() async {
    if (!policy.connected) return;
    await flushFeedback();
    try {
      final incidents = IncidentLog.snapshot();
      final r = await _post('/api/heartbeat', {
        'device': deviceId,
        'platform': Platform.operatingSystem,
        'newsSince': settings.getString('newsSince') ?? '',
        if (incidents.isNotEmpty) 'incidents': incidents,
        ...status(),
      });
      _fails = 0;
      if (r.statusCode == 200 && incidents.isNotEmpty) IncidentLog.sent(incidents);
      if (r.statusCode == 401) {
        policy.status = T.s('관리 서버 인증 실패 (다시 로그인 필요)');
        settings.piiAllowed = [];
        return;
      }
      final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
      // 권한 즉시 반영
      if (j['perms'] is Map) {
        policy.perms = (j['perms'] as Map).cast<String, dynamic>();
        settings.piiAllowed = (policy.perms['piiProviders'] as List? ?? []).cast<String>();
      }
      // 관리자 PC 신원: 루트 키는 비어 있을 때만 핀닝(이미 있으면 유지), 폐기목록은 갱신
      final rootKey = '${j['rootKey'] ?? ''}';
      if (rootKey.isNotEmpty && settings.adminRootKey.isEmpty) settings.adminRootKey = rootKey;
      if (j['revoked'] is List) settings.adminRevoked = (j['revoked'] as List).map((e) => '$e').toList();
      if (j['feedback'] is List) await settings.setString('feedback.server', jsonEncode(j['feedback']));
      // 관리자 서버가 공유하는 Ollama 모델(Free AI의 마지막 보루). 바뀌면 업체 목록을 다시 만든다.
      final shared = ((j['adminOllama'] as List?) ?? const []).map((e) => '$e').toList();
      if (shared.join('\n') != settings.adminOllamaModels.join('\n')) {
        settings.adminOllamaModels = shared;
        await catalog.load();
      }
      final pub = '${j['publicUrl'] ?? ''}';
      if (pub.isNotEmpty && !settings.adminKnownUrls.contains(pub)) settings.adminKnownUrls.add(pub);
      // 새 업체 소식
      final news = (j['providerNews'] as List?) ?? [];
      if (news.isNotEmpty) {
        final added = await catalog.receiveNews(news);
        final newest = news.map((n) => '${(n as Map)['found']}').reduce((a, b) => a.compareTo(b) > 0 ? a : b);
        await settings.setString('newsSince', newest);
        if (added > 0) onNews?.call(added);
      }
      // 원격 명령
      for (final c in ((j['commands'] as List?) ?? []).cast<Map>()) {
        var ok = true;
        String result;
        try {
          result = await onCommand('${c['cmd']}', ((c['args'] as Map?) ?? {}).cast<String, dynamic>());
        } catch (e) {
          ok = false;
          result = '$e';
        }
        lastResult = result;
        await _post('/api/ack', {'id': c['id'], 'ok': ok, 'result': result});
      }
      await settings.save();
    } catch (_) {
      // 끊김: 두 번 연속 실패하면 관리 서버를 다시 찾는다 (IP 변경 대응)
      if (++_fails >= 2 && await policy.rediscover()) {
        _fails = 0;
        await beat();
      } else {
        policy.status = T.s('관리 서버에 연결할 수 없음 (자동으로 계속 찾는 중)');
      }
    }
  }

  /// 못 보낸 개선 요청을 다시 보낸다 (오프라인에서 적어도 사라지지 않음).
  Future<void> flushFeedback() async {
    final pending = (jsonDecode(settings.getString('feedback.pending') ?? '[]') as List).cast<Map>();
    if (pending.isEmpty) return;
    final left = <Map>[];
    for (final f in pending) {
      if (!await policy.sendFeedback('${f['text']}', deviceId)) left.add(f);
    }
    await settings.setString('feedback.pending', jsonEncode(left));
  }

  Future<http.Response> _post(String path, Map<String, dynamic> body) => http
      .post(Uri.parse('${settings.adminUrl.replaceAll(RegExp(r'/$'), '')}$path'),
          headers: {'content-type': 'application/json', 'authorization': 'Bearer ${settings.accountToken}'}, body: jsonEncode(body))
      .timeout(const Duration(seconds: 15));
}
