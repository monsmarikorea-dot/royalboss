import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'policy.dart';
import 'settings.dart';
import 'trust.dart';
import 'i18n.dart';

const appVersion = '1.5.6'; // pubspec.yaml의 version과 반드시 같아야 한다(test/version_test.dart가 강제)
const appBuild = 38;

/// 이 실행파일이 관리자(서버)툴 빌드인지. admin_main.dart 의 main()이 true로 세운다.
/// 업데이트 설치 시 어느 아티팩트(클라이언트용 windows / 서버용 admin)를 받을지 가른다.
bool appIsAdmin = false;

/// 이 실행파일의 소스 공개 방식(빌드 때 --dart-define=SOURCE_MODE=public|private, 기본 private).
const kSourceMode = String.fromEnvironment('SOURCE_MODE', defaultValue: 'private');

/// 앱 업데이트.
/// 실행할 때 version.json을 확인 → 새 버전이면 업데이트 버튼 + 깜빡이는 알림 + 알림 아이콘.
/// 관리 서버가 "업데이트 시작"을 승인해야(또는 자동 업데이트 권한이 있어야) 실제 설치가 시작된다.
///
/// version.json 예:
/// {"version":"1.0.1","build":2,"notes":"…",
///  "windows":{"file":"ROYALBOSS-windows.zip","sha256":"…"},
///  "admin":{"file":"ROYALBOSS-Admin-windows.zip","sha256":"…"},
///  "android":{"file":"ROYALBOSS.apk","sha256":"…"}}
/// (admin 항목은 서버/관리자툴 빌드의 자동 패치용. 없으면 서버도 windows 로 폴백.)
class Updates {
  Updates(this.settings, this.policy);
  final Settings settings;
  final Policy policy;
  Map<String, dynamic>? latest;
  String state = ''; // 화면에 보일 진행 상태
  int get latestBuild => ((latest?['build'] as num?)?.toInt() ?? 0);

  /// 자동 롤백으로 되돌아간 빌드(다시 설치하지 않음). 앱 폴더의 `.rbbad`에서 읽는다.
  late Set<int> badBuilds = readBad();

  /// 나보다 새 버전이고, 예전에 망가져 되돌린 빌드가 아니다(관리자 승인 설치는 이것만 본다).
  bool get newer => latest != null && latestBuild > appBuild && !badBuilds.contains(latestBuild) && sourceModeOk(latest!);

  /// 소스 공개 설정: 관리자가 "비공개"로 두면(기본) 공개판(GPL 구성 포함 가능) 업데이트는 받지 않는다.
  /// 관리자 값이 없으면 이 실행파일이 만들어진 방식(kSourceMode)을 따른다.
  bool sourceModeOk(Map<String, dynamic> m) =>
      '${m['sourceMode'] ?? 'private'}' != 'public' || (settings.getString('sourceMode') ?? kSourceMode) == 'public';

  /// 단계 배포까지 따진 "이 기기가 지금 받을 수 있는 업데이트".
  bool get available => newer && inRollout(latest!, rolloutId);

  /// 단계 배포 버킷에 쓰는 이 기기의 고정 ID.
  String get rolloutId => settings.deviceId.isNotEmpty ? settings.deviceId : (settings.getString('hubId') ?? '');

  /// 이 기기·버전의 버킷(0~99). 같은 기기·같은 버전은 늘 같은 값이고, 버전마다 섞인다.
  static int rolloutBucket(String deviceId, String version) {
    final d = sha256.convert(utf8.encode('$deviceId|$version')).bytes;
    return ((d[0] << 24 | d[1] << 16 | d[2] << 8 | d[3]) & 0x7fffffff) % 100;
  }

  /// 매니페스트 "rollout"(0~100, 없으면 100) 안에 이 기기가 드는지.
  static bool inRollout(Map<String, dynamic> m, String deviceId) {
    final r = (m['rollout'] as num?)?.toDouble() ?? 100;
    if (r >= 100) return true;
    if (r <= 0) return false;
    return rolloutBucket(deviceId, '${m['version'] ?? ''}+${m['build'] ?? ''}') < r;
  }
  String get latestVersion => '${latest?['version'] ?? ''}';

