import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/hub/cli.dart';

/// 실제 윈도우 검증(12/23)에서 나온 문제: PC 환경변수가 Claude Code를 FreeLLMapi로 돌려놓은 PC에서는
/// "Claude Code" 프레임이 진짜 Claude가 아니라 무료 AI로 돌았다.
void main() {
  test('환경이 깨끗하면 손대지 않는다', () {
    expect(CliManager.subscriptionEnv({'PATH': 'x', 'ANTHROPIC_API_KEY': 'sk-ant'}), isNull);
  });

  test('이 PC 안의 서버(FreeLLMapi)로 돌려놓은 변수는 빼고, 나머지는 그대로 둔다', () {
    for (final url in ['http://127.0.0.1:31415', 'http://localhost:3001/', ' http://127.0.0.1:31415/v1 ']) {
      final e = CliManager.subscriptionEnv({
        'PATH': r'C:\Windows',
        'USERPROFILE': r'C:\Users\me',
        'ANTHROPIC_BASE_URL': url,
        'ANTHROPIC_AUTH_TOKEN': 'freellmapi-abc',
        'ANTHROPIC_MODEL': 'auto',
        'CLAUDE_CODE_AUTO_MODE_SERVER': '0',
        'ANTHROPIC_API_KEY': 'sk-ant-mine',
      })!;
      expect(e.keys, unorderedEquals(['PATH', 'USERPROFILE', 'ANTHROPIC_API_KEY']), reason: url);
      expect(e['PATH'], r'C:\Windows');
    }
  });

  test('윈도우처럼 변수 이름의 대소문자가 달라도 알아본다', () {
    final e = CliManager.subscriptionEnv({'Anthropic_Base_Url': 'http://127.0.0.1:31415', 'anthropic_auth_token': 'k', 'Path': 'p'})!;
    expect(e.keys, ['Path']);
  });

  test('바깥 주소(회사 프록시 등)로 돌려놓은 것은 사용자의 뜻이므로 건드리지 않는다', () {
    expect(CliManager.subscriptionEnv({'ANTHROPIC_BASE_URL': 'https://proxy.example.com', 'ANTHROPIC_AUTH_TOKEN': 'k'}), isNull);
    expect(CliManager.subscriptionEnv({'ANTHROPIC_BASE_URL': 'not a url'}), isNull);
    expect(CliManager.subscriptionEnv({'ANTHROPIC_BASE_URL': ''}), isNull);
  });

  group('사용자 설정 파일(~/.claude/settings.json)이 무료 서버로 돌려놓은 경우', () {
    late Directory home;
    void write(String json) => (File('${home.path}/.claude/settings.json')..parent.createSync(recursive: true)).writeAsStringSync(json);
    setUp(() => home = Directory.systemTemp.createTempSync('rb_home'));
    tearDown(() => home.deleteSync(recursive: true));

    test('이 PC 주소면 그 설정 파일을 읽지 않는 옵션을 붙인다', () {
      write('{"env":{"ANTHROPIC_BASE_URL":"http://127.0.0.1:31415","ANTHROPIC_AUTH_TOKEN":"k","ANTHROPIC_MODEL":"auto"}}');
      expect(CliManager.userSettingsRedirectLocal(home.path), true);
      expect(CliManager.subscriptionFlags(home.path), ['--setting-sources', 'project,local']);
    });

    test('설정이 없거나, env가 없거나, 바깥 주소거나, 파일이 깨졌으면 아무것도 붙이지 않는다', () {
      expect(CliManager.subscriptionFlags(home.path), isEmpty, reason: '파일 없음');
      for (final j in ['{}', '{"env":{}}', '{"env":{"ANTHROPIC_BASE_URL":"https://proxy.example.com"}}', '{"env":"x"}', 'not json', '[]']) {
        write(j);
        expect(CliManager.subscriptionFlags(home.path), isEmpty, reason: j);
      }
    });

    test('사용자 설정 파일은 읽기만 하고 고치지 않는다', () {
      const j = '{"env":{"ANTHROPIC_BASE_URL":"http://localhost:3001"},"permissions":{"allow":["Bash"]}}';
      write(j);
      CliManager.subscriptionFlags(home.path);
      expect(File('${home.path}/.claude/settings.json').readAsStringSync(), j);
    });
  });
}
