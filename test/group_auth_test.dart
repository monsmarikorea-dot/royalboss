import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:royalboss/core/group_auth.dart';
import 'package:royalboss/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeGoogle implements GoogleSignInProvider {
  FakeGoogle(this._token, this.email);
  final String? _token;
  @override
  String lastError = '';
  @override
  String email;
  @override
  Future<String?> signIn() async => _token;
  @override
  Future<void> signOut() async => email = '';
  static FakeGoogle make(String? token, String email) => FakeGoogle(token, email);
}

Future<Settings> freshSettings() async {
  SharedPreferences.setMockInitialValues({});
  final s = await Settings.load();
  s.adminUrl = 'http://hub.local:31600';
  s.googleRequired = true; // 이 파일은 구글 로그인을 요구하는 서버 기준(구글 없는 방식은 device_enroll_e2e_test)
  return s;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('클라이언트 그룹 인증 게이트', () {
    test('단독(관리서버 미연결)이면 채팅은 항상 열림', () async {
      final s = await freshSettings();
      s.adminUrl = '';
      final a = GroupAuth(s);
      expect(a.chatUnlocked, isTrue);
    });

    test('게이트 켜진 서버: 허용 전엔 잠기고(pending), 허용되면 열린다', () async {
      final s = await freshSettings();
      var serverStatus = 'pending';
      final client = MockClient((req) async {
        if (req.method == 'GET') return http.Response('{}', 200); // healthz
        final body = jsonDecode(req.body) as Map;
        expect(body['idToken'], 'tok-123'); // 서버가 구글에 검증할 토큰 전달
        if (req.url.path == '/api/enroll') {
          return http.Response(jsonEncode({'email': 'u@gmail.com', 'status': serverStatus}), 200);
        }
        return http.Response(jsonEncode({'email': 'u@gmail.com', 'status': serverStatus}), 200);
      });
      final a = GroupAuth(s, client: client, google: FakeGoogle.make('tok-123', 'u@gmail.com'));

      final st = await a.signInAndEnroll('A팀', device: 'pc1');
      expect(st, 'pending');
      expect(a.chatUnlocked, isFalse, reason: '승인 전 잠금');
      expect(a.lockReason, contains('승인 대기'));

      // 관리자가 허용 → 폴링하면 열림
      serverStatus = 'allowed';
      await a.refreshStatus();
      expect(a.status, 'allowed');
      expect(a.chatUnlocked, isTrue);
      expect(a.lockReason, isEmpty);
    });

    test('허용되면 groupId를 저장한다(IP/PC 변경 재접속·업데이트 타깃)', () async {
      final s = await freshSettings();
      final client = MockClient((req) async => http.Response(
          jsonEncode({'email': 'u@x.com', 'status': 'allowed', 'groupId': 'grp777'}), 200));
      final a = GroupAuth(s, client: client, google: FakeGoogle.make('t', 'u@x.com'));
      await a.signInAndEnroll('A');
      expect(s.groupId, 'grp777');
    });

    test('차단 상태면 잠금 + 차단 사유', () async {
      final s = await freshSettings();
      final client = MockClient((req) async =>
          http.Response(jsonEncode({'email': 'b@x.com', 'status': 'blocked'}), 200));
      final a = GroupAuth(s, client: client, google: FakeGoogle.make('t', 'b@x.com'));
      await a.signInAndEnroll('A');
      expect(a.chatUnlocked, isFalse);
      expect(a.lockReason, contains('차단'));
    });

    test('구글 로그인 취소(토큰 null)면 신청 실패로 알림', () async {
      final s = await freshSettings();
      final client = MockClient((_) async => http.Response('{}', 200));
      final a = GroupAuth(s, client: client, google: FakeGoogle.make(null, ''));
      expect(() => a.signInAndEnroll('A'), throwsA(isA<String>()));
    });

    test('로그아웃하면 상태 초기화', () async {
      final s = await freshSettings();
      final client = MockClient((_) async =>
          http.Response(jsonEncode({'email': 'u@x.com', 'status': 'allowed'}), 200));
      final a = GroupAuth(s, client: client, google: FakeGoogle.make('t', 'u@x.com'));
      await a.signInAndEnroll('A');
      await a.signOutGoogle();
      expect(s.googleEmail, isEmpty);
      expect(s.memberStatus, isEmpty);
    });
  });
}
