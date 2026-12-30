// 빌드 전 라이선스 검사: dart run tool/license_check.dart [--mode=private|public] [--out=파일]
// - 앱에 들어가는 Dart·Flutter 패키지(pubspec.lock의 개발용 제외)와 build-options.json의 thirdParty 목록을 본다.
// - 비공개(private)면 GPL·AGPL·LGPL 계열이 하나라도 있으면 실패(종료 코드 1) → 빌드가 멈춘다.
// - 공개(public)면 통과시키고 "소스 공개 의무가 생길 수 있음"을 알린다.
// - 어느 쪽이든 고지용 목록(패키지·라이선스 종류)을 --out 파일로 쓴다.
import 'dart:convert';
import 'dart:io';

final _gpl = RegExp(r'GNU (AFFERO |LESSER |LIBRARY )?GENERAL PUBLIC LICENSE|\bA?L?GPL-?[23]', caseSensitive: false);

String kind(String text) {
  if (_gpl.hasMatch(text)) {
    if (RegExp('AFFERO', caseSensitive: false).hasMatch(text)) return 'AGPL';
    if (RegExp('LESSER|LIBRARY', caseSensitive: false).hasMatch(text)) return 'LGPL';
    return 'GPL';
  }
  if (RegExp(r'Apache License', caseSensitive: false).hasMatch(text)) return 'Apache-2.0';
  if (RegExp(r'Mozilla Public License', caseSensitive: false).hasMatch(text)) return 'MPL-2.0';
  if (RegExp(r'Permission is hereby granted, free of charge', caseSensitive: false).hasMatch(text)) return 'MIT';
  if (RegExp(r'Redistribution and use in source and binary forms', caseSensitive: false).hasMatch(text)) return 'BSD';
  if (RegExp(r'zlib', caseSensitive: false).hasMatch(text)) return 'Zlib';
  return '확인 필요';
}

bool isGpl(String k) => k == 'GPL' || k == 'AGPL' || k == 'LGPL';

void main(List<String> args) {
  final opts = jsonDecode(File('build-options.json').readAsStringSync()) as Map;
  var mode = '${opts['sourceMode'] ?? 'private'}';
  var out = 'build/THIRD_PARTY_LICENSES.txt';
  for (final a in args) {
    if (a.startsWith('--mode=') && a.length > 7) mode = a.substring(7);
    if (a.startsWith('--out=')) out = a.substring(6);
  }
  if (mode != 'public') mode = 'private';

  // 개발용(direct dev) 패키지는 앱에 들어가지 않으므로 뺀다.
  final lock = File('pubspec.lock').readAsStringSync();
  final devOnly = <String>{
    for (final m in RegExp(r'^  ([a-z0-9_]+):\n(?:    .*\n)*?    dependency: "direct dev"', multiLine: true).allMatches(lock)) m.group(1)!,
  };
  final cfg = jsonDecode(File('.dart_tool/package_config.json').readAsStringSync()) as Map;
  final rows = <(String, String)>[];
  for (final p in (cfg['packages'] as List).cast<Map>()) {
    final name = '${p['name']}';
    if (name == 'royalboss' || devOnly.contains(name)) continue;
    var root = Uri.parse('${p['rootUri']}');
    if (!root.isAbsolute) root = File('.dart_tool/package_config.json').absolute.uri.resolveUri(root);
    final dir = Directory.fromUri(root);
    if (!dir.existsSync()) continue;
    final lic = dir.listSync().whereType<File>().where((f) => RegExp(r'^(LICEN[CS]E|COPYING)', caseSensitive: false).hasMatch(f.uri.pathSegments.last));
    rows.add((name, lic.isEmpty ? (dir.path.contains('flutter') ? 'BSD' : '확인 필요') : kind(lic.map((f) => f.readAsStringSync()).join('\n'))));
  }
  for (final t in ((opts['thirdParty'] as List?) ?? const []).cast<Map>()) {
    rows.add(('${t['name']}', '${t['license']}'));
  }
  rows.sort((a, b) => a.$1.compareTo(b.$1));
  final gpl = rows.where((r) => isGpl(r.$2) || RegExp(r'\bA?L?GPL', caseSensitive: false).hasMatch(r.$2)).toList();

  File(out)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync([
      'ROYALBOSS 제3자 구성 요소 목록 (소스: ${mode == 'public' ? '공개판' : '비공개판'})',
      for (final r in rows) '${r.$1}\t${r.$2}',
    ].join('\n'));
  stdout.writeln('라이선스 검사: 구성 요소 ${rows.length}개, GPL 계열 ${gpl.length}개, 모드 $mode');
  for (final r in rows.where((r) => r.$2 == '확인 필요')) {
    stdout.writeln('  확인 필요: ${r.$1}');
  }
  if (gpl.isNotEmpty && mode == 'private') {
    stderr.writeln('비공개판에는 GPL 계열을 넣을 수 없습니다: ${gpl.map((g) => '${g.$1}(${g.$2})').join(', ')}');
    stderr.writeln('빼거나 따로 설치해 연결하도록 바꾸세요. 공개판으로 만들려면 source_mode=public으로 실행하세요(소스 공개 의무).');
    exit(1);
  }
  if (gpl.isNotEmpty) stdout.writeln('공개판: 이 배포판의 소스를 공개해야 할 수 있습니다 (${gpl.map((g) => g.$1).join(', ')}).');
}
