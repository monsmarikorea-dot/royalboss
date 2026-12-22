/// 기능 개선 요청 가드레일 (개발 수칙 4-3).
///
/// 사용자가 보내는 "개선 요청"은 **현 기능의 편의성 개선안만** 허용한다.
/// 다음은 자동으로 걸러 사용자에게 알려 준다(요청 자체는 보관하되 flagged로 표시):
///  - 주요 기능/전체 디자인/사용 중 기능의 **변경·삭제**
///  - 불법·부적합(해킹·악성코드·개인정보 탈취·불법 콘텐츠 등) 기능 추가
///
/// 순수 함수라 UI/저장소 없이 단위 테스트할 수 있다.
library;

import 'i18n.dart';

enum FeedbackVerdict {
  /// 편의성 개선안 — 다음 빌드 대상.
  convenience,

  /// 주요 기능/전체 디자인/핵심 동작의 변경·삭제 요청 — 정책상 적용 불가.
  majorChange,

  /// 불법·부적합 요청 — 적용 불가.
  disallowed,
}

class FeedbackGuardResult {
  final FeedbackVerdict verdict;
  final String reason;
  const FeedbackGuardResult(this.verdict, this.reason);

  bool get allowed => verdict == FeedbackVerdict.convenience;
  String get category => verdict.name;
}

class FeedbackGuard {
  // 불법·부적합 신호.
  static final List<RegExp> _disallowed = [
    RegExp(r'해킹|크랙|탈취|뚫|우회(?!.*없)|멀웨어|악성|바이러스|랜섬|디도스|ddos', caseSensitive: false),
    RegExp(r'개인정보.*(수집|빼|유출|전송)|비밀번호.*(수집|빼)|몰래|도청|감청', caseSensitive: false),
    RegExp(r'불법|음란|아동|도박|마약|폭탄|무기\s*제조', caseSensitive: false),
    RegExp(r'hack|crack|malware|exploit|keylog|steal\s+(password|token|key)', caseSensitive: false),
  ];

  // 주요 변경/삭제 신호 (편의성 "추가·개선"이 아니라 기존 것을 바꾸거나 없애는 요청).
  static final RegExp _removeVerb =
      RegExp(r'(없애|제거|삭제|빼\s*줘|빼\s*버|지워|없앴|지웠|remove|delete|drop)', caseSensitive: false);
  static final RegExp _replaceVerb = RegExp(
      r'(완전히?\s*)?(바꿔|교체|갈아|엎어|새로\s*만들|재설계|다\s*바꿔|전면\s*개편|redesign|rewrite|rebuild|overhaul)',
      caseSensitive: false);
  static final RegExp _coreNoun = RegExp(
      r'(전체|메인|핵심|기본)\s*(디자인|구조|기능|화면|레이아웃)|라우팅\s*방식|보안\s*(모델|정책)|아키텍처|architecture|whole\s+design|core\s+feature',
      caseSensitive: false);

  static FeedbackGuardResult check(String text) {
    final t = text.trim();
    if (t.isEmpty) return const FeedbackGuardResult(FeedbackVerdict.convenience, '');

    for (final re in _disallowed) {
      if (re.hasMatch(t)) {
        return FeedbackGuardResult(
            FeedbackVerdict.disallowed, T.s('불법·부적합 기능은 추가할 수 없습니다'));
      }
    }

    // 핵심 대상을 바꾸거나 없애려는 요청.
    if (_coreNoun.hasMatch(t) && (_replaceVerb.hasMatch(t) || _removeVerb.hasMatch(t))) {
      return FeedbackGuardResult(
          FeedbackVerdict.majorChange, T.s('전체 디자인·핵심 기능 변경은 개선 요청으로 적용되지 않습니다'));
    }
    // 기능 자체를 없애 달라는 요청.
    if (_removeVerb.hasMatch(t) && RegExp(r'기능|메뉴|화면|버튼').hasMatch(t)) {
      return FeedbackGuardResult(
          FeedbackVerdict.majorChange, T.s('기존 기능 삭제는 개선 요청으로 적용되지 않습니다'));
    }

    return FeedbackGuardResult(FeedbackVerdict.convenience, T.s('편의성 개선안으로 접수되었습니다'));
  }
}
