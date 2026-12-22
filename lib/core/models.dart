import 'i18n.dart';

/// 공통 데이터 모델.
/// cli = 이 PC에 설치된 코딩 CLI(Claude Code·Gemini CLI·Codex CLI)를 구독 그대로 불러 쓰는 업체.
enum ApiKind { openai, anthropic, cli }

enum Tier { premium, keyed, keyless }

class Provider {
  Provider({
    required this.id,
    required String name,
    required this.baseUrl,
    this.keyUrl = '',
    this.kind = ApiKind.openai,
    this.tier = Tier.keyed,
    this.note = '',
    List<String>? models,
    this.anonKey,
    this.quality = 50,
    this.region = '',
    this.signup = 'none',
    this.modality = 'text',
  })  : rawName = name,
        models = models ?? <String>[];

  final String id;

  /// 저장·식별용 원래 이름. 화면에는 [name](현재 언어로 옮긴 이름)을 쓴다.
  final String rawName;
  String get name => T.s(rawName);
  String baseUrl;
  String keyUrl;
  final ApiKind kind;
  final Tier tier;
  String note;
  List<String> models;

  /// 키 없는 업체가 요구하는 공용 키 (예: AI Horde의 0000000000).
  final String? anonKey;

  /// 0~100, 높을수록 품질 좋은 업체로 먼저 시도.
  int quality;
  bool isNew = false;

  /// 데이터가 처리되는 지역(국가/권역) 코드. 비어 있으면 미상/글로벌.
  /// 데이터 레지던시 설정(settings.dataRegion)과 함께 "해외로 데이터 안 나가게" 거름에 사용.
  /// 예: 'kr','eu','us','jp','cn','global'
  String region;

  /// 키 발급 가입 방식: 'none'(가입만/바로) · 'registration'(간단 가입) · 'phone'(전화 인증)
  /// · 'card'(신용카드 필요). 카드 필요 업체는 기본적으로 카탈로그에서 제외한다(메이저3 예외).
  String signup;
  bool get requiresCard => signup == 'card';

  /// 이 업체가 만드는 종목(모달리티): 'text'(대화/코드) · 'image'(이미지) · 'music'(작곡/오디오)
  /// · 'video'(동영상) · '3d'(3D 모델링) · 'animation'(애니메이션) · 'tts'(음성합성) · 'speech'(음성대화).
  /// 페일오버는 같은 modality 안에서만 일어난다(이미지→이미지, 음악→음악).
  String modality;
  bool get isMedia => modality != 'text';

  bool get needsKey => tier != Tier.keyless && kind != ApiKind.cli;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': rawName,
        'baseUrl': baseUrl,
        'keyUrl': keyUrl,
        'kind': kind.name,
        'tier': tier.name,
        'note': note,
        'models': models,
        'anonKey': anonKey,
        'quality': quality,
        'region': region,
        'signup': signup,
        'modality': modality,
      };

  static Provider fromJson(Map<String, dynamic> j) => Provider(
        id: j['id'] as String,
        name: j['name'] as String,
        baseUrl: j['baseUrl'] as String? ?? '',
        keyUrl: j['keyUrl'] as String? ?? '',
        kind: ApiKind.values.byName(j['kind'] as String? ?? 'openai'),
        tier: Tier.values.byName(j['tier'] as String? ?? 'keyed'),
        note: j['note'] as String? ?? '',
        models: (j['models'] as List?)?.cast<String>() ?? <String>[],
        anonKey: j['anonKey'] as String?,
        quality: j['quality'] as int? ?? 50,
        region: j['region'] as String? ?? '',
        signup: j['signup'] as String? ?? 'none',
        modality: j['modality'] as String? ?? 'text',
      );
}

class ChatMessage {
  ChatMessage(this.role, this.content, {this.via, DateTime? at, this.system = false, this.raw})
      : at = at ?? DateTime.now();
  /// 외부 프로그램이 보낸 원래 메시지 (tool_calls, tool_call_id 등 유지용)
  final Map<String, dynamic>? raw;
  final String role; // user | assistant | system
  final String content;
  final String? via; // 어떤 업체/모델이 답했는지
  final DateTime at;
  final bool system; // 앱 안내 메시지 (AI에게 보내지 않음)

  Map<String, dynamic> toJson() =>
      {'role': role, 'content': content, 'via': via, 'at': at.toIso8601String(), 'system': system};
  static ChatMessage fromJson(Map<String, dynamic> j) => ChatMessage(
        j['role'] as String,
        j['content'] as String,
        via: j['via'] as String?,
        at: DateTime.tryParse(j['at'] as String? ?? ''),
        system: j['system'] as bool? ?? false,
      );
}
