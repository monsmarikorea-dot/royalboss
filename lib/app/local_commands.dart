/// v1.5.3 로컬 AI 센터 채팅 명령. 판단은 낱말 규칙(토큰 0).
///  - "내 PC 사양" / "로컬 AI 센터" / "로컬 AI 추천" : 사양·등급·추천·배분 보기
///  - "로컬 AI 설치해줘" : Ollama 설치 → 추천 모델 받기 → 메모리 배분 → 같이 켜고 끄기
///  - "로컬 AI 메모리 50%" / "그래픽 메모리 80%" : 최대 사용량
///  - "로컬 AI 우선순위 gemma4:12b, qwen3.5:4b" / "qwen3.5:9b 먼저" : 메모리 먼저 줄 순서
///  - "요약 모델 qwen3.5:9b로 바꿔" / "요약 모델 자동" / "요약 모델" : 요약 모델 교체(기존 요약·채팅 유지)
///  - "지금 요약해줘" : 대화 요약
library;

import 'dart:async';

import '../core/i18n.dart';
import '../core/local_center.dart';
import 'app_state.dart';
import 'local_runtime.dart';

enum LocalCmd { info, install, memory, priority, summaryModel, summarizeNow, openclawOn, openclawOff, openclawHttp, openclawStatus }

class LocalCommands {
  static final _tag = RegExp(r'([a-z][\w.\-]*:[\w.\-]+)', caseSensitive: false);
  static final _localAi = RegExp(r'로컬\s*ai|local\s*ai', caseSensitive: false);

  static final _openclaw = RegExp(r'open\s*claw|오픈\s*클로', caseSensitive: false);

  static LocalCmd? match(String low) {
    // v1.5.8 OpenClaw 최상위 지휘: "OpenClaw 지휘" / "OpenClaw 지휘 끄기" / "OpenClaw 창구 켜줘" / "OpenClaw 상태"
    if (_openclaw.hasMatch(low)) {
      if (RegExp(r'창구|http|endpoint|api', caseSensitive: false).hasMatch(low)) return LocalCmd.openclawHttp;
      if (RegExp(r'끄|해제|되돌|그만|off|disable|stop', caseSensitive: false).hasMatch(low)) return LocalCmd.openclawOff;
      if (RegExp(r'지휘|총괄|최상위|맨\s*위|연결|켜|써|사용|command|lead|top|connect|on\b|use', caseSensitive: false).hasMatch(low)) {
        return LocalCmd.openclawOn;
      }
      return LocalCmd.openclawStatus;
    }
    if (RegExp(r'요약\s*모델|summary\s*model', caseSensitive: false).hasMatch(low)) return LocalCmd.summaryModel;
    if (RegExp(r'^(지금\s*)?(대화\s*)?요약\s*(해\s*줘|해|하기|지금)|^summari[sz]e\s*(now|chat)', caseSensitive: false).hasMatch(low)) {
      return LocalCmd.summarizeNow;
    }
    if (RegExp(r'(그래픽|vga|vram|비디오)\s*메모리\D{0,8}\d{1,3}\s*%', caseSensitive: false).hasMatch(low) ||
        (_localAi.hasMatch(low) && RegExp(r'메모리\D{0,8}\d{1,3}\s*%|memory\D{0,8}\d{1,3}\s*%', caseSensitive: false).hasMatch(low))) {
      return LocalCmd.memory;
    }
    if ((_localAi.hasMatch(low) && RegExp(r'우선\s*순위|순서|priority').hasMatch(low)) ||
        RegExp(r'^[a-z][\w.\-]*:[\w.\-]+\s*(먼저|first)', caseSensitive: false).hasMatch(low)) {
      return LocalCmd.priority;
    }
    if (_localAi.hasMatch(low) && RegExp(r'설치|깔아|깔기|받아|install|setup').hasMatch(low)) return LocalCmd.install;
    if (RegExp(r'(pc|컴퓨터|피씨)\s*사양|사양\s*(확인|체크|보여|알려)|spec', caseSensitive: false).hasMatch(low) ||
        (_localAi.hasMatch(low) && RegExp(r'센터|추천|상태|center|recommend|status').hasMatch(low))) {
      return LocalCmd.info;
    }
    return null;
  }

