import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/frame.dart';
import '../core/free_ai.dart';
import '../core/i18n.dart';
import '../core/keys.dart';
import '../hub/cli.dart';
import 'app_state.dart';

/// 단계 상태. action = 사용자가 해 줘야 하는 단계(안내를 보고 버튼을 누름).
enum FlowState { waiting, running, done, action, failed, skipped }

class ConnectStep {
  ConnectStep(this.id, this.title, {this.manual = false, this.detail = '', this.links = const [], this.wantsInput = false, this.fallback = const []});
  final String id;
  final String title;

  /// 앱이 대신 못 하는 단계(계정 가입·로그인 승인·키 복사)인가.
  final bool manual;
  String detail;

  /// 안내 단계에서 보여줄 바로가기 (버튼 이름, 주소 또는 'login').
  final List<(String, String)> links;

  /// 자동 설치가 실패했을 때만 보여 주는 직접 설치 바로가기 (버튼 이름, 주소).
  final List<(String, String)> fallback;

  /// 사용자가 값을 붙여넣어야 하는 단계인가(통합 키).
  final bool wantsInput;
  FlowState state = FlowState.waiting;
}

/// 연결 마법사가 실제로 하는 일. 테스트에서는 가짜로 바꿔 끼운다.
abstract class ConnectOps {
  Future<bool> has(String exe);
  Future<String?> installNode();
  Future<String?> installCli(CliTool tool);
  Future<void> openLogin(CliTool tool);
  Future<void> openUrl(String url);
  Future<String?> verifyCli(String cliId);
  Future<bool> statusHook();
  Future<FreeStatus> probe(String which);
  Future<bool> launch(String which);
  Future<String?> install(String which);
  Future<FreeStatus> waitFor(String which);
  Future<String?> saveFreeKey(String key);
  Future<String> pullDefaultModel();
  Future<void> finish();
}

class AppConnectOps implements ConnectOps {
  AppConnectOps(this.app);
  final AppState app;
  @override
  Future<bool> has(String exe) => app.cli.which(exe);
  @override
  Future<String?> installNode() => app.cli.installNode();
  @override
  Future<String?> installCli(CliTool tool) => app.cli.installCli(tool);
  @override
  Future<void> openLogin(CliTool tool) => app.cli.openLogin(tool);
  @override
  Future<void> openUrl(String url) => app.openUrl(url);
  @override
  Future<String?> verifyCli(String cliId) async {
    try {
      // 로그인이 안 됐을 때 안내문을 답처럼 내놓는 CLI가 있어, 시킨 낱말이 실제로 돌아왔는지까지 본다.
      final r = await app.askCli(cliId, 'Reply with the single word: OK');
      if (RegExp(r'\bOK\b', caseSensitive: false).hasMatch(r)) return null;
      return r.length > 200 ? r.substring(0, 200) : r;
    } catch (e) {
      return '$e';
    }
  }

  @override
  Future<bool> statusHook() => app.cli.installClaudeStatusHook();
  @override
  Future<FreeStatus> probe(String which) => which == 'ollama' ? app.freeHub.probeOllama() : app.freeHub.probeFreeLlmApi();
  @override
  Future<bool> launch(String which) => app.freeHub.launch(which);
  @override
  Future<String?> install(String which) async {
    String? err;
    await for (final ev in app.freeHub.install(which)) {
      if (ev.startsWith('failed')) err = ev.substring(ev.indexOf(':') + 1);
      if (ev == 'unsupported') err = T.s('이 기기에서는 자동 설치를 지원하지 않습니다');
    }
    return err;
  }

  @override
  Future<FreeStatus> waitFor(String which) => app.freeHub.waitFor(which);
  @override
  Future<String?> saveFreeKey(String key) async {
    await KeyStore.put('freellmapi', key.trim());
    final st = await app.freeHub.probeFreeLlmApi();
    return st.ok ? null : T.s('이 키로는 FreeLLMapi가 응답하지 않습니다. 키를 다시 복사해 주세요.');
  }

  @override
  Future<String> pullDefaultModel() => app.connectQwen();
  @override
  Future<void> finish() => app.refreshFrame();
}

/// 원클릭 연결 마법사: 앱이 할 수 있는 설치·실행은 묻지 않고 먼저 다 하고,
/// 계정 가입·로그인 승인·키 복사처럼 사람만 할 수 있는 단계에서만 멈춰 한 단계씩 안내한다.
class ConnectFlow extends ChangeNotifier {
  ConnectFlow(this.target, this.ops, {this.includeOllama = true}) {
    steps = _plan();
  }

  /// claude | gemini | openai | freellmapi | ollama | free
  final String target;
  final ConnectOps ops;

  /// free 대상일 때 Ollama도 함께 연결할지(Ollama를 꺼 둔 사람은 건너뜀).
  final bool includeOllama;
  late final List<ConnectStep> steps;
  bool running = false;
  bool cancelled = false;
  Completer<String?>? _wait;

