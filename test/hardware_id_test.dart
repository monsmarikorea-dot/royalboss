import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/core/hardware_id.dart';

void main() {
  setUp(() {
    HardwareId.resetForTest();
    HardwareId.reader = null;
  });
  tearDown(() => HardwareId.reader = null);

  test('같은 기기는 항상 같은 코드, 다른 기기는 다른 코드, 원래 값은 들어 있지 않다', () async {
    HardwareId.reader = () async => '4c4c4544-0042-3510-8051-b7c04f563433';
    final a = await HardwareId.get();
    expect(a, matches(RegExp(r'^HW-[0-9A-F]{4}(-[0-9A-F]{4}){3}$')));
    expect(await HardwareId.get(), a);
    expect(a.toLowerCase().contains('4c4c'), false);
    expect(HardwareId.format('other-machine'), isNot(a));
  });

  test('운영체제 값을 못 읽으면 앱 기기 ID로 대신하고 SW-로 표시한다', () async {
    HardwareId.reader = () async => '';
    expect(await HardwareId.get(fallbackId: 'abc'), startsWith('SW-'));
    expect(await HardwareId.get(), '');
    // 나중에 읽히면 진짜 코드로 바뀐다(대체 값을 기억하지 않는다).
    HardwareId.reader = () async => 'real';
    expect(await HardwareId.get(fallbackId: 'abc'), startsWith('HW-'));
  });

  test('이 컴퓨터에서 실제로 읽어 본다(리눅스 machine-id)', () async {
    final c = await HardwareId.get(fallbackId: 'x');
    expect(c, matches(RegExp(r'^(HW|SW)-[0-9A-F]{4}(-[0-9A-F]{4}){3}$')));
  });
}
