import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:royalboss/admin/admin_ai.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/catalog.dart';
import 'package:royalboss/core/router.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 관리자 AI 채팅의 '말로 일정 잡기' (로컬 명령 경로만 — 외부 AI 호출 안 함).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Directory tmp;
  late AdminServer s;
  late AdminAssistant ai;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tmp = Directory.systemTemp.createTempSync('rb_adminai');
    s = AdminServer(File('${tmp.path}/a.json'));
    await s.load();
    final settings = await Settings.load();
    final router = LlmRouter(Catalog(settings)..providers.clear(), settings);
    ai = AdminAssistant(s, router);
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  test('매일/시간마다/분마다 리서치·업데이트 일정을 말로 잡는다', () async {
    expect(await ai.handle('매일 새 업체 리서치해줘'), contains('정기 작업'));
    expect(await ai.handle('6시간마다 업데이트 점검 잡아줘'), contains('정기 작업'));
    expect(await ai.handle('30분마다 리서치 예약'), contains('정기 작업'));
    final list = s.schedules.cast<Map>();
    expect(list.length, 3);
    expect(list.any((x) => x['kind'] == 'update' && x['everyMinutes'] == 360), isTrue);
    expect(list.any((x) => x['kind'] == 'research' && x['everyMinutes'] == 1440), isTrue);
    expect(list.any((x) => x['everyMinutes'] == 30), isTrue);
  });

  test('일정 보여주고 번호로 취소한다', () async {
    await ai.handle('매일 리서치해줘');
    final show = await ai.handle('일정 보여줘');
    expect(show, contains('1.'));
    expect(await ai.handle('일정 1번 취소'), contains('취소'));
    expect(s.schedules, isEmpty);
  });

  test('간격 없이 잡으려 하면 되묻는다', () async {
    expect(await ai.handle('정기 리서치 잡아줘'), contains('얼마나 자주'));
    expect(s.schedules, isEmpty);
  });
}
