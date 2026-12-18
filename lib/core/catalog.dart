import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import 'models.dart';
import 'settings.dart';

/// 업체 목록. 매일 갱신되는 공개 목록(awesome-freellm-apis)에서 업체명·주소·키 발급 링크를 읽는다.
class Catalog {
  Catalog(this.settings);
  final Settings settings;

  static const sourceUrl =
      'https://raw.githubusercontent.com/open-free-llm-api/awesome-freellm-apis/HEAD/README.md';

  final List<Provider> providers = [];
  DateTime? lastUpdate;
  Timer? _timer;

  /// 유료·우선 AI 3종.
  static List<Provider> premium() => [
        Provider(
          id: 'claude', name: 'Claude', kind: ApiKind.anthropic, tier: Tier.premium,
          baseUrl: 'https://api.anthropic.com/v1',
          keyUrl: 'https://console.anthropic.com/settings/keys',
          models: ['claude-opus-5-5', 'claude-sonnet-5-5', 'claude-haiku-5-5'], quality: 100,
        ),
        Provider(
          id: 'chatgpt', name: 'ChatGPT', tier: Tier.premium,
          baseUrl: 'https://api.openai.com/v1', keyUrl: 'https://platform.openai.com/api-keys',
          models: [], quality: 98,
        ),
        Provider(
          id: 'gemini', name: 'Gemini', tier: Tier.premium,
          baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
          keyUrl: 'https://aistudio.google.com/app/apikey', models: [], quality: 96,
        ),
      ];

  /// 키 없이 바로 연결되는 무료 업체.
  static List<Provider> keyless() => [
        Provider(
          id: 'ovh', name: 'OVHcloud AI Endpoints', tier: Tier.keyless,
          baseUrl: 'https://oai.endpoints.kepler.ai.cloud.ovh.net/v1',
          keyUrl: 'https://www.ovhcloud.com/en/public-cloud/ai-endpoints/catalog/',
          note: '모델마다 IP당 분당 2회', quality: 40,
        ),
        Provider(
          id: 'kilo', name: 'Kilo Gateway', tier: Tier.keyless,
          baseUrl: 'https://ai-gateway.kilo.ai/api/v1', keyUrl: 'https://app.kilo.ai/profile',
          note: 'IP당 시간당 200회, :free 모델', quality: 45,
        ),
        Provider(
          id: 'aihorde', name: 'AI Horde', tier: Tier.keyless,
          baseUrl: 'https://oai.aihorde.net/v1', keyUrl: 'https://aihorde.net/register',
          anonKey: '0000000000', note: '자원봉사 서버, 느릴 수 있음', quality: 20,
        ),
        Provider(
          id: 'pollinations', name: 'Pollinations', tier: Tier.keyless,
          baseUrl: 'https://text.pollinations.ai/openai', keyUrl: 'https://auth.pollinations.ai',
          note: '정책이 자주 바뀜', quality: 25,
        ),
      ];

  static String slug(String name) =>
      name.toLowerCase().replaceAll(RegExp(r'\(.*?\)'), '').trim().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');

