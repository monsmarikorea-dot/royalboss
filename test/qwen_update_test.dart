import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/qwen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Qwen 새 버전 알림(옵트인): 관리자가 태그를 알리면 클라이언트에 알림만 뜨고,
/// 누를 때만 새 모델을 받아 바꾼다. 안 누르거나 받기에 실패하면 기존 버전 그대로.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Directory tmp;
  late AdminServer s;
  late AppState app;
  final pulled = <String>[];

  setUp(() async {
    pulled.clear();
    tmp = Directory.systemTemp.createTempSync('rb_qwen');
    s = AdminServer(File('${tmp.path}/admin.json'));
    await s.load();
    await s.start(port: 0);
    SharedPreferences.setMockInitialValues({});
    app = await AppState.create();
    app.settings.adminUrl = 'http://127.0.0.1:${s.port}';
    await app.catalog.addProviders([Qwen.providerFor(const QwenPlan(QwenMode.ollama, model: 'qwen3'))!]);
    app.settings.qwenInstalledTag = 'qwen3';
  });
  tearDown(() async {
    await s.stop();
    tmp.deleteSync(recursive: true);
  });

  String model() => app.catalog.byId('local-qwen')!.models.single;

  test('알림 없음 → 관리자가 새 태그를 알리면 알림만 뜨고 모델은 그대로', () async {
    await app.groupRefresh();
    expect(app.qwenUpdateAvailable, isFalse);
    await s.setQwenLatestTag('qwen3.5');
    await app.groupRefresh();
    expect(app.qwenUpdateAvailable, isTrue);
    expect(model(), 'qwen3', reason: '누르기 전에는 기존 버전');
    expect(pulled, isEmpty);
  });

  test('업데이트를 누르면 새 모델을 받아 바꾸고 알림이 사라진다', () async {
    await s.setQwenLatestTag('qwen3.5');
    await app.groupRefresh();
    app.qwenPuller = (t) async {
      pulled.add(t);
      return true;
    };
    expect(await app.updateQwen(), contains('새 버전으로'));
    expect(pulled, ['qwen3.5']);
    expect(model(), 'qwen3.5');
    expect(app.catalog.byId('local-qwen')!.name, Qwen.label, reason: '표기는 항상 Qwen 최신버전');
    expect(app.qwenUpdateAvailable, isFalse);
  });

  test('받기에 실패하면 기존 버전을 그대로 쓴다', () async {
    await s.setQwenLatestTag('qwen3.5');
    await app.groupRefresh();
    app.qwenPuller = (t) async => false;
    expect(await app.updateQwen(), contains('기존 버전'));
    expect(model(), 'qwen3');
    expect(app.qwenUpdateAvailable, isTrue, reason: '다음에 다시 시도할 수 있게 알림 유지');
  });
}
