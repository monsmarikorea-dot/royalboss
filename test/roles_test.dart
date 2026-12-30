import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:royalboss/app/app_state.dart';
import 'package:royalboss/core/keys.dart';
import 'package:royalboss/core/models.dart';
import 'package:royalboss/core/roles.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/net.dart';

/// v1.5.1 역할 5칸과 처음부터 나눠 맡기기.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('규칙 분류 (토큰 0)', () {
    test('위험한 일은 처음부터 코딩 AI, 난이도 3', () {
      for (final t in ['운영 서버 DB 마이그레이션 해줘', '사용자 데이터 전부 삭제해', 'force push 해 줘', 'deploy to production', 'パスワードを変更', '删除所有文件']) {
        final p = RoleClassifier.classify(t);
        expect(p.role, TaskRole.code, reason: t);
        expect(p.risky, isTrue, reason: t);
        expect(p.difficulty, 3, reason: t);
      }
    });

    test('코드 수정은 코딩 AI, 긴 것은 난이도 3', () {
      expect(RoleClassifier.classify('로그인 버그 고쳐줘').role, TaskRole.code);
      expect(RoleClassifier.classify('```dart\nvoid main(){}\n```').role, TaskRole.code);
      expect(RoleClassifier.classify('함수 구현 ${'가' * 500}').difficulty, 3);
    });

    test('요약·로그 분석은 로컬 AI가 있으면 로컬, 없으면 무료 실무', () {
      expect(RoleClassifier.classify('이 로그 요약해줘', hasLocal: true).role, TaskRole.local);
      expect(RoleClassifier.classify('이 로그 요약해줘').role, TaskRole.free);
    });

    test('리서치·짧은 대화는 무료 실무, 검수는 검수 칸', () {
      expect(RoleClassifier.classify('요즘 AI 트렌드 리서치해줘').role, TaskRole.free);
      expect(RoleClassifier.classify('안녕').role, TaskRole.free);
      expect(RoleClassifier.classify('이 결과가 지시서와 맞는지 확인해줘').role, TaskRole.review);
    });

    test('규칙으로 못 정한 긴 요청만 unsure', () {
      final p = RoleClassifier.classify('이번 분기 매출이 떨어진 까닭을 여러 각도에서 길게 따져 보고 다음 분기 계획을 순서대로 적어 줘');
      expect(p.reason, 'unsure');
      expect(RoleClassifier.classify('로그인 버그 고쳐줘').reason, isNot('unsure'));
    });
  });

  group('로컬 AI 판정', () {
    const unsure = TaskPlan(TaskRole.free, 1, reason: 'unsure');
    test('3이면 코딩 AI로 올리고, 1이면 무료 실무', () async {
      expect((await RoleClassifier.refine(unsure, 'x', (_) async => '3')).role, TaskRole.code);
      final easy = await RoleClassifier.refine(unsure, 'x', (_) async => 'Answer: 1');
      expect(easy.role, TaskRole.free);
      expect(easy.byLocalAi, isTrue);
    });

    test('확실한 판정(위험·코드)은 로컬 AI에 묻지도 않고 바꾸지 않는다', () async {
      var asked = 0;
      final risky = RoleClassifier.classify('사용자 데이터 전부 삭제해');
      final r = await RoleClassifier.refine(risky, 'x', (_) async {
        asked++;
        return '1';
      });
      expect(asked, 0);
      expect(r.role, TaskRole.code);
      expect(r.risky, isTrue);
    });

    test('로컬 AI가 실패하거나 엉뚱한 답이면 규칙 결과 그대로', () async {
      expect((await RoleClassifier.refine(unsure, 'x', (_) async => throw Exception('down'))).reason, 'unsure');
      expect((await RoleClassifier.refine(unsure, 'x', (_) async => '모르겠어요')).reason, 'unsure');
      expect((await RoleClassifier.refine(unsure, 'x', null)).reason, 'unsure');
    });

    test('로컬 AI에 보내는 질문은 길이를 자른다', () {
      expect(RoleClassifier.localPrompt('가' * 5000).length, lessThan(1500));
    });
  });

  group('라우터: 역할 칸으로 보낸다', () {
    tearDown(() async => KeyStore.put('freellmapi', ''));

    http.Response reply(String text) => http.Response.bytes(
        utf8.encode(jsonEncode({
          'choices': [
            {'message': {'role': 'assistant', 'content': text}}
          ],
          'usage': {'total_tokens': 10}
        })),
        200,
        headers: {'content-type': 'application/json'});

    test('위험한 일은 무료 쪽을 거치지 않고 메인 코딩 AI로, 리서치는 무료 쪽으로', () async {
      SharedPreferences.setMockInitialValues({});
      final a = await AppState.create();
      await KeyStore.put('freellmapi', 'freellmapi-abcdefgh12');
      var freeHits = 0;
      a.router
        ..cliReady = ((id) => id == 'claude')
        ..onCliChat = ((id, prompt) async => 'major')
        ..client = MockClient((req) async {
          freeHits++;
          return reply('free');
        });
      a.frame
        ..selectMain('claude')
        ..selectCompanion('freellmapi');

      final risky = await a.router.chat([ChatMessage('user', '운영 서버에 배포해줘')]);
      expect(risky.provider.id, 'cli-claude');
      expect(a.router.lastPlan!.risky, isTrue);
      expect(freeHits, 0);

      final light = await a.router.chat([ChatMessage('user', '요즘 AI 트렌드 리서치해줘')]);
      expect(light.provider.id, 'freellmapi');
      expect(a.router.lastPlan!.role, TaskRole.free);
    });

    test('로컬 AI가 "어려움"이라고 하면 애매한 요청도 처음부터 메인으로', () async {
      SharedPreferences.setMockInitialValues({});
      final a = await AppState.create();
      await KeyStore.put('freellmapi', 'freellmapi-abcdefgh12');
      a.router
        ..cliReady = ((id) => id == 'claude')
        ..onCliChat = ((id, prompt) async => 'major')
        ..client = MockClient((req) async => reply('free'));
      a.frame
        ..selectMain('claude')
        ..selectCompanion('freellmapi');
      // 로컬 AI 없음 → 애매한 긴 요청은 무료 먼저(토큰 절약)
      final r1 = await a.router.chat([ChatMessage('user', '이번 분기 매출이 떨어진 까닭을 여러 각도에서 길게 따져 보고 다음 분기 계획을 순서대로 적어 줘')]);
      expect(r1.provider.id, 'freellmapi');
      expect(a.router.lastPlan!.byLocalAi, isFalse);
    });
  });
  setUpAll(() => HttpOverrides.global = LoopbackOnly());
}
