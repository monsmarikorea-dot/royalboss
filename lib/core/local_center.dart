/// v1.5.3 로컬 AI 센터: 내 PC 사양 → 등급 → 추천 모델, 로컬 AI 메모리 배분, 메모리 압박 판단.
///
/// 여기는 순수 계산만 한다(프로세스·네트워크 없음, 토큰 0). 실제 실행·설치·내리기는
/// lib/app/local_runtime.dart 가 이 결정을 받아서 한다.
library;

import 'dart:math' as math;

/// 사양 등급(게임보스 기준 12/30):
///  고사양 = 그래픽 메모리 8GB 이상 + 시스템 메모리 64GB 이상
///  중사양 = 그래픽 메모리 8GB 이하(있음) + 시스템 메모리 32GB 이상
///  저사양 = 그래픽 메모리 없음 + 시스템 메모리 32GB (그 아래도 저사양으로 보고 작은 모델만)
enum SpecTier { high, mid, low }

class PcSpec {
  const PcSpec({required this.ramGb, this.vramGb = 0, this.freeRamGb = -1, this.freeVramGb = -1, this.gpu = ''});
  final double ramGb;
  final double vramGb;
  final double freeRamGb; // -1 = 모름
  final double freeVramGb; // -1 = 모름
  final String gpu;

  SpecTier get tier {
    if (vramGb >= 8 && ramGb >= 60) return SpecTier.high; // 64GB 표기 PC가 61~63GB로 보이는 것 허용
    if (vramGb >= 2 && ramGb >= 30) return SpecTier.mid;
    return SpecTier.low;
  }

  /// 32GB 미만이면 큰 모델을 피한다.
  bool get smallRam => ramGb < 30;

  Map<String, dynamic> toJson() => {'ramGb': ramGb, 'vramGb': vramGb, 'gpu': gpu};
  static PcSpec fromJson(Map j) => PcSpec(
      ramGb: (j['ramGb'] as num?)?.toDouble() ?? 0, vramGb: (j['vramGb'] as num?)?.toDouble() ?? 0, gpu: '${j['gpu'] ?? ''}');
}

/// 추천 모델 한 개. 상업 사용 가능(Apache 2.0)만 넣는다. EXAONE(비상업)·gemma3(조건부) 제외.
class ModelPick {
  const ModelPick(this.tag, this.sizeGb, this.ctx, {this.thinkOff = false, this.note = ''});
  final String tag; // Ollama 태그
  final double sizeGb; // 메모리에 올렸을 때 대략 크기(문맥 제외)
  final int ctx; // 권장 문맥 크기
  final bool thinkOff; // gemma4: think:false 필수
  final String note;
}

class LocalCenter {
  /// 등급별 대화 요약용 추천(리서치 12/30 local-summarizer-20261230.md 7장).
  static const Map<SpecTier, List<ModelPick>> recommended = {
    SpecTier.low: [
      ModelPick('gemma4:12b', 10, 16384, thinkOff: true, note: '실측 20/20'),
      ModelPick('qwen3.5:4b', 4, 16384, note: '원문 고정 구역과 함께'),
    ],
    SpecTier.mid: [
      ModelPick('gemma4:12b', 10, 32768, thinkOff: true),
      ModelPick('qwen3.5:9b', 7, 32768),
    ],
    SpecTier.high: [
      ModelPick('gemma4:26b', 18, 65536, thinkOff: true, note: 'A4B MoE'),
      ModelPick('qwen3.5:35b-a3b', 24, 65536),
    ],
  };

  /// 메모리 32GB 미만 PC는 작은 모델만.
  static List<ModelPick> recommend(PcSpec s) =>
      s.smallRam ? const [ModelPick('qwen3.5:4b', 4, 8192, note: '메모리 32GB 미만')] : recommended[s.tier]!;

  /// 알려진 모델 정보(크기·문맥). 모르면 이름의 숫자(b)로 어림한다.
  static ModelPick info(String tag) {
    final t = tag.toLowerCase();
    for (final l in recommended.values) {
      for (final m in l) {
        if (m.tag == t) return m;
      }
    }
    final b = RegExp(r'(\d+(?:\.\d+)?)b').firstMatch(t.split(':').last);
    final params = b == null ? 7.0 : double.parse(b.group(1)!);
    // 4비트 양자화 어림: 10억 개당 약 0.6GB + 1GB 여유
    return ModelPick(tag, (params * 0.6 + 1).roundToDouble(), 8192, thinkOff: t.startsWith('gemma4'));
  }

