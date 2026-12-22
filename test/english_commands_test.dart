
import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 개선: 가장 흔한 명령을 영어로도 알아듣는다(답변은 설정 언어로). 한국어 명령은 그대로 동작.
Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.create();
}

String last(AppState a) => a.chat.lastWhere((m) => m.role == 'assistant').content;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => T.lang = 'ko');

  test('영어로 자동/수동 전환', () async {
    final a = await fresh();
    await a.send('manual switch');
    expect(a.settings.switchMode, 'manual');
    await a.send('switch to auto');
    expect(a.settings.switchMode, 'auto');
  });

  test('영어로 언어 바꾸기', () async {
    final a = await fresh();
    await a.send('change to english');
    expect(a.settings.lang, 'en');
    await a.send('switch to korean');
    expect(a.settings.lang, 'ko');
    await a.send('change to japanese');
    expect(a.settings.lang, 'ja');
  });

  test('영어로 글자 크기·대화 지우기·상태', () async {
    final a = await fresh();
    await a.send('bigger font');
    expect(a.settings.fontScale, greaterThan(1.0));
    a.chat.add(ChatMessage('user', 'hi'));
    await a.send('clear chat');
    expect(a.chat.where((m) => m.content == 'hi'), isEmpty);
    await a.send('status');
    expect(last(a), isNotEmpty);
  });

  test('한국어 명령은 그대로 동작(회귀)', () async {
    final a = await fresh();
    await a.send('수동 전환');
    expect(a.settings.switchMode, 'manual');
    await a.send('영어로 바꿔');
    expect(a.settings.lang, 'en');
    await a.send('한국어로 바꿔');
    expect(a.settings.lang, 'ko');
  });
}
