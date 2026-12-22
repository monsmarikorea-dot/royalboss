import 'dart:convert';

import 'package:http/http.dart' as http;

import 'keys.dart';
import 'models.dart';
import 'router.dart';
import 'i18n.dart';

/// 생성 결과: 이미지/음악/영상 등. kind=url(바로 열 수 있는 주소)·bytes(받은 파일)·text(안내).
class MediaResult {
  MediaResult({
    required this.ok,
    this.provider = '',
    this.model = '',
    this.kind = 'text',
    this.url = '',
    this.bytes,
    this.contentType = '',
    this.text = '',
  });
  final bool ok;
  final String provider;
  final String model;
  final String kind; // url | bytes | text
  final String url;
  final List<int>? bytes;
  final String contentType;
  final String text;
}

/// 생성형 미디어(만들기) 호출 레이어.
/// 종목(modality)에 맞는 업체를 순서대로 시도하고, 하나가 한도/장애면 **같은 종목** 다음 업체로 자동 전환한다.
class MediaGen {
  MediaGen(this.router, {http.Client? client}) : _c = client ?? http.Client();
  final LlmRouter router;
  final http.Client _c;

  /// 사람 말에서 종목을 알아낸다. (명령 파서와 공유)
  static String? modalityOf(String low) {
    if (RegExp(r'이미지|그림|사진|일러스트|image|picture|draw|logo|로고').hasMatch(low)) return 'image';
    if (RegExp(r'작곡|음악|노래|비트|멜로디|music|song|audio|사운드').hasMatch(low)) return 'music';
    if (RegExp(r'동영상|영상|비디오|video|movie|클립').hasMatch(low)) return 'video';
    if (RegExp(r'3d|삼디|모델링|모델 ?만들|mesh|메시').hasMatch(low)) return '3d';
    if (RegExp(r'애니|animation|animate|움직이는').hasMatch(low)) return 'animation';
    return null;
  }

  /// 키 없이 바로 쓰는 Pollinations 이미지 주소 (이 주소 자체가 생성된 이미지).
  static String pollinationsUrl(String prompt, {String model = 'flux'}) =>
      'https://image.pollinations.ai/prompt/${Uri.encodeComponent(prompt)}?model=$model&nologo=true';

  /// 종목에 등록된, 지금 쓸 수 있는 업체 수 (0이면 안내).
  int usable(String modality) => router.usableCount(modality);

  Future<MediaResult> generate(String modality, String prompt, {void Function(String)? onStatus}) async {
    final ps = router.mediaOrdered(modality);
    if (ps.isEmpty) {
      return MediaResult(
        ok: false,
        text: T.s('아직 "{0}" 종목에 연결된 업체가 없습니다. "업데이트 검색"으로 찾거나 키를 등록해 주세요.', [modality]),
      );
    }
    final tried = <String>[];
    for (final p in ps) {
      final why = router.skipReason(p);
      if (why != null) {
        onStatus?.call(T.s('{0}: {1} → 같은 종목 다음 업체로', [p.name, why]));
        continue;
      }
      tried.add(p.name);
      try {
        final r = await _one(p, prompt);
        if (r.ok) {
          onStatus?.call(T.s('{0}로 생성했습니다.', [p.name]));
          return r;
        }
        onStatus?.call(T.s('{0}: {1} → 다음 업체로', [p.name, r.text.isEmpty ? T.s('실패') : r.text]));
      } catch (e) {
        onStatus?.call(T.s('{0} 오류: {1} → 다음 업체로', [p.name, e]));
      }
    }
    return MediaResult(
      ok: false,
      text: tried.isEmpty
          ? T.s('"{0}" 종목 업체가 모두 한도에 걸려 있습니다. 잠시 후 다시 시도하거나 "업데이트 검색"으로 업체를 늘려 주세요.', [modality])
          : T.s('시도한 업체({0})가 모두 실패했습니다. 잠시 후 다시 시도해 주세요.', [tried.join(', ')]),
    );
  }

  Future<MediaResult> _one(Provider p, String prompt) async {
    // 1) Pollinations 이미지 — 키 없이 주소 자체가 결과 이미지.
    if (p.id == 'pollinations-image') {
      final model = p.models.isNotEmpty ? p.models.first : 'flux';
      return MediaResult(ok: true, provider: p.name, model: model, kind: 'url', url: pollinationsUrl(prompt, model: model));
    }
    // 2) HuggingFace 추론 — 이미지/음악/영상/3D/애니. 무료 토큰으로 바이트 반환.
    if (p.id.startsWith('hf-')) {
      final key = KeyStore.get(p.id);
      if (key.isEmpty) {
        return MediaResult(ok: false, text: T.s('키 미등록 — "{0} API 연동해줘"로 무료 토큰을 먼저 넣어 주세요', [p.name]));
      }
      final model = p.models.isNotEmpty ? p.models.first : '';
      final res = await _c
          .post(
            Uri.parse('https://api-inference.huggingface.co/models/$model'),
            headers: {'authorization': 'Bearer $key', 'content-type': 'application/json'},
            body: jsonEncode({'inputs': prompt}),
          )
          .timeout(Duration(seconds: router.settings.requestTimeoutSec));
      if (res.statusCode == 200) {
        return MediaResult(
          ok: true,
          provider: p.name,
          model: model,
          kind: 'bytes',
          bytes: res.bodyBytes,
          contentType: res.headers['content-type'] ?? '',
        );
      }
      if (res.statusCode == 429 || res.statusCode == 503) {
        return MediaResult(ok: false, text: T.s('한도/대기({0})', [res.statusCode]));
      }
      return MediaResult(ok: false, text: 'HTTP ${res.statusCode}');
    }
    // 3) 그 밖(예: AI Horde 비동기)은 아직 미구현 — 다음 업체로 넘어가게 ok=false.
    return MediaResult(ok: false, text: T.s('이 업체 생성은 아직 준비 중'));
  }
}
