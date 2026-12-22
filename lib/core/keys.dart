import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'guard.dart';

/// API 키는 기기 보안 저장소(안드로이드 Keystore, 윈도우 DPAPI)에만 둔다.
class KeyStore {
  static const _s = FlutterSecureStorage();
  static final Map<String, String> _cache = {};

  /// 리눅스에서 키링(Secret Service)이 없으면 보안 저장소가 앱을 강제 종료시키므로 메모리에만 둔다.
  static bool get _usable => !Platform.isLinux || (Platform.environment['DBUS_SESSION_BUS_ADDRESS'] ?? '').isNotEmpty;

  static Future<void> loadAll() async {
    if (!_usable) return;
    try {
      // 보안 저장소가 응답하지 않아도(잠긴 키링 등) 앱 시작이 멈추지 않게 5초 제한
      final all = await _s.readAll().timeout(const Duration(seconds: 5));
      _cache
        ..clear()
        ..addAll(all);
    } catch (_) {}
  }

  static String get(String providerId) => Guard.I.safeToRunSensitive ? (_cache['key.$providerId'] ?? '') : '';
  static bool has(String providerId) => keysFor(providerId).isNotEmpty;

  /// 업체당 키 풀: 한 업체에 여러 키를 넣어 두면, 한 키가 429(한도)에 걸려도
  /// 다음 키로 자동 전환한다 (사용자가 키를 수동 교체하지 않아도 됨 — 경쟁앱 불만).
  /// 기본 키(`key.id`)가 맨 앞, 추가 키(`keypool.id`, 줄바꿈 구분)가 뒤.
  static List<String> keysFor(String providerId) {
    if (!Guard.I.safeToRunSensitive) return const [];
    final out = <String>[];
    final primary = _cache['key.$providerId'] ?? '';
    if (primary.isNotEmpty) out.add(primary);
    for (final k in (_cache['keypool.$providerId'] ?? '').split('\n')) {
      final v = k.trim();
      if (v.isNotEmpty && !out.contains(v)) out.add(v);
    }
    return out;
  }

  static int keyCount(String providerId) => keysFor(providerId).length;

  /// 풀에 키 추가 (기본 키가 없으면 기본 키로).
  static Future<void> addKey(String providerId, String key) async {
    final v = key.trim();
    if (v.isEmpty) return;
    if ((_cache['key.$providerId'] ?? '').isEmpty) {
      await put(providerId, v);
      return;
    }
    final pool = (_cache['keypool.$providerId'] ?? '').split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (v == _cache['key.$providerId'] || pool.contains(v)) return;
    pool.add(v);
    await _putRaw('keypool.$providerId', pool.join('\n'));
  }

  /// 키 하나 제거 (기본 키면 풀의 첫 키를 기본으로 올림).
  static Future<void> removeKey(String providerId, String key) async {
    final v = key.trim();
    var pool = (_cache['keypool.$providerId'] ?? '').split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (_cache['key.$providerId'] == v) {
      final next = pool.isNotEmpty ? pool.removeAt(0) : '';
      await put(providerId, next);
      await _putRaw('keypool.$providerId', pool.join('\n'));
    } else if (pool.contains(v)) {
      pool = pool.where((e) => e != v).toList();
      await _putRaw('keypool.$providerId', pool.join('\n'));
    }
  }

  static Future<void> _putRaw(String storeKey, String value) async {
    if (!_usable) {
      value.isEmpty ? _cache.remove(storeKey) : _cache[storeKey] = value;
      return;
    }
    if (value.isEmpty) {
      _cache.remove(storeKey);
      await _s.delete(key: storeKey);
    } else {
      _cache[storeKey] = value;
      await _s.write(key: storeKey, value: value).timeout(const Duration(seconds: 5));
    }
  }

  static Future<void> put(String providerId, String key) async {
    final v = key.trim();
    if (!_usable) {
      v.isEmpty ? _cache.remove('key.$providerId') : _cache['key.$providerId'] = v;
      return;
    }
    if (v.isEmpty) {
      _cache.remove('key.$providerId');
      await _s.delete(key: 'key.$providerId');
    } else {
      _cache['key.$providerId'] = v;
      await _s.write(key: 'key.$providerId', value: v).timeout(const Duration(seconds: 5));
    }
  }

  /// .env 붙여넣기로 여러 키를 한 번에 가져온다. 예) GROQ_API_KEY=gsk_...  → groq
  /// [ids]는 알고 있는 업체 id 목록. 돌려주는 값: 저장한 업체 id들.
  static Future<List<String>> importEnv(String text, Iterable<String> ids) async {
    final saved = <String>[];
    for (final line in text.split(RegExp(r'\r?\n'))) {
      final m = RegExp(r'''^\s*(?:export\s+)?([A-Za-z0-9_]+)\s*=\s*["']?([^"'\s#]+)''').firstMatch(line);
      if (m == null) continue;
      final name = m.group(1)!.toLowerCase().replaceAll(RegExp(r'_?(api_?)?key$'), '').replaceAll('_', '-');
      final value = m.group(2)!;
      String? id;
      for (final i in ids) {
        if (i == name || i.replaceAll('-', '') == name.replaceAll('-', '') || i.startsWith(name)) {
          id = i;
          break;
        }
      }
      id ??= detectProvider(value);
      if (id != null && ids.contains(id)) {
        await put(id, value);
        saved.add(id);
      }
    }
    return saved;
  }

  /// .env 형식으로 내보내기 (사용자가 직접 확인한 뒤에만 부름).
  static String exportEnv(Iterable<String> ids) => [
        for (final id in ids)
          if (has(id)) '${id.toUpperCase().replaceAll('-', '_')}_API_KEY=${get(id)}',
      ].join('\n');

  /// 붙여넣은 키 모양으로 업체를 알아낸다.
  static String? detectProvider(String key) {
    final k = key.trim();
    if (k.startsWith('freellmapi-')) return 'freellmapi';
    if (k.startsWith('sk-ant-')) return 'claude';
    if (k.startsWith('sk-or-')) return 'openrouter';
    if (k.startsWith('gsk_')) return 'groq';
    if (k.startsWith('AIza')) return 'gemini';
    if (k.startsWith('nvapi-')) return 'nvidia-nim';
    if (k.startsWith('csk-')) return 'cerebras';
    if (k.startsWith('xai-')) return 'grok-xai';
    if (k.startsWith('hf_')) return 'huggingface';
    if (k.startsWith('sk-proj-') || k.startsWith('sk-')) return 'chatgpt';
    return null;
  }

  static final keyPattern = RegExp(
      r'(freellmapi-[A-Za-z0-9_\-]{8,}|sk-ant-[A-Za-z0-9_\-]{20,}|sk-or-[A-Za-z0-9_\-]{20,}|sk-proj-[A-Za-z0-9_\-]{20,}|sk-[A-Za-z0-9_\-]{20,}|gsk_[A-Za-z0-9]{20,}|AIza[A-Za-z0-9_\-]{30,}|nvapi-[A-Za-z0-9_\-]{20,}|csk-[A-Za-z0-9]{20,}|xai-[A-Za-z0-9]{20,}|hf_[A-Za-z0-9]{20,})');
}
