import 'dart:async';
import 'dart:io';

import 'support/net.dart';

/// 모든 테스트 파일에 앞서 실행된다: 바깥 인터넷을 막고 이 PC 안 연결만 허용한다.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  HttpOverrides.global = LoopbackOnly();
  await testMain();
}
