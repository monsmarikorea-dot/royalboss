import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 채팅 명령 답변이 고른 언어로 나오는지: 같은 명령을 5개 언어로 돌려 비교한다.
/// (명령 인식 자체는 한국어·일부 영어 키워드. 답변만 언어를 따른다.)
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());
  tearDown(() => T.lang = 'ko');

  const commands = ['상태', '도움말', '테마 3', '테마 99', '글자 크게', '멈춰', '자동 전환', '수동 전환', '개인정보 차단 켜', '코드 보호 꺼', '시간대 서울', '데이터 지역 한국', '데이터 지역 제한없음'];
  final hangul = RegExp('[가-힣]');

  Future<Map<String, String>> run(String lang) async {
    SharedPreferences.setMockInitialValues({});
    final a = await AppState.create();
    a.settings.lang = lang;
    T.lang = lang;
    final out = <String, String>{};
    for (final c in commands) {
      await a.send(c);
      out[c] = a.chat.lastWhere((m) => m.role == 'assistant').content;
    }
    return out;
  }

  test('같은 명령 13개: 한국어 답과 다른 4개 언어 답이 모두 나오고 서로 다르다', () async {
    final ko = await run('ko');
    for (final c in commands) {
      expect(ko[c], isNotEmpty, reason: c);
    }
    for (final lang in ['en', 'ja', 'zh', 'de']) {
      final r = await run(lang);
      for (final c in commands) {
        expect(r[c], isNotEmpty, reason: '$lang/$c');
        expect(r[c], isNot(ko[c]), reason: '$lang/$c 가 한국어 답 그대로');
        // 도움말은 한국어 명령 예시를 일부러 남긴다. 그 밖의 답에는 한국어가 없어야 한다.
        if (c != '도움말') expect(hangul.hasMatch(r[c]!), isFalse, reason: '$lang/$c → ${r[c]}');
      }
    }
  });

  test('언어를 바꾼 뒤에도 설정은 실제로 바뀐다(답만 번역, 동작은 동일)', () async {
    SharedPreferences.setMockInitialValues({});
    final a = await AppState.create();
    T.lang = 'de';
    await a.send('수동 전환');
    expect(a.settings.switchMode, 'manual');
    await a.send('자동 전환');
    expect(a.settings.switchMode, 'auto');
    await a.send('개인정보 차단 꺼');
    expect(a.settings.blockPii, isFalse);
    await a.send('개인정보 차단 켜');
    expect(a.settings.blockPii, isTrue);
  });
}