  /// 이미 설치된 모델을 먼저 쓴다. 추천 목록 순서대로 설치돼 있는 것, 없으면 메모리에 맞는 설치된 것.
  /// 둘 다 없으면 null → 추천 1순위를 받아야 한다.
  static String? pickInstalled(List<String> installed, PcSpec s) {
    final low = installed.map((e) => e.toLowerCase()).toList();
    for (final m in recommend(s)) {
      final i = low.indexWhere((x) => x == m.tag || x == '${m.tag}-latest' || x.startsWith('${m.tag}-'));
      if (i >= 0) return installed[i];
    }
    final budget = s.ramGb * 0.5 + s.vramGb;
    final fit = installed.where((m) => !_isEmbed(m) && info(m).sizeGb <= budget).toList()
      ..sort((a, b) => info(b).sizeGb.compareTo(info(a).sizeGb));
    return fit.isEmpty ? null : fit.first;
  }

  /// 한 PC에 받아 둘 수 있는 로컬 모델 수(하드웨어·디스크 보호). 고사양 3, 그 밖 2(총괄+둘째).
  static int maxModels(PcSpec s) => s.tier == SpecTier.high ? 3 : 2;

  /// 한 번에 메모리에 올려 둘 로컬 AI 수. 고사양만 2, 그 밖은 1.
  static int maxResident(PcSpec s) => s.tier == SpecTier.high ? 2 : 1;

  /// 이미 받아 둔 모델이 하나라도 있으면 그중에서 고른다(새로 받지 않기). 없을 때만 null.
  static String? pickExisting(List<String> installed, PcSpec s) {
    final usable = installed.where((m) => !m.startsWith('rb-') && !_isEmbed(m)).toList();
    if (usable.isEmpty) return null;
    final p = pickInstalled(usable, s);
    if (p != null) return p;
    usable.sort((a, b) => info(a).sizeGb.compareTo(info(b).sizeGb));
    return usable.first;
  }

  static bool _isEmbed(String m) => RegExp('embed|bge|nomic|minilm', caseSensitive: false).hasMatch(m);
}

/// 로컬 AI 하나의 자리: 우선순위가 작을수록 먼저 메모리를 받는다.
class LocalSlot {
  const LocalSlot(this.model, this.priority);
  final String model;
  final int priority;
}

/// 배분 결과 한 줄.
class Allocation {
  Allocation(this.model, {required this.priority, required this.gpuGb, required this.ramGb, required this.ctx,
      required this.gpuFraction, required this.resident, this.reason = ''});
  final String model;
  final int priority;
  final double gpuGb; // 그래픽 메모리에 올릴 양
  final double ramGb; // 시스템 메모리에 올릴 양
  final int ctx; // 문맥 크기(줄였으면 줄인 값)
  final double gpuFraction; // 그래픽 카드로 보낼 비율 0~1 (Ollama num_gpu는 층 수를 알게 된 뒤 [MemoryPlanner.numGpu])
  final bool resident; // 늘 올려 둠(false = 쓸 때만 올리고 끝나면 내림)
  final String reason;

  Map<String, dynamic> toJson() => {
        'model': model, 'priority': priority, 'gpuGb': gpuGb, 'ramGb': ramGb, 'ctx': ctx, 'gpuFraction': gpuFraction,
        'resident': resident, 'reason': reason,
      };
}

/// 로컬 AI 메모리 배분.
///  - 시스템 메모리: 전체 × maxRamPercent% 까지만 로컬 AI에 준다(ROYALBOSS·윈도우 몫은 남김).
///  - 그래픽 메모리: 전체 × maxVramPercent% 까지만.
///  - 우선순위 1번이 그래픽 메모리를 먼저 다 받고, 남는 것을 다음 순서가 받는다.
///  - 둘 다 늘 올려 둘 수 없으면 뒤 순서는 "쓸 때만 올림"으로 바꾼다(동시에 올리지 않음).
///  - 그래도 안 들어가면 문맥을 줄이고, 그래도 안 되면 막는다(reason에 이유).
class MemoryPlanner {
  static const double kvGbPer8k = 0.6; // 문맥 8천 토큰당 대략 KV 캐시

