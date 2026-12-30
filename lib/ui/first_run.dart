import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../app/local_runtime.dart';
import '../core/free_ai.dart';
import '../core/i18n.dart';
import '../core/local_center.dart';
import '../core/session_import.dart';

/// v1.5.6 첫 실행. 사용자가 하는 일은 구글 로그인 한 번뿐이고 나머지는 자동으로 이어진다.
///
///  1. 구글 로그인 한 번 (관리자 서버가 구글 로그인을 켰을 때. OTP 없음)
///  2. PC 사양 조사 → 로컬 AI 몸체 설치(총괄). 이미 설치된 모델이 있으면 그것부터 쓴다.
///  3. 둘째 로컬 AI → 이 PC에서 쓰던 Claude Code·Codex·Gemini 프로젝트·세션 가져오기
///  4. 무료 API 연결(반자동: 키가 필요 없는 것은 바로, 키가 필요한 것만 안내)
///  5. 끝 → 메인 화면. 이후에는 다시 나오지 않는다.
class FirstRun extends StatefulWidget {
  const FirstRun(this.app, {super.key});
  final AppState app;

  /// 테스트에서는 끈다(새 설정으로 띄우는 화면 테스트가 첫 실행에 막히지 않게).
  static bool enabled = !Platform.environment.containsKey('FLUTTER_TEST');

  /// 테스트용: 화면만 띄우고 설치 단계는 돌리지 않는다.
  static bool autoRun = true;

  @override
  State<FirstRun> createState() => _FirstRunState();
}

enum _St { wait, run, ok, skip, fail }

class _FirstRunState extends State<FirstRun> {
  AppState get app => widget.app;
  final st = List<_St>.filled(4, _St.wait);
  final note = List<String>.filled(4, '');
  int step = 0;
  bool needLogin = false;

  @override
  void initState() {
    super.initState();
    if (FirstRun.autoRun) unawaited(_go());
  }

  void _set(int i, _St s, [String n = '']) {
    if (!mounted) return;
    setState(() {
      st[i] = s;
      if (n.isNotEmpty) note[i] = n;
    });
  }

  Future<void> _go() async {
    // 1. 구글 로그인
    step = 0;
    if (app.chatUnlocked) {
      _set(0, _St.ok, T.s('로그인되어 있어요'));
    } else if (app.settings.googleRequired) {
      setState(() => needLogin = true);
      _set(0, _St.run, T.s('아래 버튼으로 구글 계정에 한 번 로그인해 주세요'));
      return; // 로그인 버튼이 _afterLogin()으로 이어 간다
    } else {
      _set(0, _St.skip, T.s('관리자 서버가 구글 로그인을 켜면 여기서 한 번만 로그인해요'));
    }
    await _rest();
  }

  Future<void> _login() async {
    _set(0, _St.run, T.s('브라우저에서 로그인하는 중…'));
    try {
      final r = await app.groupEnroll('');
      if (!mounted) return;
      setState(() => needLogin = false);
      _set(0, r == 'allowed' ? _St.ok : _St.skip, r == 'allowed' ? T.s('로그인했어요') : T.s('관리자 승인을 기다리는 중이에요. 설정은 계속 진행해요'));
    } catch (e) {
      _set(0, _St.fail, T.s('로그인하지 못했어요: {0}', [e]));
      return;
    }
    await _rest();
  }

