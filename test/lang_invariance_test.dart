import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_ai.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/catalog.dart';
import 'package:royalboss/core/group_auth.dart';
import 'package:royalboss/core/i18n.dart';
import 'package:royalboss/core/router.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 4차 반복 테스트(새 패턴): 언어만 바꿔 같은 일을 시키고, 결과 상태가 한국어 때와 똑같은지 본다.
/// (문구는 번역되지만 동작이 문구에 기대면 안 된다.)
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());
  tearDown(() => T.lang = 'ko');

  final hangul = RegExp('[가-힣]');

  for (final lang in ['ko', 'en', 'ja', 'zh', 'de']) {
    test('$lang: 그룹 신청 → 허용 → 열림 → 차단 → 잠김 (실서버)', () async {
      final tmp = Directory.systemTemp.createTempSync('rb_lang');
      final s = AdminServer(File('${tmp.path}/admin.json'));
      await s.load();
      await s.start(port: 0);
      addTearDown(() async {
        await s.stop();
        tmp.deleteSync(recursive: true);
      });
      final base = 'http://127.0.0.1:${s.port}';
      await s.createGroup('Sales');
      SharedPreferences.setMockInitialValues({});
      final st = await Settings.load();
      st.lang = lang;
      T.lang = lang;
      final a = GroupAuth(st, candidates: () async => [base]);

      expect(await a.signInAndEnroll('Sales', device: 'PC-1'), 'pending');
      expect(a.chatUnlocked, isFalse);
      expect(a.lockReason, isNotEmpty);
      if (lang != 'ko') expect(hangul.hasMatch(a.lockReason), isFalse, reason: a.lockReason);
      final id = '${s.members.cast<Map>().single['email']}';
      await s.setMemberAllowed(id, true);
      expect(await a.refreshStatus(), 'allowed');
      expect(a.chatUnlocked, isTrue);
      final tok = st.accountToken;
      expect((await http.get(Uri.parse('$base/api/me'), headers: {'authorization': 'Bearer $tok'})).statusCode, 200);
      await s.blockAccount(id, true);
      expect((await http.get(Uri.parse('$base/api/me'), headers: {'authorization': 'Bearer $tok'})).statusCode, 401);
      expect(await a.refreshStatus(), 'blocked');
      expect(a.chatUnlocked, isFalse);
      // 없는 그룹은 어느 언어에서나 거절
      SharedPreferences.setMockInitialValues({});
      final st2 = await Settings.load();
      st2.lang = lang;
      final b = GroupAuth(st2, candidates: () async => [base]);
      T.lang = lang; // 설정을 읽으면 언어가 기본으로 돌아가므로 다시 맞춘다
      Object? err;
      try {
        await b.signInAndEnroll('Nope', device: 'PC-2');
      } catch (e) {
        err = e;
      }
      expect(err, isNotNull, reason: '없는 그룹은 신청 자체가 안 됨');
      if (lang != 'ko') expect(hangul.hasMatch('$err'), isFalse, reason: '$err');
      expect(s.members.length, 1);
    });

    test('$lang: 관리자 AI 비서에 같은 명령 → 같은 서버 상태', () async {
      SharedPreferences.setMockInitialValues({});
      final tmp = Directory.systemTemp.createTempSync('rb_langai');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final s = AdminServer(File('${tmp.path}/a.json'));
      await s.load();
      final settings = await Settings.load();
      settings.lang = lang;
      T.lang = lang;
      final ai = AdminAssistant(s, LlmRouter(Catalog(settings)..providers.clear(), settings));

      final replies = <String>[
        await ai.handle('계정 만들어 kim 비밀번호 abcd1234efgh'),
        await ai.handle('kim 개인정보 claude 허용'),
        await ai.handle('kim 프로젝트 실행 자동 허용'),
        await ai.handle('6시간마다 업데이트 점검 잡아줘'),
        await ai.handle('일정 보여줘'),
        await ai.handle('승인 대기 보여줘'),
        await ai.handle('기기 목록'),
        await ai.handle('kim 정지'),
      ];
      final acc = s.accounts['kim'] as Map;
      final perms = acc['perms'] as Map;
      expect((perms['piiProviders'] as List).contains('claude'), isTrue);
      expect(perms['runProjects'], isTrue);
      expect(perms['disabled'], isTrue);
      expect(s.schedules.cast<Map>().single['everyMinutes'], 360);
      for (final r in replies) {
        expect(r, isNotEmpty);
        // 따옴표 안의 한국어는 그대로 쳐야 하는 명령 예시라 일부러 남긴다.
        // 일정 목록의 괄호 안은 관리자가 친 원래 말을 그대로 보여 주는 메모다.
        final plain = r.replaceAll(RegExp('["「“„][^"」”“]*["」”“]'), '').replaceAll('(6시간마다 업데이트 점검 잡아줘)', '');
        if (lang != 'ko') expect(hangul.hasMatch(plain), isFalse, reason: '$lang 답에 한국어: $r');
      }
    });
  }
}
