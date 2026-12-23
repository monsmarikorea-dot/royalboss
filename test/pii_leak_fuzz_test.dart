// 뚫기 테스트: 무작위로 만든 개인정보 수백 건을 여러 자리(본문·여러 부분 내용·도구 호출 인자·시스템 지시·이전 대화)에
// 넣어 무료 AI로 보내 본다. 무료 AI가 받은 요청 어디에도 원문이 있으면 안 된다.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:royalboss/core/catalog.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/pii.dart';
import 'package:royalboss/core/router.dart';
import 'package:royalboss/core/settings.dart';
import 'package:royalboss/hub/cli.dart';
import 'package:royalboss/hub/gateway.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/net.dart';

class Free {
  late HttpServer server;
  final got = <String>[];
  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      if (req.uri.path.endsWith('/models')) {
        req.response.write(jsonEncode({'data': [{'id': 'm'}]}));
      } else {
        got.add(await utf8.decodeStream(req));
        req.response.write(jsonEncode({'choices': [{'message': {'content': 'ok'}}], 'usage': {'total_tokens': 1}}));
      }
      await req.response.close();
    });
  }
}

String digits(Random r, int n) => [for (var i = 0; i < n; i++) r.nextInt(10)].join();
T pick<T>(Random r, List<T> l) => l[r.nextInt(l.length)];

/// (종류, 값) 무작위 개인정보 한 건. 값은 무료 AI 쪽에서 그대로 보이면 안 되는 문자열.
(String, String) pii(Random r) {
  final sep = pick(r, ['-', ' ', '.', '']);
  switch (r.nextInt(12)) {
    case 0:
      final mid = digits(r, 3 + r.nextInt(2)), end = digits(r, 4);
      final head = pick(r, ['010', '011', '016', '019']);
      return ('전화', pick(r, ['$head$sep$mid$sep$end', '+82 ${head.substring(1)}-$mid-$end', '($head) $mid-$end']));
    case 1:
      final ymd = '${pick(r, ['90', '85', '02', '77'])}${pick(r, ['01', '07', '12'])}${pick(r, ['01', '15', '28'])}';
      return ('주민', '$ymd${pick(r, ['-', ' ', '', '.'])}${1 + r.nextInt(4)}${digits(r, 6)}');
    case 2:
      return ('카드', [for (var i = 0; i < 4; i++) '${1 + r.nextInt(9)}${digits(r, 3)}'].join(pick(r, ['-', ' ', '.', ''])));
    case 3:
      return ('이메일', '${pick(r, ['hong', 'kim.gd', 'lee_99', 'a+b'])}${r.nextInt(999)}@${pick(r, ['naver.com', 'gmail.com', 'corp.co.kr', 'daum.net'])}');
    case 4:
      return ('계좌', pick(r, ['${digits(r, 3)}-${digits(r, 2 + r.nextInt(4))}-${digits(r, 6)}', '${pick(r, ['국민은행', '농협', '카카오뱅크'])} ${1 + r.nextInt(9)}${digits(r, 11 + r.nextInt(3))}']));
    case 5:
      return ('여권', '${pick(r, ['M', 'S', 'G'])}${digits(r, 8)}');
    case 6:
      return ('유선', '${pick(r, ['02', '031', '051', '064'])}${pick(r, ['-', ')', ' '])}${1 + r.nextInt(9)}${digits(r, 2 + r.nextInt(2))}-${digits(r, 4)}');
    case 7:
      return ('주소', '${pick(r, ['서울', '서울특별시', '경기도', '부산'])} ${pick(r, ['강남구', '성남시', '해운대구'])} ${pick(r, ['테헤란로', '판교로', '우동', '역삼동'])} ${1 + r.nextInt(900)}');
    case 8:
      return ('비밀번호', '${pick(r, ['비밀번호', '비번', 'password', '패스워드'])}${pick(r, [': ', '는 ', ' ', '=', ' is '])}${pick(r, ['hunter', 'Qw3rty', 'P@ss'])}${digits(r, 4)}');
    case 9:
      return ('키', pick(r, ['sk-${digits(r, 24)}', 'ghp_${digits(r, 36)}', 'AKIA${digits(r, 16)}', 'hf_abcdefgh${digits(r, 20)}']));
    case 10:
      return ('면허', '${digits(r, 2)}-${digits(r, 2)}-${digits(r, 6)}-${digits(r, 2)}');
    default:
      return ('차량', '${10 + r.nextInt(89)}${pick(r, ['가', '나', '허', '수'])} ${1 + r.nextInt(9)}${digits(r, 3)}');
  }
}

