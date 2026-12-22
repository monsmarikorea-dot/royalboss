import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/catalog.dart';
import 'package:royalboss/core/i18n_strings.dart';
import 'package:royalboss/core/i18n.dart';

/// 5개 언어(한·영·중·일·독)가 같은 키를 빠짐없이 갖추도록 강제.
void main() {
  test('모든 언어 사전이 한국어 사전과 같은 키를 가진다', () {
    final ko = T.keysOf('ko');
    for (final l in T.names.keys) {
      expect(ko.difference(T.keysOf(l)), isEmpty, reason: '$l 에 빠진 키');
      expect(T.keysOf(l).difference(ko), isEmpty, reason: '$l 에만 있는 키');
    }
  });

  test('화면에서 쓰는 모든 T.s 문구가 영·일·중·독 번역을 갖고, 자리표시({0})가 같다', () {
    final call = RegExp(r"T\.s\(\s*'((?:[^'\\]|\\.)*)'");
    final missing = <String>[];
    var count = 0;
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      for (final m in call.allMatches(f.readAsStringSync())) {
        // 소스 표기(\n, \', \$)를 실제 문자열로 되돌린다.
        final ko = m.group(1)!.replaceAll(r'\n', '\n').replaceAll(r"\'", "'").replaceAll(r'\$', r'$').replaceAll(r'\\', r'\');
        count++;
        final tr = kStrings[ko];
        if (tr == null || tr.length != 4 || tr.any((t) => t.trim().isEmpty)) {
          missing.add('${f.path}: $ko');
          continue;
        }
        final ph = RegExp(r'\{\d\}').allMatches(ko).map((x) => x.group(0)).toSet();
        for (final t in tr) {
          expect(RegExp(r'\{\d\}').allMatches(t).map((x) => x.group(0)).toSet(), ph, reason: '자리표시 불일치: $ko → $t');
        }
      }
    }
    expect(missing, isEmpty, reason: '번역표(lib/core/i18n_strings.dart)에 없는 문구');
    expect(count, greaterThan(50));
  });

  test('기본 업체 이름·설명에 한국어가 있으면 전부 번역표에 있다', () {
    final all = [...Catalog.premium(), ...Catalog.keyless(), ...Catalog.keyedNoCard(), ...Catalog.mediaProviders()];
    final hangul = RegExp('[가-힣]');
    final missing = <String>{
      for (final p in all)
        for (final t in [p.rawName, p.note])
          if (hangul.hasMatch(t) && kStrings[t] == null) t,
    };
    expect(missing, isEmpty);
  });

  test('관리자 원격 명령 이름이 전부 번역표에 있다', () {
    expect(AdminServer.commandNames.values.where((n) => kStrings[n] == null), isEmpty);
    expect(AdminServer.feedbackStatus.values.where((n) => kStrings[n] == null), isEmpty);
  });

  test('T.s: 언어별 문구 + 자리 채우기, 번역 없으면 한국어 원문', () {
    final before = T.lang;
    addTearDown(() => T.lang = before);
    T.lang = 'ko';
    expect(T.s('실행 중 {0}개 · 프로젝트 {1}개', [2, 5]), '실행 중 2개 · 프로젝트 5개');
    T.lang = 'en';
    expect(T.s('실행 중 {0}개 · 프로젝트 {1}개', [2, 5]), '2 running · 5 projects');
    T.lang = 'de';
    expect(T.s('취소'), 'Abbrechen');
    expect(T.s('사전에 없는 문구'), '사전에 없는 문구');
  });

  test('언어를 바꾸면 그 언어 문구가 나온다', () {
    final before = T.lang;
    addTearDown(() => T.lang = before);
    T.lang = 'de';
    expect(T.of('apply'), 'Zugang beantragen');
    T.lang = 'ja';
    expect(T.of('gateTitle'), contains('グループ'));
    T.lang = 'zh';
    expect(T.of('checkStatus'), '查看状态');
    T.lang = 'en';
    expect(T.of('gatePending'), contains('approval'));
  });
}
