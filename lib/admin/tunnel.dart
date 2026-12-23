import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../core/i18n.dart';

/// 어디서든 관리 서버에 접속하게 하는 Cloudflare 무료 터널.
///  - 토큰이 없으면 "빠른 터널": 설정 없이 바로 https://xxxx.trycloudflare.com 주소가 생김 (재시작하면 주소 바뀜 → 랑데부로 알려줌)
///  - 토큰이 있으면 "이름 있는 터널": 내 도메인의 고정 주소 (IP·재시작과 무관하게 항상 같음)
/// 나가는 연결만 쓰므로 공유기 포트 열기·방화벽 예외가 필요 없다.
class Tunnel {
  Tunnel({required this.localPort, required this.onUrl, this.onLog});
  final int localPort;
  final void Function(String url) onUrl;
  final void Function(String line)? onLog;
  Process? _p;
  String url = '';
  String state = T.s('꺼짐');
  bool _stop = false;
  int _backoff = 5;

  static final _quick = RegExp(r'https://[a-z0-9-]+\.trycloudflare\.com');

  Future<String?> _exe() async {
    final r = await Process.run(Platform.isWindows ? 'where' : 'which', ['cloudflared']);
    if (r.exitCode == 0) return '${r.stdout}'.split(RegExp(r'\r?\n')).first.trim();
    if (Platform.isWindows) {
      final local = '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\WinGet\\Links\\cloudflared.exe';
      if (File(local).existsSync()) return local;
    }
    return null;
  }

  /// cloudflared가 없으면 winget으로 사용자 범위에 설치 (관리자 권한 불필요한 경우가 대부분).
  Future<String?> ensureInstalled() async {
    var exe = await _exe();
    if (exe != null || !Platform.isWindows) return exe;
    state = T.s('cloudflared 설치 중…');
    onLog?.call(state);
    await Process.run('winget', ['install', '-e', '--id', 'Cloudflare.cloudflared', '--silent', '--accept-source-agreements', '--accept-package-agreements']);
    exe = await _exe();
    return exe;
  }

  Future<void> start({String token = '', String fixedUrl = ''}) async {
    _stop = false;
    final exe = await ensureInstalled();
    if (exe == null) {
      state = T.s('cloudflared를 설치하지 못했습니다');
      onLog?.call(state);
      return;
    }
    final args = token.isNotEmpty
        ? ['tunnel', '--no-autoupdate', 'run', '--token', token]
        : ['tunnel', '--no-autoupdate', '--url', 'http://localhost:$localPort'];
    state = T.s('연결 중…');
    _p = await Process.start(exe, args);
    if (token.isNotEmpty && fixedUrl.isNotEmpty) {
      url = fixedUrl;
      onUrl(url);
    }
    void read(String line) {
      onLog?.call(line);
      final m = _quick.firstMatch(line);
      if (m != null && m.group(0) != url) {
        url = m.group(0)!;
        state = T.s('켜짐');
        _backoff = 5;
        onUrl(url);
      }
      if (line.contains('Registered tunnel connection')) state = T.s('켜짐');
    }

    _p!.stderr.transform(const Utf8Decoder(allowMalformed: true)).transform(const LineSplitter()).listen(read);
    _p!.stdout.transform(const Utf8Decoder(allowMalformed: true)).transform(const LineSplitter()).listen(read);
    unawaited(_p!.exitCode.then((code) {
      state = T.s('끊김 (코드 {0}) · {1}초 뒤 다시 연결', [code, _backoff]);
      onLog?.call(state);
      if (_stop) return;
      Timer(Duration(seconds: _backoff), () => start(token: token, fixedUrl: fixedUrl));
      _backoff = (_backoff * 2).clamp(5, 300);
    }));
  }

  void stop() {
    _stop = true;
    _p?.kill();
    state = T.s('꺼짐');
  }
}