  static Future<bool> run(AppState app, LocalCmd cmd, String t, void Function(String) out) async {
    final low = t.toLowerCase();
    final s = app.settings;
    final rt = app.local;
    switch (cmd) {
      case LocalCmd.openclawOn:
        out(await app.setCommander(true));
        return true;
      case LocalCmd.openclawOff:
        out(await app.setCommander(false));
        return true;
      case LocalCmd.openclawHttp:
        out(await app.enableOpenClawHttp());
        return true;
      case LocalCmd.openclawStatus:
        final st = await app.refreshOpenClaw();
        out([
          app.openclawHelp(st),
          T.s('최상위 지휘: {0}', [s.commander == 'openclaw' ? 'OpenClaw' : T.s('로컬 AI')]),
        ].join('\n'));
        return true;
      case LocalCmd.summarizeNow:
        out(_summaryResult(await app.summarizeNow()));
        return true;
      case LocalCmd.summaryModel:
        if (RegExp(r'자동|기본|auto|default', caseSensitive: false).hasMatch(low)) {
          s.summaryModel = '';
          await s.save();
          out(T.s('요약 모델을 {0}(으)로 바꿨습니다. 기존 요약본과 채팅은 그대로 남고, 다음 요약부터 새 모델이 씁니다.', [T.s('자동(설치된 추천 모델)')]));
          return true;
        }
        final m = _tag.firstMatch(t);
        if (m == null) {
          final last = app.memory.latest;
          out(T.s('요약 모델: {0} · 저장된 요약본 {1}개(마지막: {2})', [
            s.summaryModel.isEmpty ? T.s('자동(설치된 추천 모델)') : s.summaryModel,
            app.memory.summaries.length,
            last == null ? T.s('없음') : last.model,
          ]));
          return true;
        }
        final model = m.group(1)!.toLowerCase();
        if (!_gate(app, out)) return true;
        if (!(await rt.installed()).contains(model) && !await _pull(app, model, out)) return true;
        s.summaryModel = model;
        await s.save();
        unawaited(rt.applyPlan());
        out(T.s('요약 모델을 {0}(으)로 바꿨습니다. 기존 요약본과 채팅은 그대로 남고, 다음 요약부터 새 모델이 씁니다.', [model]));
        return true;
      case LocalCmd.memory:
        final v = RegExp(r'(그래픽|vga|vram|비디오)\s*메모리\D{0,8}(\d{1,3})\s*%', caseSensitive: false).firstMatch(low);
        if (v != null) s.localMaxVramPercent = int.parse(v.group(2)!).clamp(10, 100);
        final r = RegExp(r'(?:시스템\s*)?(?:메모리|memory)\D{0,8}(\d{1,3})\s*%', caseSensitive: false)
            .firstMatch(v == null ? low : low.replaceRange(v.start, v.end, ''));
        if (r != null) s.localMaxRamPercent = int.parse(r.group(1)!).clamp(10, 90);
        await s.save();
        if (_can(app)) await rt.applyPlan();
        out(T.s('로컬 AI 메모리 한도를 시스템 {0}% · 그래픽 {1}%로 바꾸고 다시 배분했습니다.', [s.localMaxRamPercent, s.localMaxVramPercent]));
        return true;
      case LocalCmd.priority:
        final tags = [for (final m in _tag.allMatches(t)) m.group(1)!.toLowerCase()];
        if (tags.isNotEmpty) {
          if (tags.length == 1 && RegExp(r'먼저|first').hasMatch(low)) {
            s.localPriority = [tags.first, ...s.localPriority.where((x) => x != tags.first)];
          } else {
            s.localPriority = tags.toSet().toList();
          }
          await s.save();
          if (_can(app)) await rt.applyPlan();
        }
        out(T.s('로컬 AI 우선순위: {0}', [s.localPriority.isEmpty ? T.s('자동(설치된 추천 모델)') : s.localPriority.join(' > ')]));
        return true;
      case LocalCmd.install:
        if (!_gate(app, out)) return true;
        if (!rt.installedOllama && !await rt.up()) {
          final others = rt.otherRuntimes();
          if (others.isNotEmpty) {
            out(T.s('이 PC에 이미 {0}이(가) 있어 새로 설치하지 않았어요. 그 프로그램 연결은 다음 버전에서 해요', [others.join(', ')]));
            return true;
          }
          out(T.s('Ollama를 설치하는 중…'));
          if (!await rt.installOllama()) {
            out(T.s('Ollama 설치에 실패했습니다. 윈도우 앱 설치 관리자(winget)가 있는지 확인해 주세요.'));
            return true;
          }
        }
        await rt.startAll();
        final spec = rt.spec ?? await rt.readSpec();
        final inst = await rt.installed();
        var model = LocalCenter.pickExisting(inst, spec);
        if (model == null) {
          model = LocalCenter.recommend(spec).first.tag;
          if (!await _pull(app, model, out)) return true;
        }
        await rt.applyPlan();
        out(T.s('로컬 AI 준비 완료: {0}. ROYALBOSS를 켜고 끌 때 함께 켜지고 꺼집니다.', [model]));
        out(await _info(app));
        return true;
      case LocalCmd.info:
        if (!_gate(app, out)) return true;
        out(await _info(app));
        return true;
    }
  }

