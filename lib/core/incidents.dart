import 'dart:convert';

import 'settings.dart';

/// 클라이언트 문제 기록(정지·멈춤·오류·잘못된 동작).
///
/// 같은 문제는 하나로 묶어(서명 sig) 횟수만 올리고, 관리 서버에 연결돼 있으면 다음 보고 때
/// 함께 보낸다 → 관리자 메뉴 '클라이언트 로그'에 뜨고, 패치 대기열에 올라 다음 패치에서 고친다.
/// 못 보낸 기록은 기기에 남겨 뒀다가 다시 보낸다. 개인정보·키가 안 섞이게 숫자·경로·긴 토큰은 지운다.
class IncidentLog {
  IncidentLog._();
  static Settings? _settings;
  static final List<Map<String, dynamic>> pending = [];
  static String version = '';
  static int build = 0;
  static const maxPending = 50;

  static void init(Settings s, {required String appVersion, required int appBuild}) {
    _settings = s;
    version = appVersion;
    build = appBuild;
    pending.clear();
    try {
      final raw = s.getString('incidents.pending');
      if (raw != null && raw.isNotEmpty) {
        pending.addAll((jsonDecode(raw) as List).map((e) => (e as Map).cast<String, dynamic>()));
      }
    } catch (_) {}
  }

  /// 같은 문제를 하나로 묶기 위한 정규화: 숫자·16진수·경로·따옴표 속 값을 지운다.
  static String normalize(String message) {
    var m = message.split('\n').first;
    m = m.replaceAll(RegExp(r'''(['"]).*?\1'''), '"…"');
    m = m.replaceAll(RegExp(r'[A-Za-z]:\\[^\s]+|/[^\s]*/[^\s]+'), '<path>');
    m = m.replaceAll(RegExp(r'\b[0-9a-fA-F]{8,}\b'), '<id>');
    m = m.replaceAll(RegExp(r'\d+'), '#');
    return m.length > 160 ? m.substring(0, 160) : m;
  }

  static String signature(String kind, String message) {
    final n = normalize(message);
    var h = 0x811c9dc5;
    for (final c in utf8.encode('$kind|$n')) {
      h = ((h ^ c) * 0x01000193) & 0xffffffff;
    }
    return '$kind-${h.toRadixString(16).padLeft(8, '0')}';
  }

  /// kind: crash(비정상 종료) · hang(화면 멈춤) · stall(작업이 끝나지 않음) · error(오류) · misbehave(잘못된 동작)
  static void record(String kind, String message) {
    final sig = signature(kind, message);
    final now = DateTime.now().toIso8601String();
    final hit = pending.where((e) => e['sig'] == sig).toList();
    if (hit.isNotEmpty) {
      hit.first
        ..['count'] = ((hit.first['count'] as num?)?.toInt() ?? 1) + 1
        ..['last'] = now;
    } else {
      pending.add({
        'sig': sig, 'kind': kind, 'message': normalize(message),
        'version': version, 'build': build, 'count': 1, 'first': now, 'last': now,
      });
      if (pending.length > maxPending) pending.removeAt(0);
    }
    _persist();
  }

  /// 보낼 묶음을 꺼낸다(성공하면 [sent], 실패하면 그대로 둔다).
  static List<Map<String, dynamic>> snapshot() => [for (final e in pending) Map<String, dynamic>.of(e)];

  static void sent(List<Map<String, dynamic>> batch) {
    final sigs = batch.map((e) => e['sig']).toSet();
    pending.removeWhere((e) => sigs.contains(e['sig']));
    _persist();
  }

  static void _persist() {
    try {
      _settings?.setString('incidents.pending', jsonEncode(pending));
    } catch (_) {}
  }
}

/// 화면 멈춤 감시: 주기 타이머가 예정보다 크게 늦게 돌면 그동안 앱이 멈춰 있었던 것이다.
/// (PC 절전에서 깨어난 경우는 훨씬 길게 벌어지므로 멈춤으로 치지 않는다.)
class HangWatch {
  HangWatch({this.period = const Duration(seconds: 2), this.threshold = const Duration(seconds: 5)});
  final Duration period;
  final Duration threshold;
  DateTime _last = DateTime.now();

  /// 타이머가 돌 때마다 부른다. 멈춤으로 판단하면 멈춘 시간(초)을, 아니면 null.
  int? tick([DateTime? now]) {
    final n = now ?? DateTime.now();
    final late = n.difference(_last) - period;
    _last = n;
    if (late >= threshold && late < const Duration(minutes: 5)) return late.inSeconds;
    return null;
  }
}