  /// 업데이트 매니페스트(version.json)가 인증된 관리자 PC의 서명을 받았는지 확인한다.
  /// - 루트 공개키가 핀닝돼 있으면: 인증서(루트 서명) + 매니페스트 서명이 모두 맞아야 한다.
  ///   가짜 관리자 PC가 만든/바꾼 업데이트는 여기서 막힌다.
  /// - 아직 핀닝 전(최초 설치)이면: 서명 없이도 허용(TOFU). 이후 관리 서버에 로그인하면
  ///   루트 키가 핀닝되고, 그때부터 서명을 강제한다.
  Future<bool> verifyManifest(Map<String, dynamic> m) async {
    final rootPub = settings.adminRootKey;
    if (rootPub.isEmpty) return true; // 신뢰 기준점이 아직 없음
    final sig = '${m['sig'] ?? ''}';
    if (sig.isEmpty || m['cert'] == null) return false;
    final cert = AdminCert.fromJson((m['cert'] as Map));
    final payload = utf8.encode(canonicalJson({...m}..remove('sig')));
    return AdminTrust.verifySignedByTrustedAdmin(payload, sig, cert, rootPub,
        revoked: settings.adminRevoked.toSet(), needCap: 'update');
  }

  /// 휴대폰은 허브(PC)를 통해, PC는 updateSource(파일 또는 주소)에서 읽는다.
  Future<bool> check() async {
    try {
      String raw;
      final src = settings.updateSource;
      if (Platform.isAndroid && settings.hubUrl.isNotEmpty) {
        final r = await http.get(Uri.parse('${settings.hubUrl}/api/remote/update?key=${settings.hubToken}')).timeout(const Duration(seconds: 10));
        raw = utf8.decode(r.bodyBytes);
      } else if (src.startsWith('http')) {
        raw = utf8.decode((await http.get(Uri.parse(src)).timeout(const Duration(seconds: 10))).bodyBytes);
      } else {
        final f = File(src);
        if (!f.existsSync()) return false;
        raw = await f.readAsString();
      }
      final j = jsonDecode(raw);
      if (j is! Map || j['build'] == null) return false;
      latest = j.cast<String, dynamic>();
      return available;
    } catch (_) {
      return false;
    }
  }

  /// PC용: version.json 내용 + 파일 경로 (허브가 휴대폰에 APK를 내려줄 때도 씀).
  Future<Map<String, dynamic>?> infoForHub() async {
    await check();
    if (latest == null) return null;
    final dir = File(settings.updateSource).parent.path;
    final out = Map<String, dynamic>.from(latest!);
    for (final k in ['windows', 'admin', 'android']) {
      final m = (out[k] as Map?)?.cast<String, dynamic>();
      if (m != null && m['file'] != null) out[k] = {...m, 'path': '$dir${Platform.pathSeparator}${m['file']}'};
    }
    return out;
  }

  /// 이 빌드가 받을 PC용 아티팩트를 고른다.
  /// 관리자(서버)툴 빌드(appIsAdmin)는 admin 항목을, 클라이언트는 windows 항목을.
  /// admin 항목이 없으면(구 매니페스트) windows 로 폴백해 기존 동작을 유지한다.
  Map<String, dynamic>? artifactFor(Map<String, dynamic>? info) {
    if (info == null) return null;
    final key = appIsAdmin ? 'admin' : 'windows';
    final m = (info[key] as Map?) ?? (info['windows'] as Map?);
    return m?.cast<String, dynamic>();
  }

  static const oldSuffix = '.rbold';
  /// 롤백 때 치운 새 버전 파일. 실행 중인 파일은 지울 수 없어 이름만 바꿔 두고, 다음 시작 때 지운다.
  static const dropSuffix = '.rbdrop';

