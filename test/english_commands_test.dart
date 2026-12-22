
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
  _extra();
  _extra2();
  _extra3();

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

/// 추가 개선(6라운드): 개인정보/코드 보호 토글, 프로젝트 연결을 영어로도.
void _extra() {
  test('영어로 개인정보 차단·코드 보호 토글', () async {
    final a = await fresh();
    await a.send('privacy block off');
    expect(a.settings.blockPii, isFalse);
    await a.send('privacy protection on');
    expect(a.settings.blockPii, isTrue);
    await a.send('code protection off');
    expect(a.settings.protectProjectCode, isFalse);
    await a.send('code protection on');
    expect(a.settings.protectProjectCode, isTrue);
  });

  test('영어로 프로젝트 연결(허브 아닐 때 안내)', () async {
    final a = await fresh();
    await a.send('connect project');
    expect(a.chat.where((m) => m.role == 'assistant'), isNotEmpty);
    // 한국어 회귀
    await a.send('프로젝트 연결해줘');
    expect(a.chat.where((m) => m.role == 'assistant'), isNotEmpty);
  });
}

void _extra2() {
  test('영어로 데이터 레지던시 설정', () async {
    final a = await fresh();
    await a.send('data residency korea');
    expect(a.settings.dataRegion, 'kr');
    await a.send('keep data in europe');
    expect(a.settings.dataRegion, 'eu');
    await a.send('data anywhere');
    expect(a.settings.dataRegion, 'any');
    // 한국어 회귀
    await a.send('데이터 지역 일본으로');
    expect(a.settings.dataRegion, 'jp');
  });
}

void _extra3() {
  test('영어로 기능 개선 요청(feedback:)', () async {
    final a = await fresh();
    final before = a.feedbackPending.length;
    await a.send('feedback: make the settings text a bit bigger');
    expect(last(a), isNotEmpty);
    expect(a.feedbackPending.length, before + 1,
        reason: '영어 feedback: 명령이 개선 요청으로 접수돼야 함');
    // 한국어 회귀
    await a.send('개선 요청: 버튼 간격을 조금 넓혀 주세요');
    expect(a.feedbackPending.length, before + 2);
  });
}
