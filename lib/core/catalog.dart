import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import 'frame.dart';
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

  /// AI 프레임이 직접 관리하는 업체: 메이저 3사의 CLI(구독), FreeLLMAPI, 관리자 서버 Ollama.
  /// 키·모델 화면과 예전 자동 라우팅에는 나오지 않고, 프레임을 골랐을 때만 쓰인다.
  static List<Provider> frameProviders(Settings s) => [
        Provider(id: 'cli-claude', name: 'Claude Code', kind: ApiKind.cli, tier: Tier.premium, baseUrl: '', quality: 100),
        Provider(id: 'cli-codex', name: 'OpenAI Codex', kind: ApiKind.cli, tier: Tier.premium, baseUrl: '', quality: 98),
        Provider(id: 'cli-gemini', name: 'Gemini CLI', kind: ApiKind.cli, tier: Tier.premium, baseUrl: '', quality: 96),
        Provider(
            id: 'freellmapi', name: 'FreeLLMapi', tier: Tier.keyed, quality: 70,
            baseUrl: '${s.freeLlmApiUrl.replaceAll(RegExp(r'/+$'), '')}/v1',
            keyUrl: 'https://github.com/tashfeenahmed/freellmapi', models: ['auto']),
        if (s.adminOllamaModels.isNotEmpty && s.adminUrl.isNotEmpty)
          Provider(
              id: 'admin-ollama', name: '관리자 서버 Ollama', tier: Tier.keyed, quality: 50,
              baseUrl: '${s.adminUrl.replaceAll(RegExp(r'/+$'), '')}/api/ollama/v1', models: [...s.adminOllamaModels]),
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

  /// 키는 필요하지만 **신용카드 없이**(무료 가입/전화 인증만) 발급되는 공식·합법 OpenAI 호환 업체.
  /// 사용자 요구(카드 불요 업체 확대)에 맞춰 스냅샷에 base URL이 없어 빠지던 유명 업체를 보강한다.
  /// 모두 신용카드 불요. 리서치(dev.to 2026-05, 각 공식 문서) 기준.
  static List<Provider> keyedNoCard() => [
        Provider(id: 'cerebras', name: 'Cerebras', baseUrl: 'https://api.cerebras.ai/v1',
            keyUrl: 'https://cloud.cerebras.ai/platform', signup: 'registration', quality: 72,
            models: ['gpt-oss-120b', 'llama-3.3-70b'], note: '초고속 추론, 카드 불요'),
        Provider(id: 'sambanova', name: 'SambaNova', baseUrl: 'https://api.sambanova.ai/v1',
            keyUrl: 'https://cloud.sambanova.ai/apis', signup: 'registration', quality: 70,
            note: '무료 가입, 카드 불요'),
        Provider(id: 'github-models', name: 'GitHub Models', baseUrl: 'https://models.github.ai/inference',
            keyUrl: 'https://github.com/settings/tokens', signup: 'registration', quality: 74,
            note: 'GitHub 계정 토큰, 카드 불요'),
        Provider(id: 'huggingface', name: 'HuggingFace Inference', baseUrl: 'https://router.huggingface.co/v1',
            keyUrl: 'https://huggingface.co/settings/tokens', signup: 'registration', quality: 66,
            note: '여러 백엔드 라우팅, 카드 불요'),
        Provider(id: 'nvidia-nim', name: 'NVIDIA NIM', baseUrl: 'https://integrate.api.nvidia.com/v1',
            keyUrl: 'https://build.nvidia.com/settings/api-keys', signup: 'phone', quality: 73,
            note: '전화 인증, 카드 불요'),
        Provider(id: 'modelscope', name: 'ModelScope', baseUrl: 'https://api-inference.modelscope.cn/v1',
            keyUrl: 'https://modelscope.cn/my/myaccesstoken', signup: 'registration', quality: 64, region: 'cn',
            note: '가입만, 카드 불요'),
        Provider(id: 'siliconflow', name: 'SiliconFlow', baseUrl: 'https://api.siliconflow.cn/v1',
            keyUrl: 'https://cloud.siliconflow.cn/account/ak', signup: 'registration', quality: 63, region: 'cn',
            note: '가입만, 카드 불요'),
        Provider(id: 'chutes', name: 'Chutes', baseUrl: 'https://llm.chutes.ai/v1',
            keyUrl: 'https://chutes.ai/', signup: 'registration', quality: 60, note: '가입만, 카드 불요'),
      ];

  /// 생성형 미디어(만들기) 업체 — 이미지·작곡/음악·동영상·3D·애니메이션.
  /// 이미지는 키 없이 바로 되는 곳이 있어 설치 즉시 생성 가능. 나머지는 카드 없는 무료 토큰(HuggingFace)만.
  /// 모두 합법·공식. 종목별로 2개 이상 두어 하나가 한도에 걸리면 같은 종목 안에서 자동 전환.
  static List<Provider> mediaProviders() => [
        // 이미지 (키리스 2 + 무료토큰 1) — 설치 즉시 그림 생성
        Provider(id: 'pollinations-image', name: 'Pollinations 이미지', tier: Tier.keyless, modality: 'image',
            baseUrl: 'https://image.pollinations.ai', keyUrl: 'https://pollinations.ai',
            models: ['flux', 'turbo'], quality: 42, note: '키 없이 바로 이미지 생성'),
        Provider(id: 'aihorde-image', name: 'AI Horde 이미지', tier: Tier.keyless, modality: 'image',
            baseUrl: 'https://stablehorde.net/api/v2', anonKey: '0000000000', keyUrl: 'https://aihorde.net/register',
            models: ['stable_diffusion'], quality: 30, note: '익명 공용 키, 자원봉사 서버(느릴 수 있음)'),
        Provider(id: 'hf-image', name: 'HuggingFace 이미지(FLUX·SD)', modality: 'image', signup: 'registration',
            baseUrl: 'https://router.huggingface.co', keyUrl: 'https://huggingface.co/settings/tokens',
            models: ['black-forest-labs/FLUX.1-schnell', 'stabilityai/stable-diffusion-xl-base-1.0'],
            quality: 56, note: '무료 토큰(카드 불요)'),
        // 작곡/음악
        Provider(id: 'hf-music', name: 'HuggingFace 작곡·음악(MusicGen)', modality: 'music', signup: 'registration',
            baseUrl: 'https://router.huggingface.co', keyUrl: 'https://huggingface.co/settings/tokens',
            models: ['facebook/musicgen-small'], quality: 50, note: '무료 토큰(카드 불요)'),
        // 동영상
        Provider(id: 'hf-video', name: 'HuggingFace 동영상(SVD)', modality: 'video', signup: 'registration',
            baseUrl: 'https://router.huggingface.co', keyUrl: 'https://huggingface.co/settings/tokens',
            models: ['stabilityai/stable-video-diffusion-img2vid-xt'], quality: 48, note: '무료 토큰(카드 불요)'),
        // 3D 모델링
        Provider(id: 'hf-3d', name: 'HuggingFace 3D 모델링(TripoSR)', modality: '3d', signup: 'registration',
            baseUrl: 'https://router.huggingface.co', keyUrl: 'https://huggingface.co/settings/tokens',
            models: ['stabilityai/TripoSR'], quality: 46, note: '무료 토큰(카드 불요)'),
        // 애니메이션
        Provider(id: 'hf-anim', name: 'HuggingFace 애니메이션(AnimateDiff)', modality: 'animation', signup: 'registration',
            baseUrl: 'https://router.huggingface.co', keyUrl: 'https://huggingface.co/settings/tokens',
            models: ['guoyww/animatediff-motion-adapter-v1-5-2'], quality: 46, note: '무료 토큰(카드 불요)'),
      ];

  static String slug(String name) =>
      name.toLowerCase().replaceAll(RegExp(r'\(.*?\)'), '').trim().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');

  /// README 마크다운 → 키 넣는 무료 업체 목록.
  /// 'Credit Card?' 열 값을 가입 방식으로 분류한다.
  /// 신용카드가 필요하면 'card'(→ 기본 제외), 전화인증 'phone', 간단가입 'registration', 그 외 'none'.
  static String signupOf(String raw) {
    final v = raw.toLowerCase();
    if (v.contains('card') || v.contains('credit') || v.contains('카드') || v.contains('payment') || v.contains('billing')) {
      return v.contains('no') ? 'none' : 'card';
    }
    if (v.contains('phone') || v.contains('전화') || v.contains('sms')) return 'phone';
    if (v.contains('regist') || v.contains('sign') || v.contains('account') || v.contains('가입')) return 'registration';
    return 'none';
  }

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
        p.signup = signupOf(strip(c[2])); // 'Credit Card?' 열 → 가입 방식(카드 필요 여부)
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
    for (final p in [...keyedNoCard(), ...mediaProviders(), ...extra, ...custom, ...frameProviders(settings)]) {
      if (have.add(p.id)) providers.add(p);
    }
    // 카드(신용카드) 입력이 필요한 무료 키 발급 업체는 제외한다. 단 메이저 3개사는 예외로 유지.
    const major3 = {'claude', 'chatgpt', 'gemini'};
    providers.removeWhere((p) => p.requiresCard && !major3.contains(p.id));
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

  /// 키·모델 화면에 보일 업체(프레임이 직접 관리하는 업체는 뺀다).
  List<Provider> get listed => providers.where((p) => !AiFrame.managed(p.id)).toList();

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