  static List<Allocation> plan(PcSpec spec, List<LocalSlot> slots, {int maxRamPercent = 60, int maxVramPercent = 90}) {
    final ramCap = spec.ramGb * maxRamPercent.clamp(10, 90) / 100;
    final vramCap = spec.vramGb * maxVramPercent.clamp(10, 100) / 100;
    var vramLeft = vramCap, ramLeft = ramCap;
    final out = <Allocation>[];
    final sorted = [...slots]..sort((a, b) => a.priority.compareTo(b.priority));
    for (final s in sorted) {
      final info = LocalCenter.info(s.model);
      var ctx = info.ctx;
      double need() => info.sizeGb + kvGbPer8k * ctx / 8192;
      var resident = true;
      var reason = '';
      // 이미 늘 올려 둔 모델 몫을 빼고 남는 곳에 넣어 본다.
      double fitGpu(double n) => math.min(n, math.max(0, vramLeft));
      var gpu = fitGpu(need());
      var ram = need() - gpu;
      // 하드웨어 보호: 고사양이 아니면 늘 올려 두는 로컬 AI는 하나뿐, 둘째부터는 쓸 때만 올린다.
      if (out.isNotEmpty && spec.tier != SpecTier.high) {
        resident = false;
        gpu = math.min(need(), vramCap);
        ram = need() - gpu;
        reason = 'one_at_a_time';
      }
      if (ram > (resident ? ramLeft : ramCap)) {
        // 1) 첫째가 아니면 "쓸 때만 올림"으로: 이때는 전체 한도 안에서 단독으로 들어가는지만 본다.
        if (out.isNotEmpty) {
          resident = false;
          gpu = math.min(need(), vramCap);
          ram = need() - gpu;
          reason = 'ondemand';
        }
        // 2) 그래도 크면 문맥을 줄인다(최소 4천).
        final cap = resident ? ramLeft : ramCap;
        while (ram > cap && ctx > 4096) {
          ctx = math.max(4096, ctx ~/ 2);
          gpu = resident ? fitGpu(need()) : math.min(need(), vramCap);
          ram = need() - gpu;
          reason = reason.isEmpty ? 'ctx' : '$reason+ctx';
        }
        if (ram > cap) {
          out.add(Allocation(s.model, priority: s.priority, gpuGb: 0, ramGb: 0, ctx: ctx, gpuFraction: 0, resident: false, reason: 'too_big'));
          continue;
        }
      }
      if (resident) {
        vramLeft -= gpu;
        ramLeft -= ram;
      }
      final total = need();
      final frac = spec.vramGb <= 0 || total <= 0 ? 0.0 : gpu / total;
      out.add(Allocation(s.model, priority: s.priority, gpuGb: _r(gpu), ramGb: _r(ram), ctx: ctx, gpuFraction: _r(frac),
          resident: resident, reason: reason));
    }
    return out;
  }

  /// Ollama num_gpu(그래픽 카드로 보낼 층 수). 999 = 전부, 0 = 그래픽 카드 안 씀.
  /// 층 수를 모르면 null(Ollama가 알아서 정하게 둔다).
  static int? numGpu(double fraction, int layers) {
    if (fraction <= 0.02) return 0;
    if (fraction >= 0.98) return 999;
    if (layers <= 0) return null;
    return (layers * fraction).floor();
  }

  /// JobObject 하드 상한(로컬 AI 전용): 계획 한도 + 20% 여유. 소프트 감시가 먼저 막고, 이것은 마지막 안전망.
  static int hardCapGb(PcSpec spec, int maxRamPercent) =>
      math.max(2, (spec.ramGb * maxRamPercent.clamp(10, 90) / 100 * 1.2).ceil());

  static double _r(double v) => (v * 10).roundToDouble() / 10;
}

/// 메모리 압박 때 할 일.
enum PressureAction { none, unloadLowest, unloadAllButFirst, stopAll }

class PressureDecision {
  const PressureDecision(this.action, [this.models = const [], this.reason = '']);
  final PressureAction action;
  final List<String> models; // 내릴 모델
  final String reason;
}

/// 메모리 감시 판단(30초마다). 남은 시스템 메모리가 여유분 아래로 떨어지면 뒤 순서부터 내린다.
///  - 여유 = max(2GB, 전체의 8%)
///  - 아주 위험(여유의 절반 아래)이면 1순위만 남기고 다 내림
///  - 1순위만 남았는데도 위험 상태가 3번 연속이면 로컬 AI 전체를 멈춤(PC 멈춤 방지)
class PressureGuard {
  int _strikes = 0;

  static double reserveGb(double totalRam) => math.max(2.0, totalRam * 0.08);

  PressureDecision decide({required double totalRam, required double freeRam, required Map<String, int> loaded,
      double freeVram = -1}) {
    final reserve = reserveGb(totalRam);
    final byPrio = loaded.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
    if (freeRam >= reserve && (freeVram < 0 || freeVram >= 0.3)) {
      _strikes = 0;
      return const PressureDecision(PressureAction.none);
    }
    if (byPrio.isEmpty) return const PressureDecision(PressureAction.none, [], 'nothing_loaded');
    if (byPrio.length == 1) {
      _strikes++;
      if (_strikes >= 3) {
        _strikes = 0;
        return PressureDecision(PressureAction.stopAll, [byPrio.first.key], 'low_memory_persist');
      }
      return const PressureDecision(PressureAction.none, [], 'watch');
    }
    if (freeRam < reserve / 2) {
      return PressureDecision(PressureAction.unloadAllButFirst, [for (final e in byPrio.skip(1)) e.key], 'critical');
    }
    return PressureDecision(PressureAction.unloadLowest, [byPrio.last.key], 'low');
  }
}