  Future<void> _rest() async {
    final rt = app.local;
    // 2. 로컬 AI 몸체(총괄)
    step = 1;
    String? main;
    if (!LocalRuntime.supported()) {
      _set(1, _St.skip, T.s('이 기기에서는 로컬 AI를 쓰지 않아요'));
    } else {
      try {
        _set(1, _St.run, T.s('PC 사양을 재는 중…'));
        final spec = await rt.readSpec();
        final tier = switch (spec.tier) { SpecTier.high => T.s('고사양'), SpecTier.mid => T.s('중사양'), SpecTier.low => T.s('저사양') };
        // 이 PC에 이미 있는 것을 먼저 쓴다. 한 PC에 로컬 AI 프로그램·모델을 여러 개 새로 깔지 않는다.
        final others = rt.otherRuntimes();
        if (!rt.installedOllama && !await rt.up()) {
          if (others.isNotEmpty) {
            throw T.s('이 PC에 이미 {0}이(가) 있어 새로 설치하지 않았어요. 그 프로그램 연결은 다음 버전에서 해요', [others.join(', ')]);
          }
          _set(1, _St.run, T.s('{0} · 로컬 AI 런타임(Ollama) 설치 중…', [tier]));
          if (!await rt.installOllama()) throw T.s('Ollama 설치 실패');
        }
        if (await rt.startAll() == 'other_running') throw rt.lastBlocked ?? '';
        final inst = await rt.installed();
        main = LocalCenter.pickExisting(inst, spec);
        if (main == null) {
          // 받아 둔 모델이 하나도 없을 때만 추천 모델 하나를 받는다.
          main = LocalCenter.recommend(spec).first.tag;
          if (!await rt.pull(main, progress: (p) => _set(1, _St.run, T.s('{0} · 추천 {1} 받는 중 {2}%', [tier, main, p])))) {
            throw rt.lastBlocked ?? T.s('{0} 받기 실패', [main]);
          }
        }
        _set(1, _St.ok, T.s('{0} · 총괄 로컬 AI: {1}', [tier, main]));
      } catch (e) {
        _set(1, _St.fail, T.s('로컬 AI 설치를 마치지 못했어요: {0}. 나중에 채팅에 "로컬 AI 설치해줘"라고 하면 이어서 해요', [e]));
      }
    }

    // 3. 둘째 로컬 AI + 쓰던 프로젝트·세션 가져오기
    step = 2;
    try {
      String? second;
      if (main != null && rt.spec != null) {
        // 둘째 로컬 AI는 이미 받아 둔 모델에서만 고른다(새로 받지 않음).
        final picks = LocalCenter.recommend(rt.spec!).map((m) => m.tag).toList();
        final inst = (await rt.installed()).where((m) => m != main && !m.startsWith('rb-')).toList();
        second = inst.where(picks.contains).firstOrNull ?? LocalCenter.pickExisting(inst, rt.spec!);
        app.settings.localPriority = [main, ?second];
        await app.settings.save();
        await rt.applyPlan();
      }
      _set(2, _St.run, T.s('쓰던 프로젝트·세션을 찾는 중…'));
      await app.refreshImported();
      final g = SessionImport.bySource(app.imported);
      final found = [
        for (final e in g.entries) '${SessionImport.sourceNames[e.key]} ${e.value.length}/${e.value.fold<int>(0, (a, p) => a + p.sessions.length)}'
      ];
      _set(2, _St.ok, [
        if (second != null) T.s('둘째 로컬 AI: {0}', [second]),
        found.isEmpty ? T.s('이 PC에서 쓰던 기록이 없어요') : T.s('가져옴(프로젝트/세션): {0}', [found.join(' · ')]),
      ].join('\n'));
      await app.refreshLocalBoard();
    } catch (e) {
      _set(2, _St.fail, T.s('가져오기를 마치지 못했어요: {0}', [e]));
    }

    // 4. 무료 API(반자동)
    step = 3;
    _set(3, _St.run, T.s('무료 AI를 찾는 중…'));
    await app.refreshFrame();
    if (app.frameConnected('freellmapi')) {
      _set(3, _St.ok, T.s('FreeLLMapi 연결됨'));
    } else if (app.freeHub.freeLlmApi.state == FreeState.needsKey) {
      // 실행은 찾았고 통합 키만 없다(키 없이도 목록은 응답한다).
      _set(3, _St.run, T.s('FreeLLMapi를 찾았어요. 키만 넣으면 돼요. 아래 "무료 AI 연결"을 누르면 키 넣기까지 안내해요'));
    } else {
      _set(3, _St.skip, T.s('FreeLLMapi가 아직 없어요. 아래 "무료 AI 연결"을 누르면 설치·키 안내까지 이어서 해요'));
    }
    step = 4;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final titles = [
      T.s('구글 로그인 한 번'),
      T.s('PC 사양 조사 → 로컬 AI 몸체 설치 (총괄)'),
      T.s('둘째 로컬 AI → 쓰던 프로젝트·세션 가져오기'),
      T.s('무료 API 연결 (반자동)'),
    ];
    Widget icon(_St s) => switch (s) {
          _St.ok => const Icon(Icons.check_circle, color: Color(0xFF16A34A)),
          _St.run => const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
          _St.skip => Icon(Icons.remove_circle_outline, color: cs.onSurfaceVariant),
          _St.fail => Icon(Icons.error_outline, color: cs.error),
          _St.wait => Icon(Icons.radio_button_unchecked, color: cs.outline),
        };
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(key: const Key('firstRun'), padding: const EdgeInsets.all(24), shrinkWrap: true, children: [
          Text(T.s('ROYALBOSS 첫 설정'), style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(T.s('구글 로그인 한 번이면 끝이에요. 나머지는 자동으로 진행돼요.'), style: TextStyle(color: cs.onSurfaceVariant)),
          const SizedBox(height: 16),
          for (var i = 0; i < 4; i++)
            Card(
              child: ListTile(
                key: Key('firstRun.step$i'),
                leading: icon(st[i]),
                title: Text('${i + 1}. ${titles[i]}', style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: note[i].isEmpty ? null : Text(note[i]),
              ),
            ),
          const SizedBox(height: 12),
          if (needLogin)
            FilledButton.icon(
              key: const Key('firstRun.login'),
              onPressed: _login,
              icon: const Icon(Icons.login),
              label: Text(T.s('구글 계정으로 로그인')),
            ),
          if (step >= 4) ...[
            if (!app.frameConnected('freellmapi'))
              OutlinedButton.icon(
                key: const Key('firstRun.free'),
                onPressed: () => app.connectFrame('freellmapi'),
                icon: const Icon(Icons.hub_outlined),
                label: Text(T.s('무료 AI 연결')),
              ),
            const SizedBox(height: 8),
            FilledButton(key: const Key('firstRun.done'), onPressed: app.finishSetup, child: Text(T.s('시작하기'))),
          ] else
            TextButton(
              key: const Key('firstRun.later'),
              onPressed: app.finishSetup,
              child: Text(T.s('나중에 마저 하기 (설치는 뒤에서 계속돼요)')),
            ),
        ]),
      ),
    );
  }
}
