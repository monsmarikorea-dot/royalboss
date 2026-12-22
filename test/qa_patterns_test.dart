import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/themes.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 사람이 하는 검수(수동 QA) 패턴을 흉내 낸 심도 테스트.
/// 경계값·지저분한 입력·빠른 반복·오프라인(중단) 등 "다양한 패턴"으로 핵심 명령을 두드린다.
Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.create();
}

String lastSay(AppState a) => a.chat.lastWhere((m) => m.role == 'assistant').content;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  group('경계값 (boundary)', () {
    test('테마 1·20은 되고 0·21은 거부', () async {
      final a = await fresh();
      await a.send('테마 1');
      expect(a.settings.theme, 0);
      await a.send('테마 ${themes.length}');
      expect(a.settings.theme, themes.length - 1);
      await a.send('테마 0');
      expect(lastSay(a), contains('1~${themes.length}'));
      await a.send('테마 ${themes.length + 1}');
      expect(lastSay(a), contains('1~${themes.length}'));
    });

    test('글자 크기·시간대는 범위를 벗어나도 안전하게 clamp', () async {
      final a = await fresh();
      await a.send('글자 500%');
      expect(a.settings.fontScale, lessThanOrEqualTo(1.45));
      await a.send('글자 10%');
      expect(a.settings.fontScale, greaterThanOrEqualTo(0.85));
      await a.send('시간대 +20'); // UTC+14 상한
      expect(a.settings.tzOffsetMinutes, lessThanOrEqualTo(840));
      await a.send('시간대 -20'); // UTC-12 하한
      expect(a.settings.tzOffsetMinutes, greaterThanOrEqualTo(-720));
    });
  });

  group('지저분한 입력 (dirty input)', () {
    test('앞뒤 공백·느낌표·대소문자 섞여도 알아듣는다', () async {
      final a = await fresh();
      await a.send('   테마   3   ');
      expect(a.settings.theme, 2);
      await a.send('멈춰!!!');
      expect(lastSay(a), contains('멈췄'));
      await a.send('STOP');
      expect(lastSay(a), contains('멈췄'));
      await a.send('데이터 지역 한국으로!!');
      expect(a.settings.dataRegion, 'kr');
    });
  });

  group('빠른 반복 (rapid repeat)', () {
    test('같은 설정을 연달아 10번 바꿔도 안정적', () async {
      final a = await fresh();
      for (var i = 0; i < 10; i++) {
        await a.send('테마 ${(i % themes.length) + 1}');
      }
      expect(a.settings.theme, (9 % themes.length));
    });
  });

  group('오프라인·중단 (graceful fail)', () {
    test('쓸 수 있는 AI가 없을 때 일반 대화는 멈추지 않고 안내만 한다', () async {
      final a = await fresh();
      a.catalog.providers.clear();
      await a.send('안녕 오늘 날씨 어때'); // 명령 아님 → 대화로 넘어가지만 업체가 없음
      expect(a.chat.where((m) => m.role == 'assistant'), isNotEmpty, reason: '크래시 없이 응답(안내) 생성');
    });

    test('멈춤 명령은 업체 유무와 무관하게 항상 동작', () async {
      final a = await fresh();
      a.catalog.providers.clear();
      await a.send('그만해');
      expect(lastSay(a), contains('멈췄'));
    });
  });
}
