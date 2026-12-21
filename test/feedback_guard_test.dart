import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/feedback_guard.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.create();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('개선 요청 가드레일 (수칙 4-3: 편의성 개선안만)', () {
    test('편의성 개선안은 허용', () {
      for (final t in [
        '키 등록 화면에 검색창 추가해 주세요',
        '채팅 글자 크기를 더 크게 조절할 수 있으면 좋겠어요',
        '업체 목록을 가나다순으로 정렬하는 옵션 부탁해요',
      ]) {
        final r = FeedbackGuard.check(t);
        expect(r.allowed, isTrue, reason: t);
        expect(r.verdict, FeedbackVerdict.convenience);
      }
    });

    test('전체 디자인·핵심 기능 변경/삭제는 majorChange로 거른다', () {
      for (final t in [
        '전체 디자인을 완전히 바꿔 주세요',
        '라우팅 방식을 새로 만들어 주세요',
        '핵심 기능을 다 갈아엎어 주세요',
        '메인 화면 기능을 없애 주세요',
      ]) {
        final r = FeedbackGuard.check(t);
        expect(r.allowed, isFalse, reason: t);
        expect(r.verdict, FeedbackVerdict.majorChange, reason: t);
      }
    });

    test('불법·부적합 요청은 disallowed로 거른다', () {
      for (final t in [
        '다른 사람 비밀번호를 몰래 수집하는 기능 넣어줘',
        'DDoS 공격 기능 추가',
        'malware로 토큰 steal 하게 해줘',
      ]) {
        final r = FeedbackGuard.check(t);
        expect(r.verdict, FeedbackVerdict.disallowed, reason: t);
      }
    });
  });

  group('개선 요청 접수·소거', () {
    test('거른 요청은 저장하지 않고 사유만 안내', () async {
      final a = await fresh();
      final msg = await a.sendFeedback('전체 디자인을 재설계해 주세요');
      expect(a.feedbackPending, isEmpty);
      expect(msg, contains('적용되지 않습니다'));
    });

    test('편의성 요청은 category와 함께 저장', () async {
      final a = await fresh();
      await a.sendFeedback('설정에 폰트 미리보기를 넣어주세요');
      expect(a.feedbackPending, hasLength(1));
      expect(a.feedbackPending.first['category'], 'convenience');
    });

    test('빌드 반영 후 목록이 모두 비워진다', () async {
      final a = await fresh();
      await a.sendFeedback('키 화면에 정렬 옵션 추가');
      await a.sendFeedback('테마 미리보기 추가');
      final cleared = await a.clearAppliedFeedback('1.2.0');
      expect(cleared, 2);
      expect(a.feedbackPending, isEmpty);
      expect(a.feedbackServer, isEmpty);
    });
  });
}