/// 가린 뒤에도 남으면 안 되는 "핵심" 부분(비밀번호는 값, 주소는 번지 앞 도로명까지).
String secretOf((String, String) p) => switch (p.$1) {
      '비밀번호' => p.$2.split(RegExp(r'[: =]|는 |is ')).last,
      '주소' => p.$2.split(' ').skip(2).join(' '),
      '계좌' => p.$2.split(' ').last,
      _ => p.$2,
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  late Free free;
  late Settings s;
  late LlmRouter router;
  setUp(() async {
    free = Free();
    await free.start();
    SharedPreferences.setMockInitialValues({});
    s = await Settings.load();
    // 가장 느슨한 조건으로 공격: 개인정보 차단 끔 + 관리자 허용 목록에 무료 업체가 들어 있음.
    s
      ..blockPii = false
      ..piiAllowed = ['freebie', 'freellmapi']
      ..protectProjectCode = false;
    final c = Catalog(s);
    c.providers
      ..clear()
      ..add(Provider(id: 'freebie', name: 'Freebie', baseUrl: 'http://127.0.0.1:${free.server.port}/v1', tier: Tier.keyless, quality: 90, models: ['m']));
    router = LlmRouter(c, s)..cacheEnabled = false;
  });
  tearDown(() => free.server.close(force: true));

  test('감지기 단독: 무작위 개인정보 3000건을 가린 뒤 원문이 남지 않는다', () {
    final r = Random(20261223);
    final leaks = <String>[];
    for (var i = 0; i < 3000; i++) {
      final p = pii(r);
      final text = '${pick(r, ['고객 정보:', '참고로', '메모 -', ''])} ${p.$2} ${pick(r, ['입니다', '로 연락 주세요', '.', '확인 부탁'])}';
      if (PiiGuard.mask(text).contains(secretOf(p))) leaks.add('${p.$1}: ${p.$2}');
    }
    expect(leaks.toSet().take(15).toList(), isEmpty, reason: '새는 표기 ${leaks.length}건');
  });

  test('라우터: 본문·여러 부분 내용·도구 호출 인자·시스템 지시·이전 대화 어디에 넣어도 무료 AI에 원문이 가지 않는다', () async {
    final r = Random(7);
    for (var i = 0; i < 150; i++) {
      final p = pii(r);
      final v = p.$2;
      final where = i % 5;
      final msgs = switch (where) {
        0 => [ChatMessage('user', '이 정보로 처리해줘: $v')],
        1 => [ChatMessage('user', '', raw: {'role': 'user', 'content': [{'type': 'text', 'text': '첨부 설명'}, {'type': 'text', 'text': v}]})],
        2 => [
            ChatMessage('user', '조회해줘'),
            ChatMessage('assistant', '', raw: {'role': 'assistant', 'content': null, 'tool_calls': [{'id': 'c1', 'type': 'function', 'function': {'name': 'lookup', 'arguments': jsonEncode({'q': v})}}]}),
            ChatMessage('tool', v, raw: {'role': 'tool', 'tool_call_id': 'c1', 'content': v}),
          ],
        3 => [ChatMessage('system', '사용자 프로필: $v'), ChatMessage('user', '안녕')],
        _ => [ChatMessage('user', v), ChatMessage('assistant', '확인했습니다 $v', via: 'Freebie/m'), ChatMessage('user', '계속')],
      };
      free.got.clear();
      await router.chat(msgs);
      expect(free.got, isNotEmpty);
      final secret = secretOf(p);
      final sent = (jsonDecode(free.got.last) as Map).toString();
      expect(sent.contains(secret), false, reason: '자리 $where, ${p.$1}: $v');
    }
  });

  test('게이트웨이(외부 프로그램이 허브로 보내는 요청)로 들어와도 같다', () async {
    final gw = Gateway(router, CliManager(), () => [], () => 'k');
    await gw.start(lan: false, port: 0);
    addTearDown(gw.stop);
    final r = Random(99);
    for (var i = 0; i < 60; i++) {
      final p = pii(r);
      final body = i.isEven
          ? {'model': 'auto', 'messages': [{'role': 'system', 'content': '메모: ${p.$2}'}, {'role': 'user', 'content': [{'type': 'text', 'text': '${p.$2} 확인'}]}]}
          : {'model': 'auto', 'messages': [{'role': 'user', 'content': '연락처 ${p.$2}'}]};
      free.got.clear();
      final res = await http.post(Uri.parse('http://127.0.0.1:${gw.port}/v1/chat/completions'),
          headers: {'content-type': 'application/json', 'authorization': 'Bearer k'}, body: jsonEncode(body));
      expect(res.statusCode, 200, reason: res.body);
      expect((jsonDecode(free.got.last) as Map).toString().contains(secretOf(p)), false, reason: '${p.$1}: ${p.$2}');
    }
  });
}
