import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/hub/cli.dart';

/// "클로드 연동해줘"의 오타 변형(클로우드/클라우드/크로드)도 CLI 명령으로 인식돼야 한다.
/// 인식 안 되면 일반 대화로 LLM에 넘어가 "연동 권한 없음" 오답이 나온다(사용자 버그).
void main() {
  test('클로드 오타 변형이 Claude Code CLI로 잡힌다', () {
    for (final s in [
      '클로드 연동해줘',
      '클로우드 연동해줘',
      '클라우드 연동해줘',
      '크로드 연동',
      'claude 연동해줘',
      '클로드코드 설치',
    ]) {
      expect(cliByText(s)?.id, 'claude', reason: '"$s" → claude 여야 함');
    }
  });

  test('다른 CLI는 그대로 구분된다', () {
    expect(cliByText('제미나이 연동해줘')?.id, 'gemini');
    expect(cliByText('코덱스 설치해줘')?.id, 'codex');
    expect(cliByText('그냥 잡담')?.id, isNull);
  });
}
