import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// 오류 로그. 키처럼 보이는 문자열은 가려서 저장한다.
class ErrorLog {
  ErrorLog._();
  static final List<String> recent = <String>[];
  static File? _file;

  static Future<void> init() async {
    try {
      final dir = await getApplicationSupportDirectory();
      _file = File('${dir.path}${Platform.pathSeparator}errors.log');
    } catch (_) {}
  }

  static String redact(String s) => s.replaceAllMapped(
      RegExp(r'(sk-[A-Za-z0-9_\-]{6})[A-Za-z0-9_\-]+|(gsk_[A-Za-z0-9]{4})[A-Za-z0-9]+|(AIza[A-Za-z0-9_\-]{4})[A-Za-z0-9_\-]+|(nvapi-[A-Za-z0-9]{4})[A-Za-z0-9_\-]+'),
      (m) => '${m.group(1) ?? m.group(2) ?? m.group(3) ?? m.group(4)}…');

  /// 오류가 기록될 때마다 불린다(문제 기록 → 관리자 보고용). 키는 이미 가려진 문자열.
  static void Function(String message)? onAdd;

  static void add(Object error, [StackTrace? stack]) {
    try {
      onAdd?.call(redact('$error'));
    } catch (_) {}
    // 릴리스에서는 스택(코드 구조가 드러남)을 남기지 않는다
    final line = '${DateTime.now().toIso8601String()} ${redact('$error')}'
        '${stack == null || kReleaseMode ? '' : '\n${redact(stack.toString().split('\n').take(6).join('\n'))}'}';
    recent.insert(0, line);
    if (recent.length > 100) recent.removeLast();
    try {
      final f = _file;
      if (f != null) {
        // 메모장·PowerShell에서 한글이 깨지지 않게 UTF-8 BOM으로 시작한다.
        if (!f.existsSync() || f.lengthSync() == 0 || f.lengthSync() > 2 * 1024 * 1024) f.writeAsStringSync('\uFEFF');
        f.writeAsStringSync('$line\n', mode: FileMode.append);
      }
    } catch (_) {}
  }
}
