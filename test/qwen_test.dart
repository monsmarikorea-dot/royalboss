import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/qwen.dart';

void main() {
  group('Qwen 최신버전 자동 연동', () {
    test('직접 키 있으면 direct', () {
      final p = Qwen.plan(hasDirectKey: true, ollamaRunning: false, ollamaModels: const []);
      expect(p.mode, QwenMode.direct);
      expect(p.connected, isTrue);
    });

    test('키 없고 Ollama에 Qwen 있으면 ollama 경로', () {
      final p = Qwen.plan(hasDirectKey: false, ollamaRunning: true, ollamaModels: const ['llama3', 'qwen3:latest']);
      expect(p.mode, QwenMode.ollama);
      expect(p.model, 'qwen3:latest');
    });

    test('키 없고 Ollama는 떠 있으나 Qwen 없으면 needPull(+권장 모델)', () {
      final p = Qwen.plan(hasDirectKey: false, ollamaRunning: true, ollamaModels: const ['llama3']);
      expect(p.mode, QwenMode.needPull);
      expect(p.model, Qwen.recommendedPull);
      expect(p.actionNeeded, isTrue);
    });

    test('키 없고 Ollama 없으면 needOllama', () {
      final p = Qwen.plan(hasDirectKey: false, ollamaRunning: false, ollamaModels: const []);
      expect(p.mode, QwenMode.needOllama);
    });

    test('로컬 미지원(안드로이드)·키 없음 → unsupported', () {
      final p = Qwen.plan(hasDirectKey: false, ollamaRunning: false, ollamaModels: const [], localSupported: false);
      expect(p.mode, QwenMode.unsupported);
    });

    test('모델 선택: 더 높은 메이저 버전 우선', () {
      expect(Qwen.pickQwenModel(const ['qwen2.5:7b', 'qwen3:latest', 'mistral']), 'qwen3:latest');
      expect(Qwen.pickQwenModel(const ['llama3', 'mistral']), isNull);
    });

    test('UI 표기는 항상 Qwen 최신버전(세부 버전 숨김)', () {
      final p = Qwen.plan(hasDirectKey: false, ollamaRunning: true, ollamaModels: const ['qwen3:14b']);
      final prov = Qwen.providerFor(p)!;
      expect(prov.name, 'Qwen 최신버전');
      expect(prov.tier, Tier.keyless);
      // 내부 모델 태그는 유지(실제 호출용), 표기만 숨김
      expect(prov.models.first, 'qwen3:14b');
    });

    test('direct provider는 키 필요 업체', () {
      final prov = Qwen.providerFor(const QwenPlan(QwenMode.direct))!;
      expect(prov.id, 'qwen');
      expect(prov.needsKey, isTrue);
      expect(prov.models, isNot(contains(Qwen.label)), reason: '표기용 이름을 모델 ID로 보내면 호출이 실패한다');
    });

    test('새 버전 알림: 태그가 다를 때만(옵트인)', () {
      expect(Qwen.updateAvailable('qwen3:14b', 'qwen3.5:14b'), isTrue);
      expect(Qwen.updateAvailable('qwen3:14b', 'qwen3:14b'), isFalse);
      expect(Qwen.updateAvailable('qwen3:14b', ''), isFalse);
      expect(Qwen.updateAvailable('', 'qwen3:14b'), isFalse);
    });
  });
}