  static const signupUrl = {
    'claude': 'https://claude.ai/login',
    'gemini': 'https://accounts.google.com/signup',
    'openai': 'https://chatgpt.com/auth/login',
  };

  bool get done => steps.every((s) => s.state == FlowState.done || s.state == FlowState.skipped);
  bool get failed => steps.any((s) => s.state == FlowState.failed);
  ConnectStep? get current =>
      steps.where((s) => s.state == FlowState.running || s.state == FlowState.action || s.state == FlowState.failed).firstOrNull;
  int get doneCount => steps.where((s) => s.state == FlowState.done || s.state == FlowState.skipped).length;

  List<ConnectStep> _freeLlmApiSteps() => [
        ConnectStep('f.install', T.s('FreeLLMapi 설치'), fallback: [
          (T.s('Microsoft Store에서 받기'), 'https://apps.microsoft.com/detail/${FreeHub.storeId}'),
          (T.s('설치 파일 받기'), 'https://github.com/tashfeenahmed/freellmapi/releases/latest'),
        ]),
        ConnectStep('f.launch', T.s('FreeLLMapi 실행')),
        ConnectStep('f.key', T.s('통합 키 붙여넣기'),
            manual: true,
            wantsInput: true,
            detail: T.s('작업 표시줄 오른쪽 아래의 FreeLLMapi 아이콘을 누르면 작은 창이 뜹니다. 거기서 Copy Key를 누르면 여기서 자동으로 알아채고 다음으로 넘어갑니다. 넘어가지 않으면 아래 칸에 붙여넣고 확인을 누르세요.'),
            links: [(T.s('FreeLLMapi 창 열기'), 'dashboard')]),
        ConnectStep('f.providers', T.s('무료 업체 키 넣기 (선택)'),
            manual: true,
            detail: T.s('FreeLLMapi 창의 Keys 화면에서 쓰고 싶은 무료 업체의 키를 넣으면 쓸 수 있는 양이 늘어납니다. 나중에 해도 됩니다. 다 했거나 건너뛰려면 다음을 누르세요.'),
            links: [(T.s('FreeLLMapi 창 열기'), 'dashboard')]),
        ConnectStep('f.verify', T.s('연결 확인')),
      ];

  List<ConnectStep> _ollamaSteps() => [
        ConnectStep('o.install', T.s('Ollama 설치'), fallback: [(T.s('{0} 내려받기', ['Ollama']), 'https://ollama.com/download')]),
        ConnectStep('o.launch', T.s('Ollama 실행')),
        ConnectStep('o.model', T.s('기본 모델 받기')),
        ConnectStep('o.verify', T.s('연결 확인')),
      ];

  List<ConnectStep> _plan() {
    if (AiFrame.majors.contains(target)) {
      final name = AiFrame.names[target]!;
      return [
        ConnectStep('m.node', T.s('Node.js 준비'), fallback: [(T.s('{0} 내려받기', ['Node.js']), 'https://nodejs.org/')]),
        ConnectStep('m.cli', T.s('{0} 설치', [name])),
        ConnectStep('m.login', T.s('계정 로그인'),
            manual: true,
            detail: T.s('로그인 창을 열었습니다. 브라우저에서 {0} 계정으로 로그인하고 승인을 누르세요. 계정이 없으면 먼저 가입한 뒤 로그인하면 됩니다. 끝나면 아래 로그인 완료를 누르세요.', [name]),
            links: [(T.s('로그인 창 다시 열기'), 'login'), (T.s('계정 가입 페이지'), signupUrl[target]!)]),
        ConnectStep('m.verify', T.s('연결 확인')),
        if (target == 'claude') ConnectStep('m.usage', T.s('사용량 표시 켜기')),
      ];
    }
    if (target == 'freellmapi') return _freeLlmApiSteps();
    if (target == 'ollama') return _ollamaSteps();
    return [..._freeLlmApiSteps(), if (includeOllama) ..._ollamaSteps()];
  }

  void _set(ConnectStep s, FlowState st, [String? detail]) {
    s.state = st;
    if (detail != null) s.detail = detail;
    notifyListeners();
  }

  /// 안내 단계에서 사용자가 "완료"를 누르거나 값을 넣었을 때.
  void userDone([String? input]) {
    final w = _wait;
    if (w != null && !w.isCompleted) w.complete(input ?? '');
  }

  void cancel() {
    cancelled = true;
    final w = _wait;
    if (w != null && !w.isCompleted) w.complete(null);
    notifyListeners();
  }

  Future<String?> _askUser(ConnectStep s) {
    _set(s, FlowState.action);
    _wait = Completer<String?>();
    return _wait!.future;
  }

  /// 바로가기 버튼.
  Future<void> open(String link) async {
    if (link == 'login') {
      await ops.openLogin(cliTools.firstWhere((t) => t.id == AiFrame.cliOf[target]));
    } else if (link == 'dashboard') {
      if (!await ops.launch('freellmapi')) await ops.openUrl('http://127.0.0.1:31415');
    } else {
      await ops.openUrl(link);
    }
  }