  static Future<bool> _pull(AppState app, String model, void Function(String) out) async {
    if (!await app.local.up()) await app.local.startAll();
    if (!await app.local.canAddModel(model)) {
      out(app.local.lastBlocked!);
      return false;
    }
    out(T.s('{0}이(가) 없어 받는 중… (내 PC에서 공식 저장소로 받습니다)', [model]));
    var shown = 0;
    final ok = await app.local.pull(model, progress: (p) {
      if (p >= shown + 25) {
        shown = p;
        out(T.s('받는 중 {0}%', [p]));
      }
    });
    if (!ok) out(T.s('{0} 받기에 실패했습니다. 인터넷 연결과 남은 디스크를 확인해 주세요.', [model]));
    return ok;
  }

  static String _summaryResult(String r) => switch (r) {
        'ok' => T.s('대화를 요약했습니다. 다음부터 AI에게는 요약과 최근 대화만 보냅니다.'),
        'none' => T.s('요약할 로컬 AI 모델이 없습니다. "로컬 AI 설치해줘"라고 말해 주세요.'),
        'fail' => T.s('요약에 실패해 기존 요약본을 그대로 둡니다.'),
        _ => T.s('아직 요약할 만큼 대화가 쌓이지 않았습니다.'),
      };

  static Future<String> _info(AppState app) async {
    final rt = app.local;
    final spec = await rt.readSpec();
    final up = await rt.up();
    final inst = up ? await rt.installed() : const <String>[];
    final tier = {SpecTier.high: T.s('고사양'), SpecTier.mid: T.s('중사양'), SpecTier.low: T.s('저사양')}[spec.tier]!;
    final b = StringBuffer()
      ..writeln(T.s('내 PC: 시스템 메모리 {0}GB · 그래픽 메모리 {1}GB {2} → {3}', [spec.ramGb, spec.vramGb, spec.gpu, tier]))
      ..writeln(T.s('추천 모델(상업 사용 가능): {0}', [LocalCenter.recommend(spec).map((m) => m.tag).join(', ')]))
      ..writeln(T.s('설치된 로컬 모델: {0}', [inst.where((m) => !m.startsWith('rb-')).join(', ').isEmpty ? T.s('없음') : inst.where((m) => !m.startsWith('rb-')).join(', ')]));
    if (!up) {
      b.write(T.s('로컬 AI 서버(Ollama)가 꺼져 있습니다. "로컬 AI 설치해줘"라고 하면 설치·실행까지 자동으로 합니다.'));
      return b.toString();
    }
    final plan = await rt.applyPlan();
    b.writeln(T.s('메모리 배분(최대 시스템 {0}% · 그래픽 {1}%):', [app.settings.localMaxRamPercent, app.settings.localMaxVramPercent]));
    for (final a in plan) {
      if (a.reason == 'too_big') {
        b.writeln('· ${a.model}: ${T.s('메모리에 들어가지 않아 막음')}');
        continue;
      }
      b.writeln('· ${T.s('{0}순위 {1}: 그래픽 {2}GB + 시스템 {3}GB · 문맥 {4}', [a.priority, a.model, a.gpuGb, a.ramGb, a.ctx])}'
          '${a.resident ? '' : ' · ${T.s('쓸 때만 올림')}'}');
    }
    return b.toString().trimRight();
  }

  static bool _can(AppState app) => app.isHub && LocalRuntime.supported();

  /// 로컬 AI는 PC(허브)에서만.
  static bool _gate(AppState app, void Function(String) out) {
    if (_can(app)) return true;
    out(T.s('이 기능은 PC(허브)에서만 됩니다.'));
    return false;
  }
}
