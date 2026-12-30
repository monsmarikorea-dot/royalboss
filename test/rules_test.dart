import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/rules.dart';

import 'support/net.dart';

void main() {
  group('RuleBook 정리(프로그램만)', () {
    test('글머리표·번호를 떼고 빈 줄을 버린다', () {
      expect(RuleBook.split('- 하나\n\n2) 둘\n • 셋\n(4) 넷'), ['하나', '둘', '셋', '넷']);
    });
    test('같은 줄(띄어쓰기·부호만 다름)은 하나로', () {
      final t = RuleBook.tidy(['토큰을 아낀다.', '토큰을  아낀다', '백업은 매일 한다']);
      expect(t.rules, ['토큰을 아낀다.', '백업은 매일 한다']);
      expect(t.removed.single.$2, '같은 규칙');
    });
    test('거의 같은 줄은 숫자·금지어를 잃지 않을 때만 합친다', () {
      final t = RuleBook.tidy(['백업은 최신 2개 버전만 남긴다', '백업은 최신 2개 버전만 남긴다 (NAS)']);
      expect(t.rules, ['백업은 최신 2개 버전만 남긴다 (NAS)']);
      final u = RuleBook.tidy(['백업은 최신 2개 버전만 남긴다', '백업은 최신 3개 버전만 남긴다']);
      expect(u.rules.length, 2, reason: '숫자가 다르면 합치지 않는다');
    });
    test('뜻이 부딪히는 줄은 지우지 않고 알린다, 상위와 부딪히면 상위 우선', () {
      final t = RuleBook.tidy(['작업 전에 사용자에게 묻는다', '작업 전에 사용자에게 묻지 말 것']);
      expect(t.rules.length, 2);
      expect(t.conflicts, isNotEmpty);
      final l = RuleBook.tidy(['개인정보를 무료 AI에 보낸다'], higher: ['개인정보를 무료 AI에 보내지 않는다']);
      expect(l.conflicts.single.$3, contains('상위 우선'));
    });
    test('유료 AI 머리말: 규칙이 없으면 빈 문자열', () {
      expect(RuleBook.preamble(const [], const []), '');
      expect(RuleBook.preamble(['A'], ['B']), allOf(contains('- A'), contains('하위 규칙'), contains('- B')));
    });
  });

  group('관리자 서버 규칙 보관·버전·배포', () {
    late Directory tmp;
    late AdminServer s;
    setUpAll(() => HttpOverrides.global = LoopbackOnly());
    setUp(() async {
      tmp = Directory.systemTemp.createTempSync('rb_rules');
      s = AdminServer(File('${tmp.path}/admin.json'));
      await s.load();
    });
    tearDown(() async {
      await s.stop();
      tmp.deleteSync(recursive: true);
    });

    test('추가할 때마다 자동 정리, 원문은 모두 보관, 되돌리기', () async {
      await s.addRules('upper', '- 토큰을 아낀다\n- 토큰을 아낀다.');
      expect(s.rulesOf('upper'), ['토큰을 아낀다']);
      expect(s.ruleOriginals('upper').length, 2);
      await s.addRules('upper', '백업은 매일 한다');
      expect(s.rulesOf('upper').length, 2);
      await s.revertRules('upper', 0);
      expect(s.rulesOf('upper'), ['토큰을 아낀다']);
      await s.addRules('lower', '큰 파일은 통째로 읽지 않는다');
      expect(s.rulesOf('lower'), ['큰 파일은 통째로 읽지 않는다']);
      expect(s.rulesPayload['version'], isNotEmpty);
      await expectLater(s.addRules('upper', '   '), throwsStateError);
      await expectLater(s.addRules('x', 'a'), throwsStateError);
    });

    test('/api/rules는 로그인한 계정만', () async {
      await s.start(port: 0);
      await s.addRules('upper', '토큰을 아낀다');
      final base = 'http://127.0.0.1:${s.port}';
      expect((await http.get(Uri.parse('$base/api/rules'))).statusCode, 401);
      final acc = await s.createAccount('kim', 'pw123456');
      final r = await http.get(Uri.parse('$base/api/rules'), headers: {'authorization': 'Bearer ${acc['token']}'});
      expect(r.statusCode, 200);
      expect(jsonDecode(utf8.decode(r.bodyBytes))['upper'], ['토큰을 아낀다']);
    });
  });
}
