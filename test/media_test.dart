import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/media.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.create();
}

String lastSay(AppState a) => a.chat.lastWhere((m) => m.role == 'assistant').content;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('생성형 미디어 (만들기)', () {
    test('사람 말에서 종목(모달리티)을 알아낸다', () {
      expect(MediaGen.modalityOf('고양이 이미지 만들어줘'), 'image');
      expect(MediaGen.modalityOf('신나는 노래 작곡해줘'), 'music');
      expect(MediaGen.modalityOf('바다 동영상 만들어'), 'video');
      expect(MediaGen.modalityOf('의자 3d 모델링 해줘'), '3d');
      expect(MediaGen.modalityOf('캐릭터 애니메이션 만들어줘'), 'animation');
      expect(MediaGen.modalityOf('오늘 날씨 어때'), isNull);
    });

    test('카탈로그에 종목별 미디어 업체가 사전설치된다', () async {
      final a = await fresh();
      final img = a.catalog.providers.where((p) => p.modality == 'image').toList();
      expect(img.length, greaterThanOrEqualTo(2), reason: '이미지는 2곳 이상(키리스 포함)');
      expect(a.catalog.providers.any((p) => p.modality == 'music'), isTrue);
      expect(a.catalog.providers.any((p) => p.modality == 'video'), isTrue);
      expect(a.catalog.providers.any((p) => p.modality == '3d'), isTrue);
      expect(a.catalog.providers.any((p) => p.modality == 'animation'), isTrue);
    });

    test('키 없이 바로 되는 이미지 생성(Pollinations) — URL 반환', () async {
      final a = await fresh();
      final r = await a.media.generate('image', '빨간 사과');
      expect(r.ok, isTrue);
      expect(r.kind, 'url');
      expect(r.url, contains('image.pollinations.ai'));
      expect(r.url, contains(Uri.encodeComponent('빨간 사과')));
    });

    test('채팅 명령 "이미지 만들어줘"가 생성으로 이어진다', () async {
      final a = await fresh();
      await a.send('노을진 바다 이미지 만들어줘');
      expect(lastSay(a), contains('image.pollinations.ai'));
    });

    test('페일오버는 같은 종목 안에서만 — 앞 업체가 막히면 같은 종목 다음으로', () async {
      final a = await fresh();
      // 이미지 1순위(pollinations)를 일시 차단 → 같은 이미지 종목의 다음 업체가 앞으로
      a.router.usageOf('pollinations-image').circuitUntil = DateTime.now().add(const Duration(minutes: 5));
      final order = a.router.mediaOrdered('image');
      expect(order.isNotEmpty, isTrue);
      expect(order.first.id, isNot('pollinations-image'), reason: '막힌 업체는 뒤로');
      expect(order.every((p) => p.modality == 'image'), isTrue, reason: '전부 이미지 종목');
    });

    test('텍스트 대화 라우팅은 미디어 업체를 섞지 않는다', () async {
      final a = await fresh();
      final text = a.router.ordered('auto');
      expect(text.every((p) => p.modality == 'text'), isTrue);
      expect(text.any((p) => p.id == 'pollinations-image'), isFalse);
    });

    test('생성 프롬프트의 개인정보는 가린 뒤 외부 업체로 보낸다', () async {
      final a = await fresh();
      final out = <String>[];
      await a.generateMedia('image', '내 이메일 a.b@c.com 로고 만들어줘', out.add);
      // 안내 + 감사로그 + 결과 URL에 원문 이메일이 없어야 함(가림 적용).
      expect(out.any((s) => s.contains('가린')), isTrue);
      expect(a.router.auditLog.any((e) => e['action'] == 'pii_masked_media'), isTrue);
      final urlLine = out.lastWhere((s) => s.contains('pollinations.ai'));
      expect(urlLine.contains('a.b@c.com'), isFalse, reason: '원문 이메일이 새면 안 됨');
    });

    test('코드 보호가 켜져 있으면 프로젝트 코드는 생성 AI로 보내지 않는다', () async {
      final a = await fresh();
      expect(a.settings.protectProjectCode, isTrue); // 기본 켬
      final out = <String>[];
      await a.generateMedia(
          'image', 'import "dart:io"; class Foo { void run() => print(1); } 이걸 그림으로', out.add);
      expect(out.any((s) => s.contains('코드 보호')), isTrue);
      expect(out.any((s) => s.contains('pollinations.ai')), isFalse, reason: '전송 안 함');
      expect(a.router.auditLog.any((e) => e['action'] == 'code_blocked_media'), isTrue);
    });
  });
}