  /// README 마크다운 → 키 넣는 무료 업체 목록.
  static List<Provider> parse(String md) {
    final map = <String, Provider>{};
    final href = RegExp(r'href="([^"]+)"');
    final code = RegExp(r'`([^`]+)`');
    var section = '';
    String? owner;
    String strip(String s) => s.replaceAll(RegExp(r'<[^>]+>'), '').replaceAll('`', '').replaceAll('**', '').trim();
    Provider get(String name) => map.putIfAbsent(
        name, () => Provider(id: slug(name), name: name, baseUrl: '', tier: Tier.keyed, quality: 60));

    for (final raw in md.split('\n')) {
      final line = raw.trim();
      if (line.startsWith('## ')) {
        section = line.toLowerCase();
        owner = null;
        continue;
      }
      if (!line.startsWith('|') || line.startsWith('|---')) continue;
      var s = line.substring(1);
      if (s.endsWith('|')) s = s.substring(0, s.length - 1);
      final c = s.split('|').map((e) => e.trim()).toList();
      if (c.length < 3) continue;
      final first = strip(c[0]);
      if (first == 'Provider' || first == 'Model' || first == 'Tool') continue;

      if (section.contains('quick reference') && c.length >= 4) {
        final p = get(first);
        final m = code.firstMatch(c[1]);
        if (m != null) p.baseUrl = m.group(1)!;
        final h = href.firstMatch(c[2]);
        if (h != null) p.keyUrl = h.group(1)!;
        p.note = strip(c[3]);
      } else if (section.contains('provider directory') && c.length >= 6) {
        final p = get(first);
        final h = href.firstMatch(c[5]);
        if (h != null && p.keyUrl.isEmpty) p.keyUrl = h.group(1)!;
        final n = int.tryParse(strip(c[1]));
        if (n != null) p.quality = (50 + n).clamp(50, 90);
      } else if (section.contains('best free models')) {
        final o = first.isNotEmpty ? first : owner;
        if (o == null) continue;
        owner = o;
        final m = code.firstMatch(c[2]);
        if (m != null) {
          final p = get(o);
          if (p.models.length < 5 && !p.models.contains(m.group(1))) p.models.add(m.group(1)!);
        }
      }
    }
    final out = <Provider>[];
    for (final p in map.values) {
      final n = p.name.toLowerCase();
      if (n.contains('gemini')) continue; // 유료·우선 Gemini로 합침
      if (n.contains('cohere')) p.baseUrl = 'https://api.cohere.ai/compatibility/v1';
      if (n.contains('cloudflare')) continue; // 계정 ID가 필요해 자동 연결 불가
      if (p.baseUrl.isEmpty || !p.baseUrl.startsWith('http')) continue;
      out.add(p);
    }
    return out;
  }

  // ───── 관리 서버가 찾아준 새 업체 ─────
  /// 관리 서버가 알려줬지만 아직 사용자가 누르지 않은 새 업체 (알림 배지).
  List<Provider> get news => _readList('catalog.news');

  /// 알림을 눌러 목록에 추가된 업체.
  List<Provider> get extra => _readList('catalog.extra');
  Set<String> get newIds => (settings.getString('catalog.newIds') ?? '').split('\n').where((e) => e.isNotEmpty).toSet();

