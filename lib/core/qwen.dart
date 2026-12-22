/// "Qwen 최신버전" 자동 연동.
///
/// 버튼/명령 하나로: ① 직접 API(DashScope 등) 키가 있으면 바로 연결,
/// ② 없으면 이 PC의 Ollama를 통해 로컬 Qwen 모델로 자동 연결한다.
/// 세부 버전은 감추고 UI에는 항상 "Qwen 최신버전"으로 표기한다.
/// 새 버전이 나오면 자동 업데이트 "알림"만 띄우고(옵트인), 누르지 않으면 기존 버전을 계속 쓴다.
/// 로컬 모델은 각 클라이언트(PC)에 각자 설치해 쓴다 — 서버가 호스팅하지 않음. 안드로이드 제외.
library;

import 'dart:io' show Platform;

import 'models.dart';
import 'settings.dart';
import 'i18n.dart';

/// 연결 계획의 종류.
enum QwenMode {
  direct, // 직접 API 키로 연결
  ollama, // 로컬 Ollama의 Qwen 모델로 연결
  needPull, // Ollama는 떠 있으나 Qwen 모델이 없음 → 받아야 함
  needOllama, // Ollama가 없음/꺼짐 → 설치/실행 안내
  unsupported, // 이 기기(안드로이드 등)에서 로컬 모델 미지원 + 직접 키 없음
}

class QwenPlan {
  final QwenMode mode;
  final String? model; // ollama 모드에서 고른 모델 태그
  final String reason;
  const QwenPlan(this.mode, {this.model, this.reason = ''});

  bool get connected => mode == QwenMode.direct || mode == QwenMode.ollama;
  bool get actionNeeded => mode == QwenMode.needPull || mode == QwenMode.needOllama;
}

class Qwen {
  /// UI 표기는 항상 이 이름(세부 버전 숨김).
  static const String label = 'Qwen 최신버전';

  /// Qwen 모델이 없을 때 받기를 권하는 기본 태그.
  static const String recommendedPull = 'qwen3';

  /// 설치된 Ollama 모델 목록에서 최적의 Qwen 모델을 고른다.
  /// 우선순위: 큰 메이저 버전 → 'latest'/태그 없는 것 → 사전순 뒤(대개 더 최신).
  static String? pickQwenModel(List<String> models) {
    final qwen = models.where((m) => m.toLowerCase().contains('qwen')).toList();
    if (qwen.isEmpty) return null;
    int major(String m) {
      final match = RegExp(r'qwen[^0-9]*([0-9]+)', caseSensitive: false).firstMatch(m);
      return match == null ? 0 : int.tryParse(match.group(1)!) ?? 0;
    }
    qwen.sort((a, b) {
      final d = major(b).compareTo(major(a));
      if (d != 0) return d;
      final al = a.toLowerCase().contains('latest'), bl = b.toLowerCase().contains('latest');
      if (al != bl) return al ? -1 : 1;
      return b.compareTo(a);
    });
    return qwen.first;
  }

  /// 순수 계획 수립: 네트워크 없이 입력만으로 어떤 경로로 연결할지 결정.
  static QwenPlan plan({
    required bool hasDirectKey,
    required bool ollamaRunning,
    required List<String> ollamaModels,
    bool localSupported = true,
  }) {
    if (hasDirectKey) {
      return QwenPlan(QwenMode.direct, reason: T.s('직접 API 키로 연결'));
    }
    if (!localSupported) {
      return QwenPlan(QwenMode.unsupported, reason: T.s('이 기기는 로컬 모델 미지원 — 서버(허브) 경유 또는 직접 키 필요'));
    }
    if (!ollamaRunning) {
      return QwenPlan(QwenMode.needOllama, reason: T.s('Ollama가 실행 중이 아님 — 설치/실행 후 자동 연결'));
    }
    final model = pickQwenModel(ollamaModels);
    if (model == null) {
      return QwenPlan(QwenMode.needPull, model: recommendedPull, reason: T.s('Qwen 모델을 받는 중 자동 연결'));
    }
    return QwenPlan(QwenMode.ollama, model: model, reason: T.s('Ollama의 Qwen 모델로 연결'));
  }

  /// 로컬 지원 여부(데스크톱만, 안드로이드는 localAiOnAndroid로만 허용).
  static bool localSupportedFor(Settings s) =>
      s.localAiOnAndroid || !(Platform.isAndroid || Platform.isIOS);

  /// 선택된 경로를 Provider로. (direct/ollama 일 때만.)
  static Provider? providerFor(QwenPlan p, {String host = '127.0.0.1', int ollamaPort = 11434}) {
    switch (p.mode) {
      case QwenMode.direct:
        return Provider(
          id: 'qwen', name: label,
          baseUrl: 'https://dashscope-intl.aliyuncs.com/compatible-mode/v1',
          // 모델 ID는 실제 호출용 별칭(항상 최신을 가리킴). 화면 표기는 name(label)만 쓴다.
          tier: Tier.keyed, note: '직접 API · 최신 버전', models: const ['qwen-max-latest', 'qwen-plus-latest'], quality: 70,
        );
      case QwenMode.ollama:
        return Provider(
          id: 'local-qwen', name: label,
          baseUrl: 'http://$host:$ollamaPort/v1',
          tier: Tier.keyless, note: '로컬(Ollama) · 최신 버전', models: [p.model ?? recommendedPull], quality: 58,
        );
      default:
        return null;
    }
  }

  /// 새 버전 알림(옵트인): 설치 태그와 최신 태그가 다르면 알림 대상.
  /// 누르지 않으면 호출부가 기존 버전을 그대로 유지한다(여기선 판단만).
  static bool updateAvailable(String installedTag, String latestTag) {
    final i = installedTag.trim(), l = latestTag.trim();
    if (l.isEmpty || i.isEmpty) return false;
    return i.toLowerCase() != l.toLowerCase();
  }
}