  /// 실행 중일 수도 있는 파일을 치운다: 지우지 말고 `*.rbdrop`으로 이름만 바꾼다.
  static void _drop(File f) {
    if (!f.existsSync()) return;
    final d = File('${f.path}$dropSuffix');
    try {
      if (d.existsSync()) d.deleteSync();
    } catch (_) {}
    try {
      f.renameSync(d.path);
    } catch (_) {
      try {
        f.deleteSync();
      } catch (_) {}
    }
  }

  /// 압축 풀기(기본): 윈도우에 들어 있는 tar(서명된 시스템 프로그램)로 zip을 푼다. 스크립트를 쓰지 않는다.
  static Future<bool> _untar(String zip, String dest) async {
    try {
      final r = await Process.run('tar', ['-xf', zip, '-C', dest]);
      return r.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// 스크립트 없이 제자리 교체. 실행 중인 파일은 지울 수는 없어도 이름은 바꿀 수 있으므로
  /// 옛 파일을 `*.rbold`로 비켜 두고 새 파일을 그 자리에 놓는다. 하나라도 실패하면 전부 되돌린다.
  /// 성공하면 null, 실패하면 까닭(되돌린 뒤)을 돌려준다.
  static Future<String?> swapInPlace(String appDir, String zipPath,
      {Future<bool> Function(String zip, String dest)? extract, String? exeName, List<String>? added}) async {
    final sep = Platform.pathSeparator;
    final stage = Directory('$appDir$sep.rbnew');
    final moved = <(String target, bool hadOld)>[];
    try {
      if (stage.existsSync()) stage.deleteSync(recursive: true);
      stage.createSync(recursive: true);
      if (!await (extract ?? _untar)(zipPath, stage.path)) throw const FileSystemException('extract failed');
      final files = stage.listSync(recursive: true).whereType<File>().toList();
      final exe = exeName ?? Platform.resolvedExecutable.split(sep).last;
      if (files.isEmpty || !files.any((f) => f.path == '${stage.path}$sep$exe')) {
        throw const FileSystemException('package has no app executable');
      }
      for (final f in files) {
        final rel = f.path.substring(stage.path.length + 1);
        final target = File('$appDir$sep$rel');
        final had = target.existsSync();
        if (had) {
          final old = File('${target.path}$oldSuffix');
          if (old.existsSync()) old.deleteSync();
          target.renameSync(old.path);
        } else {
          target.parent.createSync(recursive: true);
        }
        moved.add((target.path, had));
        f.renameSync(target.path);
      }
      stage.deleteSync(recursive: true);
      added?.addAll([for (final (t, had) in moved) if (!had) t.substring(appDir.length + 1)]);
      return null;
    } catch (e) {
      // 되돌리기: 새로 놓은 파일을 치우고 비켜 둔 옛 파일을 제자리로.
      for (final (target, had) in moved.reversed) {
        try {
          final t = File(target);
          if (t.existsSync()) t.deleteSync();
          if (had) File('$target$oldSuffix').renameSync(target);
        } catch (_) {}
      }
      try {
        if (stage.existsSync()) stage.deleteSync(recursive: true);
      } catch (_) {}
      return '$e';
    }
  }

  /// 지난 업데이트가 비켜 둔 옛 파일(`*.rbold`)을 치운다. 앱을 켤 때 한 번 부른다.
  static void cleanupOld([String? appDir]) {
    try {
      final dir = Directory(appDir ?? File(Platform.resolvedExecutable).parent.path);
      for (final f in dir.listSync(recursive: true).whereType<File>()) {
        if (f.path.endsWith(oldSuffix) || f.path.endsWith(dropSuffix)) {
          try {
            f.deleteSync();
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  static const pendingName = '.rbpending';
  static const badName = '.rbbad';
  /// 새 버전이 정상 표시(20초 버팀) 전에 이만큼 켜지다 죽으면 이전 버전으로 되돌린다.
  static const maxTries = 3;

  static String _dir(String? appDir) => appDir ?? File(Platform.resolvedExecutable).parent.path;
  static File _f(String? appDir, String name) => File('${_dir(appDir)}${Platform.pathSeparator}$name');

  /// 되돌린 적 있는 빌드 목록.
  static Set<int> readBad([String? appDir]) {
    try {
      final f = _f(appDir, badName);
      if (!f.existsSync()) return {};
      return (jsonDecode(f.readAsStringSync()) as List).map((e) => (e as num).toInt()).toSet();
    } catch (_) {
      return {};
    }
  }

  /// 교체 직후: "아직 정상 확인 전"이라고 적어 둔다(다음 시작 때 가드가 본다).
  static void writePending(int fromBuild, int toBuild, List<String> added, [String? appDir]) {
    try {
      _f(appDir, pendingName).writeAsStringSync(jsonEncode({'from': fromBuild, 'to': toBuild, 'tries': 0, 'added': added}));
    } catch (_) {}
  }

  /// 앱을 켤 때 한 번(cleanupOld 대신). 업데이트 직후가 아니면 옛 파일만 치운다.
  /// 업데이트 직후면 시작 횟수를 세고, [maxTries]번 넘게 정상 표시 없이 다시 켜지면
  /// 옛 파일(`*.rbold`)을 되살리고 새로 생긴 파일을 지운 뒤, 그 빌드를 `.rbbad`에 적는다.
  /// 되돌렸으면 true(호출한 쪽이 옛 버전을 다시 실행하고 끝낸다).
  static bool startGuard([String? appDir]) {
    final pf = _f(appDir, pendingName);
    Map<String, dynamic>? p;
    try {
      if (pf.existsSync()) p = (jsonDecode(pf.readAsStringSync()) as Map).cast<String, dynamic>();
    } catch (_) {
      try {
        pf.deleteSync();
      } catch (_) {}
    }
    if (p == null) {
      cleanupOld(appDir);
      return false;
    }
    final tries = ((p['tries'] as num?)?.toInt() ?? 0) + 1;
    if (tries <= maxTries) {
      try {
        pf.writeAsStringSync(jsonEncode({...p, 'tries': tries}));
      } catch (_) {}
      return false;
    }
    rollback(appDir, p);
    return true;
  }

  /// 이전 버전으로 되돌리기.
  static void rollback(String? appDir, Map<String, dynamic> p) {
    final dir = _dir(appDir);
    final sep = Platform.pathSeparator;
    for (final rel in ((p['added'] as List?) ?? const []).map((e) => '$e')) {
      _drop(File('$dir$sep$rel'));
    }
    try {
      for (final old in Directory(dir).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith(oldSuffix))) {
        final target = old.path.substring(0, old.path.length - oldSuffix.length);
        _drop(File(target));
        try {
          old.renameSync(target);
        } catch (_) {}
      }
    } catch (_) {}
    final to = (p['to'] as num?)?.toInt();
    if (to != null) {
      try {
        _f(appDir, badName).writeAsStringSync(jsonEncode(({...readBad(appDir), to}).toList()..sort()));
      } catch (_) {}
    }
    try {
      _f(appDir, pendingName).deleteSync();
    } catch (_) {}
  }

  /// 정상 시작(20초 버팀) 때: 업데이트 확인 표시를 지우고 옛 파일을 치운다.
  static void markHealthy([String? appDir]) {
    try {
      final pf = _f(appDir, pendingName);
      if (pf.existsSync()) pf.deleteSync();
    } catch (_) {}
    cleanupOld(appDir);
  }

  bool _autoBusy = false;

  /// 자동 설치: 관리자가 자동 업데이트를 한 번 허락했고(policy.autoAppUpdate),
  /// 단계 배포 대상이며, 돌고 있는 작업이 없을 때만 조용히 설치한다. 설치를 시작했으면 true.
  Future<bool> autoInstallIfIdle({required int runningJobs, void Function(String)? onStatus}) async {
    if (_autoBusy || Platform.isAndroid || !policy.autoAppUpdate || runningJobs > 0) return false;
    _autoBusy = true;
    try {
      if (!await check() || !available) return false;
      if (runningJobs > 0) return false;
      onStatus?.call(T.s('새 버전 {0}을(를) 자동으로 설치합니다', [latestVersion]));
      await install(onStatus: onStatus);
      return true;
    } finally {
      _autoBusy = false;
    }
  }

  /// 업데이트 버튼을 눌렀을 때. 관리자 승인 → 내려받기·검증 → 설치.
  Future<String> start({void Function(String)? onStatus}) async {
    void say(String s) {
      state = s;
      onStatus?.call(s);
    }

    if (!available) return T.s('이미 최신 버전입니다');
    if (!await verifyManifest(latest!)) {
      return state = T.s('업데이트 서명 확인 실패: 인증된 관리자 PC의 서명이 아니어서 설치를 멈췄습니다');
    }
    if (!policy.autoAppUpdate) {
      say(T.s('관리자에게 "업데이트 시작" 승인을 요청했습니다'));
      final ok = await policy.requestAndWait('app_update', 'v$latestVersion', onStatus: say);
      if (!ok) return state = T.s('관리자가 업데이트를 승인하지 않았습니다');
    }
    return install(onStatus: say);
  }

  /// 관리자가 원격으로 "업데이트 시작"을 보냈을 때 (승인된 것으로 보고 바로 설치).
  Future<String> install({void Function(String)? onStatus}) async {
    await check();
    if (!newer) return T.s('설치할 새 버전이 없습니다');
    if (!await verifyManifest(latest!)) {
      return T.s('업데이트 서명 확인 실패: 인증된 관리자 PC의 서명이 아니어서 설치를 멈췄습니다');
    }
    if (Platform.isAndroid) {
      // 허브가 APK를 내려줌 → 안드로이드 설치 화면 (사용자가 "설치"만 누름)
      final u = Uri.parse('${settings.hubUrl}/api/remote/update/apk?key=${settings.hubToken}');
      await launchUrl(u, mode: LaunchMode.externalApplication);
      return T.s('APK를 내려받습니다. 설치 화면에서 "설치"를 눌러 주세요');
    }
    final info = await infoForHub();
    final w = artifactFor(info);
    final path = w?['path'] as String?;
    if (path == null || !File(path).existsSync()) return T.s('업데이트 파일이 없습니다: {0}', [path]);
    onStatus?.call(T.s('파일 확인 중 (SHA-256)…'));
    final digest = sha256.convert(await File(path).readAsBytes()).toString();
    if (w?['sha256'] != null && digest != '${w!['sha256']}'.toLowerCase()) {
      return T.s('업데이트 파일이 손상되었거나 바뀌었습니다. 설치를 멈췄습니다');
    }
    // 사용자 폴더 안에서만 교체 (관리자 권한·레지스트리 사용 안 함)
    final appDir = File(Platform.resolvedExecutable).parent.path;
    final exe = Platform.resolvedExecutable;
    // 1순위: 스크립트 없이 앱이 직접 교체한다. 윈도우 보안(스마트 앱 컨트롤 등)은 서명 없는 스크립트를 막기 때문.
    onStatus?.call(T.s('새 버전으로 바꾸는 중…'));
    final added = <String>[];
    final swapError = await swapInPlace(appDir, path, added: added);
    if (swapError == null) {
      writePending(appBuild, latestBuild, added, appDir); // 새 버전이 정상으로 켜지지 않으면 자동 롤백

      await Process.start(exe, [], mode: ProcessStartMode.detached);
      exit(0);
    }
    // 2순위(예전 방식): 직접 교체가 안 되는 PC에서만 스크립트로 교체한다.
    final script = File('${Directory.systemTemp.path}\\royalboss_update.ps1');
    await script.writeAsString('''
\$ErrorActionPreference = "Stop"
Wait-Process -Id $pid -Timeout 60 -ErrorAction SilentlyContinue
\$backup = "$appDir.old"
if (Test-Path \$backup) { Remove-Item \$backup -Recurse -Force }
Copy-Item "$appDir" \$backup -Recurse
try {
  Expand-Archive -Path "$path" -DestinationPath "$appDir" -Force
} catch {
  Remove-Item "$appDir" -Recurse -Force; Rename-Item \$backup "$appDir"
}
Start-Process "$exe"
''');
    await Process.start('powershell', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', script.path],
        mode: ProcessStartMode.detached);
    exit(0);
  }
}