  List<Provider> _readList(String k) {
    try {
      return [for (final j in (jsonDecode(settings.getString(k) ?? '[]') as List)) Provider.fromJson((j as Map).cast<String, dynamic>())];
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeList(String k, List<Provider> l) => settings.setString(k, jsonEncode(l.map((p) => p.toJson()).toList()));

  /// 관리 서버 소식을 받는다. 이미 있는 업체는 빼고 새 것만 알림에 쌓는다. 새로 생긴 수를 돌려준다.
  Future<int> receiveNews(List<dynamic> raw) async {
    final have = {...providers.map((p) => p.id), ...news.map((p) => p.id)};
    final add = <Provider>[];
    for (final j in raw) {
      try {
        final p = Provider.fromJson((j as Map).cast<String, dynamic>());
        if (p.baseUrl.startsWith('https://') && have.add(p.id)) add.add(p);
      } catch (_) {}
    }
    if (add.isNotEmpty) await _writeList('catalog.news', [...news, ...add]);
    return add.length;
  }

  /// 알림을 누르면: 새 업체를 목록에 넣고 "새로" 표시 → 키·모델 화면에서 바로 키 등록.
  Future<List<Provider>> acceptNews() async {
    final n = news;
    if (n.isEmpty) return [];
    final ex = extra;
    final ids = ex.map((p) => p.id).toSet();
    await _writeList('catalog.extra', [...ex, ...n.where((p) => ids.add(p.id))]);
    await settings.setString('catalog.newIds', {...newIds, ...n.map((p) => p.id)}.join('\n'));
    await _writeList('catalog.news', []);
    await load();
    return n;
  }

  /// 사용자 정의 업체 (LM Studio, Ollama, vLLM, 사내 서버 등 OpenAI 호환 주소).
  List<Provider> get custom => _readList('catalog.custom');

  Future<Provider> addCustom(String name, String baseUrl, {bool needsKey = false}) async {
    final url = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (!RegExp(r'^https?://').hasMatch(url)) throw FormatException('http:// 또는 https:// 주소를 넣어 주세요');
    final p = Provider(id: 'custom-${slug(name)}', name: name.trim(), baseUrl: url, tier: needsKey ? Tier.keyed : Tier.keyless, note: '사용자 추가', quality: 60);
    await _writeList('catalog.custom', [...custom.where((x) => x.id != p.id), p]);
    await load();
    return p;
  }

  Future<void> removeCustom(String id) async {
    await _writeList('catalog.custom', custom.where((x) => x.id != id).toList());
    await load();
  }

  /// 완성된 Provider 여러 개를 업체 목록에 등록한다 (로컬 AI 자동 탐지 등).
  /// 같은 id 는 새 정보로 교체한다.
  Future<void> addProviders(Iterable<Provider> ps) async {
    final ids = ps.map((p) => p.id).toSet();
    await _writeList('catalog.custom', [...custom.where((x) => !ids.contains(x.id)), ...ps]);
    await load();
  }

  /// 키를 등록하거나 사용자가 확인하면 "새로" 표시를 지운다.
  Future<void> markSeen(String id) async {
    await settings.setString('catalog.newIds', (newIds..remove(id)).join('\n'));
    byId(id)?.isNew = false;
  }

  Future<void> load() async {
    String? md = settings.getString('catalog.md');
    md ??= await rootBundle.loadString('assets/catalog_snapshot.md');
    final known = (settings.getString('catalog.known') ?? '').split('\n').toSet();
    providers
      ..clear()
      ..addAll(premium())
      ..addAll(parse(md))
      ..addAll(keyless());
    final have = providers.map((p) => p.id).toSet();
    for (final p in [...extra, ...custom]) {
      if (have.add(p.id)) providers.add(p);
    }
    for (final p in providers) {
      p.isNew = (known.length > 1 && !known.contains(p.id)) || newIds.contains(p.id);
      final chosen = settings.model[p.id];
      if (chosen != null && chosen.isNotEmpty && !p.models.contains(chosen)) p.models.insert(0, chosen);
    }
    final ts = settings.getString('catalog.updated');
    lastUpdate = ts == null ? null : DateTime.tryParse(ts);
  }

  /// 최초 실행 1분 안 + 이후 24시간마다 자동 갱신.
  void startAutoRefresh(void Function() onChange) {
    final due = lastUpdate == null || DateTime.now().difference(lastUpdate!) > const Duration(hours: 24);
    if (due) {
      Future<void>.delayed(const Duration(seconds: 5), () async {
        if (await refresh()) onChange();
      });
    }
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(hours: 1), (_) async {
      if (lastUpdate == null || DateTime.now().difference(lastUpdate!) > const Duration(hours: 24)) {
        if (await refresh()) onChange();
      }
    });
  }

  Future<bool> refresh() async {
    try {
      final r = await http.get(Uri.parse(sourceUrl)).timeout(const Duration(seconds: 30));
      if (r.statusCode != 200) return false;
      final md = utf8.decode(r.bodyBytes);
      if (parse(md).length < 5) return false; // 형식이 바뀌면 이전 목록 유지
      await settings.setString('catalog.known', providers.map((p) => p.id).join('\n'));
      await settings.setString('catalog.md', md);
      await settings.setString('catalog.updated', DateTime.now().toIso8601String());
      await load();
      return true;
    } catch (_) {
      return false;
    }
  }

  Provider? byId(String id) {
    for (final p in providers) {
      if (p.id == id) return p;
    }
    return null;
  }

  Provider? byName(String text) {
    final t = text.toLowerCase();
    for (final p in providers) {
      if (t.contains(p.name.toLowerCase()) || t.contains(p.id)) return p;
    }
    return null;
  }
}
