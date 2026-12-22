import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/app/connect_flow.dart';
import 'package:royalboss/core/free_ai.dart';
import 'package:royalboss/hub/cli.dart';

/// 새 패턴: 연결 마법사에 무작위로 실패를 끼워 넣는다.
/// 설치 실패·늦은 실행·틀린 키·안 된 로그인·중간 취소가 어떤 순서로 와도
///  - 예외 없이 끝나거나 사용자 차례에서 멈추고,
///  - 다시 시도하면 결국 끝까지 가며,
///  - 이미 끝난 단계를 다시 하지 않는다.
class ChaosOps implements ConnectOps {
  ChaosOps(this.r);
  final Random r;
  final calls = <String>[];
  final installed = <String>{};
  int nodeFails = 0, cliFails = 0, freeInstallFails = 0, launchFails = 0, loginTries = 0, keyFails = 0;
  bool freeInstalled = false, freeUp = false, keyed = false, finished = false;

  @override
  Future<bool> has(String exe) async => installed.contains(exe);
  @override
  Future<String?> installNode() async {
    calls.add('node');
    if (nodeFails-- > 0) return 'winget 오류';
    installed.add('npm');
    return null;
  }

  @override
  Future<String?> installCli(CliTool tool) async {
    calls.add('cli');
    if (cliFails-- > 0) return 'npm 오류';
    installed.add(tool.exe);
    return null;
  }

  @override
  Future<void> openLogin(CliTool tool) async => calls.add('login');
  @override
  Future<void> openUrl(String url) async => calls.add('url');
  @override
  Future<String?> verifyCli(String cliId) async => loginTries-- > 0 ? '로그인 안 됨' : null;
  @override
  Future<bool> statusHook() async => r.nextBool();
  @override
  Future<FreeStatus> probe(String which) async => !freeUp
      ? const FreeStatus(FreeState.off)
      : FreeStatus(keyed ? FreeState.connected : FreeState.needsKey, models: keyed ? const ['auto', 'x/y'] : const []);
  @override
  Future<bool> launch(String which) async {
    calls.add('launch');
    if (!freeInstalled) return false;
    if (launchFails-- > 0) return true; // 켜긴 했는데 아직 안 떴다
    freeUp = true;
    return true;
  }

  @override
  Future<String?> install(String which) async {
    calls.add('install');
    if (freeInstallFails-- > 0) return '스토어 오류';
    freeInstalled = true;
    return null;
  }

  @override
  Future<FreeStatus> waitFor(String which) => probe(which);
  @override
  Future<String?> saveFreeKey(String key) async {
    calls.add('key');
    if (keyFails-- > 0) return '키가 틀림';
    keyed = true;
    return null;
  }

  @override
  Future<void> finish() async => finished = true;
}

void main() {
  test('무작위 실패 400판: 예외 없이, 다시 시도하면 반드시 끝까지 간다', () async {
    for (var seed = 0; seed < 400; seed++) {
      final r = Random(seed);
      final target = ['claude', 'gemini', 'openai', 'freellmapi', 'free'][r.nextInt(5)];
      final ops = ChaosOps(r)
        ..nodeFails = r.nextInt(3)
        ..cliFails = r.nextInt(3)
        ..freeInstallFails = r.nextInt(3)
        ..launchFails = r.nextInt(3)
        ..loginTries = r.nextInt(4)
        ..keyFails = r.nextInt(3);
      if (r.nextInt(4) == 0) ops.installed.add('npm');
      if (r.nextInt(5) == 0) ops.freeInstalled = true;
      final flow = ConnectFlow(target, ops);
      final where = 'seed $seed · $target';
      var cancels = 0;

      for (var round = 0; round < 60 && !flow.done; round++) {
        final run = flow.run();
        // 사용자 차례에서 멈췄으면 사람이 할 일을 대신 한다(가끔 빈 값, 가끔 취소).
        for (var i = 0; i < 40; i++) {
          await Future<void>.delayed(Duration.zero);
          if (!flow.running) break;
          final cur = flow.current;
          if (cur == null || cur.state != FlowState.action) continue;
          final dice = r.nextInt(10);
          if (dice == 0 && cancels < 3) {
            cancels++;
            flow.cancel();
          } else if (cur.wantsInput) {
            flow.userDone(dice == 1 ? '   ' : 'freellmapi-key${r.nextInt(999)}');
          } else {
            flow.userDone();
          }
        }
        if (flow.running) flow.cancel(); // 혹시 남았으면 풀어 준다
        await run.timeout(const Duration(seconds: 5), onTimeout: () => fail('$where: 마법사가 멈춰서 끝나지 않음'));
        expect(flow.running, false, reason: where);
        final states = flow.steps.map((s) => s.state).toList();
        expect(states.where((s) => s == FlowState.failed).length, lessThanOrEqualTo(1), reason: '$where: 실패는 한 단계에서만');
        // 실패했거나 멈춘 단계 뒤쪽은 아직 손대지 않은 상태여야 한다.
        final stop = states.indexWhere((s) => s != FlowState.done && s != FlowState.skipped);
        if (stop >= 0) {
          expect(states.skip(stop + 1).every((s) => s == FlowState.waiting), true, reason: '$where: 순서를 건너뛰지 않는다 $states');
        }
      }
      expect(flow.done, true, reason: '$where: 다시 시도하면 끝까지 가야 한다 ${flow.steps.map((s) => '${s.id}=${s.state.name}').join(', ')}');
      expect(ops.finished, true, reason: where);
      expect(ops.calls.where((c) => c == 'install').length, lessThanOrEqualTo(3), reason: '$where: 설치를 쓸데없이 되풀이하지 않는다');
    }
  });
}