  /// 처음부터(또는 실패한 단계부터) 끝까지 진행한다.
  Future<void> run() async {
    if (running) return;
    running = true;
    cancelled = false;
    try {
      for (final s in steps) {
        if (cancelled) return;
        if (s.state == FlowState.done || s.state == FlowState.skipped) continue;
        if (!s.manual) _set(s, FlowState.running);
        final err = await _exec(s);
        if (cancelled) return;
        if (err != null) {
          _set(s, FlowState.failed, err);
          return;
        }
        if (s.state != FlowState.skipped) _set(s, FlowState.done);
      }
      await ops.finish();
    } finally {
      running = false;
      notifyListeners();
    }
  }

  CliTool get _tool => cliTools.firstWhere((t) => t.id == AiFrame.cliOf[target]);

  Future<String?> _exec(ConnectStep s) async {
    switch (s.id) {
      case 'm.node':
        if (await ops.has(_tool.exe) || await ops.has('npm')) {
          s.state = FlowState.skipped;
          return null;
        }
        final e = await ops.installNode();
        return e == null ? null : T.s('Node.js 설치에 실패했습니다: {0}', [e]);
      case 'm.cli':
        if (await ops.has(_tool.exe)) {
          await ops.installCli(_tool); // 설치됨으로 표시만
          s.state = FlowState.skipped;
          return null;
        }
        final e = await ops.installCli(_tool);
        return e == null ? null : T.s('설치 실패: {0}', [e]);
      case 'm.login':
        // 이미 로그인돼 있으면 안내 없이 넘어간다.
        if (await ops.verifyCli(_tool.id) == null) {
          s.state = FlowState.skipped;
          return null;
        }
        await ops.openLogin(_tool);
        while (true) {
          final r = await _askUser(s);
          if (r == null) return null; // 취소
          _set(s, FlowState.running);
          if (await ops.verifyCli(_tool.id) == null) return null;
          s.detail = T.s('아직 로그인이 확인되지 않습니다. 브라우저에서 승인까지 마친 뒤 다시 로그인 완료를 눌러 주세요.');
        }
      case 'm.verify':
        final e = await ops.verifyCli(_tool.id);
        return e == null ? null : T.s('연결 확인에 실패했습니다: {0}', [e]);
      case 'm.usage':
        if (!await ops.statusHook()) s.state = FlowState.skipped;
        return null;
      case 'f.install':
      case 'o.install':
        final which = s.id.startsWith('f') ? 'freellmapi' : 'ollama';
        if ((await ops.probe(which)).state != FreeState.off || await ops.launch(which)) {
          s.state = FlowState.skipped;
          return null;
        }
        final e = await ops.install(which);
        return e == null ? null : T.s('{0} 설치에 실패했습니다: {1}', [AiFrame.names[which]!, e]);
      case 'f.launch':
      case 'o.launch':
        final which = s.id.startsWith('f') ? 'freellmapi' : 'ollama';
        if ((await ops.probe(which)).state == FreeState.off) {
          await ops.launch(which);
          final st = await ops.waitFor(which);
          if (st.state == FreeState.off) {
            return T.s('{0}가 아직 응답하지 않습니다. 잠시 뒤 다시 시도를 눌러 주세요.', [AiFrame.names[which]!]);
          }
        }
        return null;
      case 'f.key':
        if ((await ops.probe('freellmapi')).ok) {
          s.state = FlowState.skipped;
          return null;
        }
        while (true) {
          final r = await _askUser(s);
          if (r == null) return null;
          if (r.trim().isEmpty) {
            s.detail = T.s('통합 키를 붙여넣어 주세요. (freellmapi-로 시작)');
            continue;
          }
          _set(s, FlowState.running);
          final e = await ops.saveFreeKey(r);
          if (e == null) return null;
          s.detail = e;
        }
      case 'f.providers':
        final st = await ops.probe('freellmapi');
        // 이미 쓸 수 있는 모델이 잡히면 안내를 건너뛴다.
        if (st.models.length > 1) {
          s.state = FlowState.skipped;
          return null;
        }
        await _askUser(s);
        return null;
      case 'f.verify':
        final st = await ops.probe('freellmapi');
        return st.ok ? null : T.s('FreeLLMapi 연결을 확인하지 못했습니다. 다시 시도를 눌러 주세요.');
      case 'o.model':
        final st = await ops.probe('ollama');
        if (st.models.isNotEmpty) {
          s.state = FlowState.skipped;
          return null;
        }
        s.detail = await ops.pullDefaultModel();
        return null;
      case 'o.verify':
        final st = await ops.probe('ollama');
        return st.ok ? null : T.s('Ollama 연결을 확인하지 못했습니다. 다시 시도를 눌러 주세요.');
    }
    return null;
  }
}
