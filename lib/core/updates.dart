import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'policy.dart';
import 'settings.dart';
import 'trust.dart';
import 'i18n.dart';

const appVersion = '1.4.0'; // pubspec.yaml의 version과 반드시 같아야 한다(test/version_test.dart가 강제)
const appBuild = 19;

/// 이 실행파일이 관리자(서버)툴 빌드인지. admin_main.dart 의 main()이 true로 세운다.
/// 업데이트 설치 시 어느 아티팩트(클라이언트용 windows / 서버용 admin)를 받을지 가른다.
bool appIsAdmin = false;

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
  bool get available => latest != null && ((latest!['build'] as num?)?.toInt() ?? 0) > appBuild;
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
    if (!available) return T.s('설치할 새 버전이 없습니다');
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
