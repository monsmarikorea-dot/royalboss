import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../core/frame_menus.dart';
import '../core/catalog.dart';
import '../core/discovery.dart';
import '../core/google_loopback.dart';
import '../core/rules.dart';
import '../core/totp.dart';
import '../core/trust.dart';
import 'recovery_mail.dart';
import 'web_console.dart';
import '../core/i18n.dart';

/// ROYALBOSS 원격 관리 서버.
/// 계정을 만들고, 개인정보 허용·프로젝트 실행·앱 업데이트 같은 권한을 승인한다.
/// 모든 변경은 감사 로그에 남는다.
class AdminServer {
  AdminServer(this.dataFile);
  final File dataFile;
  HttpServer? _server;
  Map<String, dynamic> db = {};
  final Map<String, DateTime> _adminSessions = {};
  final Map<String, int> _failures = {};
  final _changes = StreamController<void>.broadcast();
  Stream<void> get changes => _changes.stream;
  int port = 31600;
  DateTime? _startedAt; // 가동 시작 시각(라이브 상태/헬스용)

  // ───── 데이터 ─────
  Future<void> load() async {
    if (await dataFile.exists()) {
      try {
        db = jsonDecode(await dataFile.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        final bak = File('${dataFile.path}.bak');
        if (await bak.exists()) db = jsonDecode(await bak.readAsString()) as Map<String, dynamic>;
      }
    }
    db.putIfAbsent('accounts', () => <String, dynamic>{});
    db.putIfAbsent('requests', () => <dynamic>[]);
    db.putIfAbsent('audit', () => <dynamic>[]);
    db.putIfAbsent('admin', () => <String, dynamic>{});
    db.putIfAbsent('devices', () => <String, dynamic>{});
    db.putIfAbsent('commands', () => <dynamic>[]);
    db.putIfAbsent('policyVersion', () => 1);
    db.putIfAbsent('feedback', () => <dynamic>[]);
    db.putIfAbsent('serverId', () => randomToken(12));
    db.putIfAbsent('serverKey', () => randomToken(32));
    db.putIfAbsent('publicUrl', () => '');
    db.putIfAbsent('rendezvous', () => <String, dynamic>{'gistId': '', 'token': '', 'readUrl': ''});
    db.putIfAbsent('groups', () => <String, dynamic>{});
    db.putIfAbsent('members', () => <dynamic>[]);
    db.putIfAbsent('incidents', () => <dynamic>[]);
    db.putIfAbsent('maxClientBuild', () => 0);
    await _ensureIdentity();
  }

  // ───── 관리자 PC 신원 (안티-스푸핑) ─────
  AdminIdentity? identity;
  String get rootPub => identity?.rootPub ?? '';
  Set<String> get revoked => identity?.revoked ?? const {};

  /// 신원이 없으면 이 PC를 루트 CA로 만들어 키쌍·인증서를 생성한다.
  Future<void> _ensureIdentity() async {
    if (db['identity'] != null) {
      identity = AdminIdentity.fromJson((db['identity'] as Map));
      return;
    }
    identity = await AdminIdentity.createRoot(serverId, 'ROYALBOSS Admin ($serverId)');
    db['identity'] = identity!.toJson();
    _log('system', T.s('관리자 신원(루트 CA) 생성: {0}', [keyFingerprint(rootPub)]));
    await _save();
  }

  /// 다른 관리자 PC를 등록한다: 그 PC의 공개키에 루트가 서명한 인증서를 발급.
  Future<Map<String, dynamic>> issueCert(String adminId, String label, String pub,
      {List<String> caps = const ['update', 'command'], int days = 1825, String by = 'admin'}) async {
    final cert = await identity!.issue(adminId, label, pub, caps: caps, days: days);
    _log(by, T.s('관리자 PC 인증서 발급: {0} ({1})', [label, adminId]));
    await _save();
    return cert.toJson();
  }

  /// 관리자 PC를 폐기(탈취 대비)하거나 복구한다.
  Future<void> setRevoked(String adminId, bool revoke, {String by = 'admin'}) async {
    final set = {...revoked};
    revoke ? set.add(adminId) : set.remove(adminId);
    identity!.revoked = set;
    db['identity'] = identity!.toJson();
    db['policyVersion'] = (db['policyVersion'] as int? ?? 1) + 1;
    _log(by, T.s('관리자 PC {0}: {1}', [revoke ? T.s('폐기') : T.s('복구'), adminId]));
    await _save();
  }

  /// 빌드된 version.json 에 이 관리자 PC(인증서)의 서명을 붙인다.
  /// 서명 없는/위조된 업데이트는 앱이 거부하므로, 배포 전 한 번 서명해야 한다.
  Future<Map<String, dynamic>> signManifest(Map<String, dynamic> m) async {
    final base = {...m}..remove('sig');
    base['cert'] = identity!.cert!.toJson();
    final sig = await identity!.signPayload(utf8.encode(canonicalJson(base)));
    return {...base, 'sig': sig};
  }

  /// D:\TEMP\APP\version.json 같은 파일을 읽어 서명해서 다시 쓴다.
  Future<String> signVersionFile(String path) async {
    final f = File(path);
    if (!await f.exists()) throw StateError(T.s('version.json 이 없습니다: {0}', [path]));
    final m = (jsonDecode(await f.readAsString()) as Map).cast<String, dynamic>();
    final signed = await signManifest(m);
    await f.writeAsString(const JsonEncoder.withIndent(' ').convert(signed));
    _log('admin', T.s('업데이트 서명: {0} (v{1})', [path, signed['version']]));
    await _save();
    return T.s('서명 완료: {0} — 발급자 {1}', [signed['version'], identity!.cert!.label]);
  }

  // ───── 업데이트 거버넌스 (일정·조건) — 관리자 메뉴에서만 설정 ─────
  /// 클라이언트/관리자 업데이트의 적용 일정·조건. 관리자만 바꾼다.
  ///  target: 'client'|'admin'|'both', minBuild: 최소 적용 빌드,
  ///  windowStartHour~windowEndHour: 허용 시간대(로컬 시, 자정 넘김 허용),
  ///  autoApply: 조건 충족 시 자동 적용, requireApproval: '업데이트 시작' 승인 필요.
  Map<String, dynamic> get updatePolicy => (db.putIfAbsent('updatePolicy', () => <String, dynamic>{
        'enabled': false, 'target': 'both', 'minBuild': 0, 'groupId': '',
        'windowStartHour': 0, 'windowEndHour': 24, 'autoApply': false, 'requireApproval': true,
      }) as Map).cast<String, dynamic>();

  /// 배포판 소스 공개 방식(관리자 옵션). private(기본) = GPL 계열 구성 요소를 막은 비공개판만 배포,
  /// public = 공개판 허용(소스를 공개해야 할 수 있음). 클라이언트는 이 값으로 받을 업데이트를 고른다.
  String get sourceMode => '${updatePolicy['sourceMode'] ?? 'private'}' == 'public' ? 'public' : 'private';
  Future<void> setSourceMode(String mode, {String by = 'admin'}) async {
    updatePolicy['sourceMode'] = mode == 'public' ? 'public' : 'private';
    db['policyVersion'] = (db['policyVersion'] as int? ?? 1) + 1;
    _log(by, T.s('배포판 소스: {0}', [sourceMode == 'public' ? T.s('공개') : T.s('비공개')]));
    await _save();
  }

  Future<void> setUpdatePolicy(Map<String, dynamic> patch, {String by = 'admin'}) async {
    final p = updatePolicy;
    for (final k in const ['enabled', 'autoApply', 'requireApproval']) {
      if (patch.containsKey(k)) p[k] = patch[k] == true;
    }
    if (const ['client', 'admin', 'both'].contains(patch['target'])) p['target'] = patch['target'];
    // groupId: '' = 모든 그룹, 아니면 해당 그룹 클라이언트만 롤아웃 대상.
    if (patch.containsKey('groupId')) {
      final g = '${patch['groupId'] ?? ''}';
      if (g.isEmpty || groups.containsKey(g)) p['groupId'] = g;
    }
    if (patch['minBuild'] != null) p['minBuild'] = (patch['minBuild'] as num).toInt().clamp(0, 1 << 30);
    if (patch['windowStartHour'] != null) p['windowStartHour'] = (patch['windowStartHour'] as num).toInt().clamp(0, 24);
    if (patch['windowEndHour'] != null) p['windowEndHour'] = (patch['windowEndHour'] as num).toInt().clamp(0, 24);
    db['policyVersion'] = (db['policyVersion'] as int? ?? 1) + 1;
    _log(by, T.s('업데이트 정책 변경: {0}', [jsonEncode(p)]));
    await _save();
  }

  /// 관리자 '업데이트 시작': 지정 그룹(groupId '' = 전체)을 대상으로 자동 적용을 켠다.
  /// 클라이언트는 member_status/상태 폴링으로 policyVersion 변경을 보고 자기 그룹이면 자동 적용.
  Future<void> startGroupUpdate(String groupId, {int minBuild = 0, String target = 'client'}) async {
    await setUpdatePolicy({
      'enabled': true, 'autoApply': true, 'requireApproval': false,
      'target': const ['client', 'admin', 'both'].contains(target) ? target : 'client',
      'groupId': groupId, 'minBuild': minBuild,
    }, by: 'admin:start_group_update');
  }

  /// 대상(target)의 빌드(build)를 지금(now) 적용해도 되는지 + 승인 필요 여부 + 사유.
  /// 앱/관리자 클라이언트가 업데이트 적용 전에 이 판단을 따른다.
  ({bool allowed, bool needsApproval, String reason}) updateAllowed(
      {required String target, required int build, DateTime? now, bool approved = false, String clientGroupId = ''}) {
    final p = updatePolicy;
    if (p['enabled'] != true) return (allowed: false, needsApproval: false, reason: T.s('자동 업데이트 정책이 꺼져 있습니다(수동).'));
    final t = '${p['target']}';
    if (t != 'both' && t != target) return (allowed: false, needsApproval: false, reason: T.s('대상({0})이 정책 범위가 아님(정책={1}).', [target, t]));
    // 그룹 단위 롤아웃: 정책에 groupId가 지정되면 그 그룹 소속 클라이언트만 적용.
    final pg = '${p['groupId'] ?? ''}';
    if (pg.isNotEmpty && pg != clientGroupId) {
      return (allowed: false, needsApproval: false, reason: T.s('이 업데이트는 그룹({0}) 전용입니다(내 그룹={1}).', [pg, clientGroupId.isEmpty ? T.s('없음') : clientGroupId]));
    }
    if (build < (p['minBuild'] as num).toInt()) return (allowed: false, needsApproval: false, reason: T.s('최소 적용 빌드({0}) 미만.', [p['minBuild']]));
    final h = (now ?? DateTime.now()).hour;
    final s = (p['windowStartHour'] as num).toInt(), e = (p['windowEndHour'] as num).toInt();
    final inWindow = s <= e ? (h >= s && h < e) : (h >= s || h < e); // 자정 넘는 구간 허용
    if (!inWindow) return (allowed: false, needsApproval: false, reason: T.s('허용 시간대({0}~{1}시) 밖(현재 {2}시).', [s, e, h]));
    if (p['requireApproval'] == true && !approved) return (allowed: false, needsApproval: true, reason: T.s('관리자 "업데이트 시작" 승인 필요.'));
    return (allowed: true, needsApproval: false, reason: p['autoApply'] == true ? T.s('자동 적용 허용') : T.s('적용 가능(수동 실행)'));
  }

  // ───── 스케줄(정기 작업) — 관리자 AI 채팅으로 말로 잡는다 ─────
  /// kind: research(새 업체·기능 리서치) | update(정기 업데이트 점검) | scout | custom
  List<dynamic> get schedules => db.putIfAbsent('schedules', () => <dynamic>[]) as List;

  Future<Map<String, dynamic>> addSchedule({required String kind, required int everyMinutes, String note = '', String by = 'admin'}) async {
    final s = {
      'id': randomToken(8), 'kind': kind, 'everyMinutes': everyMinutes.clamp(1, 60 * 24 * 30),
      'note': note, 'enabled': true, 'created': DateTime.now().toIso8601String(), 'lastRun': null,
    };
    schedules.insert(0, s);
    if (schedules.length > 200) schedules.removeLast();
    // 리서치/스카우팅 일정이면 실제 스카우트 주기도 맞춰 준다.
    if (kind == 'research' || kind == 'scout') startScout(every: Duration(minutes: s['everyMinutes'] as int));
    _log(by, T.s('일정 추가: {0} 매 {1}분 {2}', [kind, s['everyMinutes'], note.isEmpty ? '' : '($note)']));
    await _save();
    return s.cast<String, dynamic>();
  }

  /// 업데이트 성공 자가확인: 각 기기가 목표 버전을 보고하는지 대조한다.
  /// 관리자 앱은 클라이언트 기능을 그대로 포함하므로 같은 화면에서 바로 확인할 수 있다.
  List<Map<String, dynamic>> updateStatus(String targetVersion) => [
        for (final d in devices.values.cast<Map>())
          {'device': d['device'], 'account': d['account'], 'version': d['version'], 'applied': '${d['version']}' == targetVersion}
      ];

  /// 모든 기기가 목표 버전을 보고하면 업데이트가 완료된 것으로 본다.
  bool updateFullyApplied(String targetVersion) =>
      devices.isNotEmpty && devices.values.cast<Map>().every((d) => '${d['version']}' == targetVersion);

  Future<bool> cancelSchedule(String id, {String by = 'admin'}) async {
    final before = schedules.length;
    schedules.removeWhere((s) => (s as Map)['id'] == id);
    if (schedules.length == before) return false;
    _log(by, T.s('일정 취소: {0}', [id]));
    await _save();
    return true;
  }

  // ───── 새 API 업체 정기 리서치 ─────
  Timer? _scoutTimer;
  List<dynamic> get providerNews => db.putIfAbsent('providerNews', () => <dynamic>[]) as List;

  /// 12시간마다 무료 API 목록을 다시 읽고, 처음 보는 업체를 소식으로 남긴다.
  /// 앱은 하트비트로 이 소식을 받아 키 연결 화면에 알림을 띄운다.
  void startScout({Duration every = const Duration(hours: 12)}) {
    _scoutTimer?.cancel();
    Future<void>.delayed(const Duration(seconds: 20), scoutOnce);
    _scoutTimer = Timer.periodic(every, (_) => scoutOnce());
  }

  Future<int> scoutOnce() async {
    try {
      final r = await http.get(Uri.parse(Catalog.sourceUrl)).timeout(const Duration(seconds: 30));
      if (r.statusCode != 200) return 0;
      final found = Catalog.parse(utf8.decode(r.bodyBytes));
      if (found.length < 5) return 0; // 형식이 바뀌면 건너뜀
      final known = ((db['knownProviders'] as List?) ?? []).cast<String>().toSet();
      final first = known.isEmpty;
      var added = 0;
      for (final p in found) {
        if (known.add(p.id) && !first) {
          // 관리자가 승인해야 앱에 알림이 간다
          providerNews.insert(0, {...p.toJson(), 'found': DateTime.now().toIso8601String(), 'status': 'pending'});
          added++;
        }
      }
      db['knownProviders'] = known.toList();
      db['scoutAt'] = DateTime.now().toIso8601String();
      if (providerNews.length > 200) providerNews.removeRange(200, providerNews.length);
      if (added > 0) _log('system', T.s('새 API 업체 {0}곳 발견 (승인 대기)', [added]));
      await _save();
      return added;
    } catch (_) {
      return 0;
    }
  }

  /// [since] 이후에 관리자가 승인한 업체 소식 (앱은 'found' 대신 승인 시각을 기준으로 받는다).
  List<dynamic> newsSince(String since) => providerNews
      .cast<Map>()
      .where((n) => n['status'] == 'approved' && (since.isEmpty || '${n['approvedAt']}'.compareTo(since) > 0))
      .map((n) => {...n, 'found': n['approvedAt']})
      .toList();

  /// 새 업체 승인/거절. 승인하면 다음 하트비트에 모든 앱의 "키 미등록" 탭에 알림이 뜬다.
  Future<void> decideProvider(String id, bool approve, {String by = 'admin'}) async {
    final n = providerNews.cast<Map>().firstWhere((x) => x['id'] == id && x['status'] == 'pending', orElse: () => {});
    if (n.isEmpty) throw StateError(T.s('대기 중인 업체가 아닙니다: {0}', [id]));
    n['status'] = approve ? 'approved' : 'denied';
    n['approvedAt'] = DateTime.now().toIso8601String();
    _log(by, T.s('새 업체 {0}: {1}', [approve ? T.s('승인') : T.s('거절'), n['name']]));
    await _save();
  }

  // ───── 클라이언트 로그(정지·멈춤·오류) → 패치 대기열 ─────
  /// 같은 문제(sig)는 한 줄로 묶는다: {sig, kind, message, count, devices[], accounts[], versions[],
  /// firstBuild, lastBuild, first, last, status(open|queued|done|ignored), note}
  List<dynamic> get incidents => db['incidents'] as List;
  int get maxClientBuild => (db['maxClientBuild'] as num?)?.toInt() ?? 0;
  int get openIncidents => incidents.cast<Map>().where((i) => incidentState(i) == 'open' || incidentState(i) == 'recurred').length;
  static const incidentStatus = {'open': '새 문제', 'queued': '패치 대기', 'done': '패치 완료', 'ignored': '무시'};
  static const incidentKinds = {'crash': '비정상 종료', 'hang': '화면 멈춤', 'stall': '작업 멈춤', 'error': '오류', 'misbehave': '잘못된 동작'};

  /// 화면에 보여줄 상태. 저장된 상태에 더해 자동 판정 두 가지가 붙는다:
  ///  - verified: 문제가 났던 빌드보다 새 빌드의 클라이언트가 접속 중인데 재발 보고가 없음(패치 후 재발 없음)
  ///  - recurred: '패치 완료'로 표시한 뒤 더 새 빌드에서 또 보고됨(재발)
  String incidentState(Map i) {
    final status = '${i['status'] ?? 'open'}';
    final last = (i['lastBuild'] as num?)?.toInt() ?? 0;
    final fixed = (i['fixedBuild'] as num?)?.toInt() ?? 0;
    if (status == 'ignored') return 'ignored';
    if (status == 'done') return fixed > 0 && last > fixed ? 'recurred' : 'done';
    if (maxClientBuild > last && last > 0) return 'verified';
    return status;
  }

  /// 하트비트에 실려 온 문제 기록을 합친다.
  void recordIncidents(String account, String device, int build, List<dynamic> items) {
    for (final raw in items.take(50)) {
      if (raw is! Map) continue;
      final sig = '${raw['sig'] ?? ''}';
      if (sig.isEmpty || sig.length > 64) continue;
      final n = ((raw['count'] as num?)?.toInt() ?? 1).clamp(1, 100000);
      final b = (raw['build'] as num?)?.toInt() ?? build;
      final msg = '${raw['message'] ?? ''}';
      var i = incidents.cast<Map>().firstWhere((x) => x['sig'] == sig, orElse: () => {});
      if (i.isEmpty) {
        i = <String, dynamic>{
          'sig': sig, 'kind': '${raw['kind'] ?? 'error'}', 'message': msg.length > 200 ? msg.substring(0, 200) : msg,
          'count': 0, 'devices': <dynamic>[], 'accounts': <dynamic>[], 'versions': <dynamic>[],
          'firstBuild': b, 'lastBuild': b, 'first': raw['first'] ?? DateTime.now().toIso8601String(), 'status': 'open', 'note': '',
        };
        incidents.insert(0, i);
        if (incidents.length > 500) incidents.removeLast();
      }
      i['count'] = ((i['count'] as num?)?.toInt() ?? 0) + n;
      i['last'] = raw['last'] ?? DateTime.now().toIso8601String();
      if (b > ((i['lastBuild'] as num?)?.toInt() ?? 0)) i['lastBuild'] = b;
      for (final (k, v) in [('devices', device), ('accounts', account), ('versions', '${raw['version'] ?? ''}')]) {
        final l = (i[k] as List);
        if (v.isNotEmpty && !l.contains(v) && l.length < 50) l.add(v);
      }
    }
  }

  Future<void> setIncident(String sig, {String? status, String? note, String by = 'admin'}) async {
    final i = incidents.cast<Map>().firstWhere((x) => x['sig'] == sig, orElse: () => {});
    if (i.isEmpty) throw StateError(T.s('기록이 없습니다'));
    if (status != null) {
      if (!incidentStatus.containsKey(status)) throw StateError(T.s('모르는 상태'));
      i['status'] = status;
      // '패치 완료'로 표시할 때의 최신 빌드를 기억해 두고, 그보다 새 빌드에서 또 나오면 재발로 본다.
      if (status == 'done') i['fixedBuild'] = maxClientBuild > ((i['lastBuild'] as num?)?.toInt() ?? 0) ? maxClientBuild : i['lastBuild'];
    }
    if (note != null) i['note'] = note;
    _log(by, T.s('클라이언트 로그 {0}: {1}', [T.s(incidentStatus[i['status']] ?? ''), sig]));
    await _save();
  }

  /// 다음 패치에서 고칠 목록: 새 문제·패치 대기·재발, 많이 난 순. 서버 데이터 폴더에 patch_queue.json 으로도 쓴다.
  List<Map<String, dynamic>> patchQueue() {
    final q = incidents.cast<Map>().where((i) => const {'open', 'queued', 'recurred'}.contains(incidentState(i))).map((i) => {
          'sig': i['sig'], 'kind': i['kind'], 'message': i['message'], 'count': i['count'], 'state': incidentState(i),
          'devices': (i['devices'] as List).length, 'versions': i['versions'], 'firstBuild': i['firstBuild'],
          'lastBuild': i['lastBuild'], 'first': i['first'], 'last': i['last'], 'note': i['note'] ?? '',
        }).toList()
      ..sort((a, b) => ((b['count'] as num?) ?? 0).compareTo((a['count'] as num?) ?? 0));
    return q;
  }

  Future<void> _writePatchQueue() async {
    try {
      final f = File('${dataFile.parent.path}${Platform.pathSeparator}patch_queue.json');
      await f.writeAsString(const JsonEncoder.withIndent(' ').convert({
        'generated': DateTime.now().toIso8601String(), 'maxClientBuild': maxClientBuild, 'items': patchQueue(),
      }));
    } catch (_) {}
  }

  // ───── 기능 개선 요청 ─────
  List<dynamic> get feedback => db['feedback'] as List;
  int get newFeedback => feedback.cast<Map>().where((f) => f['status'] == 'new').length;
  static const feedbackStatus = {'new': '새 요청', 'seen': '확인함', 'planned': '반영 예정', 'done': '반영 완료', 'declined': '보류'};

  Future<Map<String, dynamic>> addFeedback(String account, String device, String text) async {
    final f = {'id': randomToken(10), 'account': account, 'device': device, 'text': text.trim(), 'status': 'new',
      'created': DateTime.now().toIso8601String(), 'reply': ''};
    feedback.insert(0, f);
    if (feedback.length > 1000) feedback.removeLast();
    _log(account, T.s('개선 요청 접수'));
    await _save();
    return f;
  }

  Future<void> setFeedback(String id, {String? status, String? reply, String by = 'admin'}) async {
    final f = feedback.cast<Map>().firstWhere((x) => x['id'] == id, orElse: () => {});
    if (f.isEmpty) throw StateError(T.s('요청이 없습니다'));
    if (status != null) {
      if (!feedbackStatus.containsKey(status)) throw StateError(T.s('모르는 상태'));
      f['status'] = status;
    }
    if (reply != null) f['reply'] = reply;
    f['updated'] = DateTime.now().toIso8601String();
    _log(by, T.s('개선 요청 {0}', [T.s(feedbackStatus[f['status']] ?? '')]));
    await _save();
  }

  /// 관리 메뉴를 열면 새 요청을 "확인함"으로 (알림 배지가 사라짐).
  Future<void> markFeedbackSeen() async {
    var n = 0;
    for (final f in feedback.cast<Map>()) {
      if (f['status'] == 'new') {
        f['status'] = 'seen';
        n++;
      }
    }
    if (n > 0) await _save();
  }

  String get serverId => db['serverId'] as String;
  String get serverKey => db['serverKey'] as String;
  DiscoveryResponder? _responder;

  /// 공개 주소(터널)가 바뀌면 기록하고 랑데부 위치에 올린다 → 밖에 있는 앱도 새 주소를 찾음.
  Future<void> setPublicUrl(String url) async {
    if (db['publicUrl'] == url) return;
    db['publicUrl'] = url;
    final rv = (db['rendezvous'] as Map).cast<String, dynamic>();
    final ok = await RendezvousPublisher.publishGist(
        gistId: '${rv['gistId']}', token: '${rv['token']}', url: url, serverId: serverId, key: serverKey);
    _log('system', T.s('공개 주소 변경: {0}{1}', [url, ok ? T.s(' (랑데부 갱신)') : '']));
    await _save();
  }

  Map<String, dynamic> get devices => (db['devices'] as Map).cast<String, dynamic>();
  List<dynamic> get commands => db['commands'] as List;

  /// 원격 명령: stop_jobs, restart_app, lock, unlock, sync, set (설정 원격 적용), message, start_update
  static const commandNames = {
    'stop_jobs': '실행 중 작업 모두 중지', 'restart_app': '앱 다시 시작', 'lock': '앱 잠금', 'unlock': '잠금 해제',
    'sync': '권한 즉시 동기화', 'set': '설정 원격 적용', 'message': '알림 보내기', 'start_update': '업데이트 시작',
  };

  Future<Map<String, dynamic>> queueCommand(String device, String cmd, Map<String, dynamic> args, {String by = 'admin'}) async {
    if (!commandNames.containsKey(cmd)) throw StateError(T.s('모르는 명령: {0}', [cmd]));
    // 충돌 방지: 같은 기기에 같은 명령이 이미 대기 중이면 새로 만들지 않고 인자만 갱신
    final dup = commands.cast<Map>().where((c) => c['device'] == device && c['cmd'] == cmd && c['status'] == 'queued');
    if (dup.isNotEmpty) {
      dup.first['args'] = args;
      await _save();
      return dup.first.cast<String, dynamic>();
    }
    final c = {'id': randomToken(10), 'device': device, 'cmd': cmd, 'args': args, 'status': 'queued',
      'created': DateTime.now().toIso8601String(), 'policyVersion': db['policyVersion']};
    commands.insert(0, c);
    if (commands.length > 1000) commands.removeLast();
    _log(by, T.s('원격 명령: {0} → {1} {2}', [T.s(commandNames[cmd] ?? cmd), device, args.isEmpty ? '' : jsonEncode(args)]));
    await _save();
    return c;
  }

  Future<void> _save() async {
    await dataFile.parent.create(recursive: true);
    if (await dataFile.exists()) await dataFile.copy('${dataFile.path}.bak');
    await dataFile.writeAsString(const JsonEncoder.withIndent(' ').convert(db));
    _changes.add(null);
  }

  Map<String, dynamic> get accounts => (db['accounts'] as Map).cast<String, dynamic>();
  List<dynamic> get requests => db['requests'] as List;
  List<dynamic> get audit => db['audit'] as List;
  Map<String, dynamic> get admin => (db['admin'] as Map).cast<String, dynamic>();
  /// 처음 설정을 마쳤는가: 구글 계정으로 시작했거나(기본) 비밀번호로 임시 시작했으면 true.
  bool get isSetUp => admin['hash'] != null || '${admin['googleEmail'] ?? ''}'.isNotEmpty;

  /// 관리자 구글 계정(설치 때 구글로 로그인한 계정). 비어 있으면 비밀번호로 시작한 옛 방식.
  String get adminGoogleEmail => '${admin['googleEmail'] ?? ''}';
  bool get hasAdminPassword => admin['hash'] != null;

  void _log(String who, String what) {
    audit.insert(0, {'at': DateTime.now().toIso8601String(), 'who': who, 'what': what});
    if (audit.length > 2000) audit.removeLast();
  }

  /// (구글 로그인 준비 전 임시) 관리자 비밀번호로 시작한다. OTP(인증 앱)는 쓰지 않는다.
  /// [secret]을 주면 옛 방식처럼 2단계 코드도 요구한다(이전 설치·시험용).
  Future<String> setupAdmin(String password, {String? secret}) async {
    final salt = randomToken(16);
    admin
      ..['salt'] = salt
      ..['hash'] = hashPassword(password, salt);
    if (secret != null) {
      admin['totp'] = secret;
    } else {
      admin.remove('totp');
    }
    _log('admin', T.s('관리자 설정'));
    await _save();
    return secret ?? '';
  }

  /// 처음 설정: 구글로 로그인한 계정이 관리자가 된다(OTP 없음). 이미 관리자가 있으면 같은 계정만 받는다.
  Future<void> setupAdminGoogle(String email, {String by = 'admin'}) async {
    final e = email.trim().toLowerCase();
    if (!e.contains('@')) throw StateError(T.s('구글 계정을 확인하지 못했습니다'));
    if (adminGoogleEmail.isNotEmpty && adminGoogleEmail != e) throw StateError(T.s('이 관리자 서버는 다른 구글 계정({0})으로 설치되었습니다', [maskEmail(adminGoogleEmail)]));
    admin['googleEmail'] = e;
    _log(by, T.s('관리자 구글 계정 지정: {0}', [maskEmail(e)]));
    await _save();
  }

  /// 관리자 구글 계정의 드라이브 앱 폴더 갱신 토큰(회사 드라이브·PC 간 공유용, 이 서버 파일에만 둔다).
  Future<void> setAdminDriveToken(String token) async {
    admin['driveRefresh'] = token;
    await _save();
  }

  /// 웹 콘솔 로그인(비밀번호로 시작한 관리자). 2단계는 옛 설치에 인증 앱이 등록된 경우에만 확인한다.
  bool checkAdmin(String password, String code) {
    if (!hasAdminPassword || hashPassword(password, '${admin['salt']}') != admin['hash']) return false;
    final t = '${admin['totp'] ?? ''}';
    return t.isEmpty || Totp.verify(t, code);
  }

  // ───── 관리자 로그인 복구(복구 메일) ─────
  /// 메일을 실제로 보내는 함수(테스트에서 바꾼다).
  MailSender mailSender = sendSmtp;
  DateTime Function() clock = DateTime.now;
  Map<String, dynamic>? _recCode; // {salt, hash, exp, tries} — 메모리에만 둔다(다시 시작하면 무효).
  final List<DateTime> _recSent = [];

  Map<String, dynamic> get recovery => ((admin['recovery'] as Map?) ?? const {}).cast<String, dynamic>();
  String get recoveryEmail => '${recovery['email'] ?? ''}';
  Map<String, dynamic> get recoverySmtp => ((recovery['smtp'] as Map?) ?? const {}).cast<String, dynamic>();

  /// 복구 메일 주소와 보내는 메일 서버가 모두 있어야 코드를 보낼 수 있다.
  bool get recoveryReady => recoveryEmail.isNotEmpty && '${recoverySmtp['host'] ?? ''}'.isNotEmpty;

  static final _emailRe = RegExp(r'^[^\s@]{1,64}@[^\s@]{1,190}\.[^\s@]{2,}$');

  /// 복구 메일과 메일 서버를 저장한다. [pass]를 null로 주면 예전 비밀번호를 그대로 둔다.
  Future<void> setRecovery({required String email, String? host, int? port, String? user, String? pass, String by = 'admin'}) async {
    email = email.trim();
    if (email.isNotEmpty && !_emailRe.hasMatch(email)) throw StateError(T.s('메일 주소 형식이 아닙니다'));
    final old = recoverySmtp;
    final smtp = <String, dynamic>{
      'host': (host ?? '${old['host'] ?? ''}').trim(),
      'port': port ?? old['port'] ?? 587,
      'user': (user ?? '${old['user'] ?? ''}').trim(),
      'pass': pass ?? '${old['pass'] ?? ''}',
    };
    admin['recovery'] = {'email': email, 'smtp': smtp};
    _recCode = null;
    _log(by, T.s('복구 메일 설정 변경'));
    await _save();
  }

  /// 설정이 맞는지 확인용 메일을 보낸다.
  Future<void> testRecoveryMail() async {
    if (!recoveryReady) throw StateError(T.s('복구 메일과 메일 서버를 먼저 저장하세요'));
    await mailSender(recoverySmtp, recoveryEmail, T.s('ROYALBOSS 복구 메일 확인'), T.s('이 메일이 보이면 복구 메일 설정이 맞습니다.'));
    _log('admin', T.s('복구 메일 확인 발송'));
    await _save();
  }

  /// 8자리 숫자 코드를 복구 메일로 보낸다. 10분 동안 한 번만 쓸 수 있다.
  /// 돌려주는 값은 가린 메일 주소. 1분에 한 번, 한 시간에 5번까지만 보낸다.
  Future<String> sendRecoveryCode({String ip = '?'}) async {
    if (!isSetUp) throw StateError(T.s('아직 처음 설정을 하지 않았습니다'));
    if (!recoveryReady) throw StateError(T.s('복구 메일이 등록되어 있지 않습니다. 관리자 PC의 관리자 툴에서 비밀번호를 다시 정하세요'));
    final now = clock();
    _recSent.removeWhere((t) => now.difference(t) > const Duration(hours: 1));
    if (_recSent.isNotEmpty && now.difference(_recSent.last) < const Duration(minutes: 1)) throw StateError(T.s('방금 보냈습니다. 1분 뒤에 다시 시도하세요'));
    if (_recSent.length >= 5) throw StateError(T.s('너무 많이 요청했습니다. 한 시간 뒤에 다시 시도하세요'));
    final rnd = Random.secure();
    final code = List.generate(8, (_) => rnd.nextInt(10)).join();
    final salt = randomToken(16);
    await mailSender(
        recoverySmtp,
        recoveryEmail,
        T.s('ROYALBOSS 관리자 복구 코드'),
        '${T.s('관리자 로그인 복구 코드')}: $code\n\n${T.s('10분 안에 한 번만 쓸 수 있습니다. 요청한 적이 없다면 이 메일을 무시하세요.')}\n(${T.s('요청한 곳')}: $ip)');
    _recSent.add(now);
    _recCode = {'salt': salt, 'hash': hashPassword(code, salt), 'exp': now.add(const Duration(minutes: 10)), 'tries': 0};
    _log('?', T.s('관리자 복구 코드 발송 ({0})', [ip]));
    await _save();
    return maskEmail(recoveryEmail);
  }

  /// 복구 코드가 맞으면 관리자 세션 토큰을 돌려준다(틀리면 null). 5번 틀리면 코드를 버린다.
  Future<String?> recoveryLogin(String code, {String ip = '?'}) async {
    final r = _recCode;
    code = code.replaceAll(RegExp(r'\D'), '');
    if (r == null || clock().isAfter(r['exp'] as DateTime)) {
      _recCode = null;
      return null;
    }
    if (code.length != 8 || hashPassword(code, r['salt'] as String) != r['hash']) {
      r['tries'] = (r['tries'] as int) + 1;
      if ((r['tries'] as int) >= 5) _recCode = null;
      _log('?', T.s('관리자 복구 코드 틀림 ({0})', [ip]));
      await _save();
      return null;
    }
    _recCode = null;
    final t = randomToken();
    _adminSessions[t] = clock().add(const Duration(hours: 8));
    // 비밀번호로 시작한 관리자는 복구로 들어오면 새 비밀번호를 정하게 한다. 구글 계정 관리자는 메일 코드가 곧 로그인.
    if (hasAdminPassword) admin['mustReset'] = true;
    _log('admin', T.s('관리자 복구 코드로 로그인 ({0})', [ip]));
    await _save();
    return t;
  }

  /// 관리자 비밀번호와 2단계 비밀키를 새로 정한다(복구 메일 설정은 그대로). 예전 로그인은 모두 끊는다.
  Future<String> resetAdmin(String password, {String? keepSession, String by = 'admin'}) async {
    if (password.length < 12) throw StateError(T.s('12자 이상으로 정해 주세요'));
    final salt = randomToken(16);
    admin
      ..['salt'] = salt
      ..['hash'] = hashPassword(password, salt)
      ..remove('totp') // OTP(인증 앱)는 더 쓰지 않는다
      ..remove('mustReset');
    _adminSessions.removeWhere((k, _) => k != keepSession);
    _failures.clear();
    _log(by, T.s('관리자 비밀번호 다시 정함'));
    await _save();
    return '';
  }

  // ───── 계정·권한 ─────
  static Map<String, dynamic> defaultPerms() => {
        'piiProviders': <String>[], // 개인정보를 받아도 되는 API 업체 id
        'runProjects': false, // false면 프로젝트 실행·변경마다 승인 필요
        'appUpdate': false, // 앱 업데이트는 관리자가 "업데이트 시작"을 눌러야 진행
        'disabled': false,
      };

  /// authMethod: 'password'(비밀번호만) · 'password_totp'(비밀번호+2단계).
  /// reauthDays>0 이면 그 일수마다 다시 로그인(재인증)해야 한다(예: 매달=30).
  Future<Map<String, dynamic>> createAccount(String name, String password,
      {String by = 'admin', String authMethod = 'password', int reauthDays = 0}) async {
    final id = name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_');
    if (id.isEmpty || accounts.containsKey(id)) throw StateError(T.s('이미 있거나 잘못된 계정 이름입니다'));
    final salt = randomToken(16);
    accounts[id] = {
      'id': id, 'name': name.trim(), 'salt': salt, 'hash': hashPassword(password, salt),
      'token': randomToken(), 'perms': defaultPerms(), 'created': DateTime.now().toIso8601String(),
      'authMethod': authMethod == 'password_totp' ? 'password_totp' : 'password',
      'totp': authMethod == 'password_totp' ? Totp.newSecret() : null,
      'reauthDays': reauthDays < 0 ? 0 : reauthDays,
      'lastAuthAt': DateTime.now().toIso8601String(),
    };
    _log(by, T.s('계정 생성: {0} (인증 {1}{2})', [id, authMethod, reauthDays > 0 ? T.s(', {0}일마다 재인증', [reauthDays]) : '']));
    await _save();
    return accounts[id] as Map<String, dynamic>;
  }

  /// 계정의 로그인 인증 방식을 바꾼다. 2단계로 바꾸면 새 TOTP 시크릿을 만들어 돌려준다.
  Future<Map<String, dynamic>> setAuthMethod(String id, String method, {int? reauthDays, String by = 'admin'}) async {
    final a = accounts[id] as Map?;
    if (a == null) throw StateError(T.s('계정이 없습니다: {0}', [id]));
    a['authMethod'] = method == 'password_totp' ? 'password_totp' : 'password';
    if (method == 'password_totp' && (a['totp'] == null || '${a['totp']}'.isEmpty)) a['totp'] = Totp.newSecret();
    if (reauthDays != null) a['reauthDays'] = reauthDays < 0 ? 0 : reauthDays;
    db['policyVersion'] = (db['policyVersion'] as int? ?? 1) + 1;
    _log(by, T.s('인증 방식 변경: {0} → {1}{2}', [id, method, reauthDays != null ? T.s(', 재인증 {0}일', [a['reauthDays']]) : '']));
    await _save();
    return a.cast<String, dynamic>();
  }

  /// 재인증(다시 로그인)이 필요한가 — reauthDays가 지났으면 true.
  bool reauthDue(Map a) {
    final days = (a['reauthDays'] as int?) ?? 0;
    if (days <= 0) return false;
    final last = DateTime.tryParse('${a['lastAuthAt'] ?? ''}');
    if (last == null) return true;
    return DateTime.now().difference(last).inDays >= days;
  }

  Future<void> deleteAccount(String id, {String by = 'admin'}) async {
    accounts.remove(id);
    _log(by, T.s('계정 삭제: {0}', [id]));
    await _save();
  }

  Future<void> setPerm(String id, String key, Object value, {String by = 'admin'}) async {
    final a = accounts[id] as Map?;
    if (a == null) throw StateError(T.s('계정이 없습니다: {0}', [id]));
    (a['perms'] as Map)[key] = value;
    db['policyVersion'] = (db['policyVersion'] as int? ?? 1) + 1;
    _log(by, T.s('권한 변경: {0}.{1} = {2}', [id, key, value]));
    await _save();
  }

  /// 계정의 한 프레임에서 클라이언트에 열어 줄 메뉴를 정한다. [menus]가 null이면 그 프레임 제한을 없앤다(전부 열림).
  Future<void> setFrameMenus(String id, String frame, List<String>? menus, {String by = 'admin'}) async {
    final a = accounts[id] as Map?;
    if (a == null) throw StateError(T.s('계정이 없습니다: {0}', [id]));
    if (!FrameMenus.frames.contains(frame)) throw StateError(T.s('모르는 프레임입니다: {0}', [frame]));
    final bad = (menus ?? const <String>[]).where((m) => !FrameMenus.menus.contains(m)).toList();
    if (bad.isNotEmpty) throw StateError(T.s('모르는 메뉴입니다: {0}', [bad.join(', ')]));
    final cur = FrameMenus.clean((a['perms'] as Map)['frameMenus']).map((k, v) => MapEntry(k, v as Object));
    menus == null ? cur.remove(frame) : cur[frame] = [for (final m in FrameMenus.menus) if (menus.contains(m)) m];
    (a['perms'] as Map)['frameMenus'] = cur;
    db['policyVersion'] = (db['policyVersion'] as int? ?? 1) + 1;
    _log(by, T.s('메뉴 열기 변경: {0} · {1} = {2}', [id, frame, menus == null ? T.s('전부') : (cur[frame] as List).join(', ')]));
    await _save();
  }

  static const piiMajors = ['claude', 'chatgpt', 'gemini'];

  Future<void> allowPii(String id, String provider, bool allow, {String by = 'admin'}) async {
    final a = accounts[id] as Map?;
    if (a == null) throw StateError(T.s('계정이 없습니다: {0}', [id]));
    // 강제 규칙: 개인정보는 무료 AI로 절대 넘기지 않는다 → 허용할 수 있는 곳은 메이저 3사뿐.
    if (allow && !piiMajors.contains(provider)) {
      throw StateError(T.s('개인정보는 무료·외부 AI에 허용할 수 없습니다. 허용할 수 있는 곳: {0}', [piiMajors.join(', ')]));
    }
    final list = ((a['perms'] as Map)['piiProviders'] as List).cast<String>().toList();
    allow ? (list.contains(provider) ? null : list.add(provider)) : list.remove(provider);
    (a['perms'] as Map)['piiProviders'] = list;
    db['policyVersion'] = (db['policyVersion'] as int? ?? 1) + 1;
    _log(by, T.s('개인정보 {0}: {1} → {2}', [allow ? T.s('허용') : T.s('차단'), id, provider]));
    await _save();
  }

  Map<String, dynamic>? _accountByToken(String? token) {
    if (token == null) return null;
    for (final a in accounts.values) {
      if ((a as Map)['token'] != token || (a['perms'] as Map)['disabled'] == true) continue;
      // 구글 멤버 계정은 '지금도 허용 상태'일 때만 유효(허용 취소·차단·삭제 즉시 반영).
      if (a['member'] != null && !isMemberAllowed('${a['member']}')) return null;
      return a.cast<String, dynamic>();
    }
    return null;
  }

  // ───── 승인 요청 ─────
  Future<Map<String, dynamic>> addRequest(String account, String type, String detail) async {
    final r = {
      'id': randomToken(10), 'account': account, 'type': type, 'detail': detail,
      'status': 'pending', 'created': DateTime.now().toIso8601String(),
    };
    requests.insert(0, r);
    _log(account, T.s('승인 요청: {0} {1}', [type, detail]));
    await _save();
    return r;
  }

  Future<void> decide(String requestId, bool approve, {String by = 'admin'}) async {
    final r = requests.cast<Map>().firstWhere((x) => x['id'] == requestId, orElse: () => {});
    if (r.isEmpty) throw StateError(T.s('요청이 없습니다'));
    // 무료·외부 AI에 대한 개인정보 허용 요청은 승인할 수 없다(강제 규칙) → 거절로 닫는다.
    if (approve && r['type'] == 'pii' && !piiMajors.contains(r['detail'])) approve = false;
    r['status'] = approve ? 'approved' : 'denied';
    r['decided'] = DateTime.now().toIso8601String();
    if (approve && r['type'] == 'pii') await allowPii(r['account'] as String, r['detail'] as String, true, by: by);
    _log(by, '${approve ? '승인' : '거절'}: ${r['type']} ${r['detail']} (${r['account']})');
    await _save();
  }

  List<Map> get pending => requests.cast<Map>().where((r) => r['status'] == 'pending').toList();

  // ───── HTTP ─────
  // ───── 그룹 + 멤버(구글 계정) 가입/허용 ─────
  // 가입 흐름: 클라이언트가 구글 로그인 → 그룹 이름 입력 + 이용 신청 → 멤버가 'pending'으로 뜸
  // → 관리자가 그 구글 계정을 '허용'해야 이용 가능(채팅 오픈). 허용 취소·차단·삭제 가능.
  // 차단(blocked)은 허용보다 우선(어느 그룹에도 못 붙음).
  Map<String, dynamic> get groups => (db['groups'] as Map).cast<String, dynamic>();
  List<dynamic> get members => db['members'] as List;

  /// 구글 idToken → 이메일 검증기(주입형). 기본은 Google tokeninfo. 테스트는 가짜 주입.
  Future<String?> Function(String idToken)? googleVerify;

  // 구글 OAuth 설정(관리자 툴에서 입력). 클라이언트 ID는 공개값, 시크릿은 서버에만 둔다.
  /// 관리자 툴에서 넣은 값이 우선, 없으면 빌드 때 넣은 기본 클라이언트(kGoogleClientId).
  String get googleClientId => db.containsKey('googleClientId') ? '${db['googleClientId'] ?? ''}' : kGoogleClientId;
  String get _googleSecret => db.containsKey('googleClientId') ? '${db['googleClientSecret'] ?? ''}' : kGoogleClientSecret;
  bool get googleConfigured => googleClientId.isNotEmpty;
  Future<void> setGoogleOAuth(String clientId, String clientSecret, {String by = 'admin'}) async {
    db['googleClientId'] = clientId.trim();
    if (clientSecret.trim().isNotEmpty || clientId.trim().isEmpty) db['googleClientSecret'] = clientSecret.trim();
    _log(by, T.s('구글 로그인 설정 변경'));
    await _save();
  }

  /// 관리자가 알려 주는 Qwen 최신 모델 태그(예: qwen3.5). 클라이언트는 이 값이 자기 것과 다르면
  /// '새 버전' 알림만 띄우고, 사용자가 누를 때만 받는다.
  String get qwenLatestTag => '${db['qwenLatestTag'] ?? ''}';
  Future<void> setQwenLatestTag(String tag, {String by = 'admin'}) async {
    db['qwenLatestTag'] = tag.trim();
    _log(by, T.s('Qwen 최신 태그: {0}', [tag.trim()]));
    await _save();
  }

  /// 구글 엔드포인트(테스트에서 가짜 서버로 바꿔 종단 검증).
  String googleTokenUrl = 'https://oauth2.googleapis.com/token';
  String googleTokenInfoUrl = 'https://oauth2.googleapis.com/tokeninfo';

  /// idToken을 구글에 확인하고 이메일을 돌려준다. **우리 클라이언트 ID로 발급된 토큰만** 받는다
  /// (aud 검사 — 다른 앱이 받은 같은 사용자의 토큰으로 사칭하는 것을 막는다).
  Future<String?> verifyGoogle(String idToken) async {
    if (googleVerify != null) return googleVerify!(idToken);
    if (!googleConfigured || idToken.isEmpty) return null;
    try {
      final r = await http
          .post(Uri.parse(googleTokenInfoUrl), body: {'id_token': idToken})
          .timeout(const Duration(seconds: 8));
      if (r.statusCode != 200) return null;
      final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
      if ('${j['aud']}' != googleClientId) return null;
      final exp = int.tryParse('${j['exp'] ?? ''}') ?? 0;
      if (exp != 0 && exp * 1000 < DateTime.now().millisecondsSinceEpoch) return null;
      final email = '${j['email'] ?? ''}'.toLowerCase();
      return (j['email_verified'] == true || j['email_verified'] == 'true') && email.isNotEmpty ? email : null;
    } catch (_) {
      return null;
    }
  }

  /// 브라우저 로그인으로 받은 인가 코드를 구글 토큰으로 바꾼다(PKCE). 시크릿은 서버 밖으로 안 나간다.
  Future<String> exchangeGoogleCode(String code, String codeVerifier, String redirectUri) async =>
      '${(await exchangeGoogleCodeFull(code, codeVerifier, redirectUri))['idToken']}';

  /// 위와 같고, 드라이브 앱 폴더용 갱신 토큰(refreshToken)도 함께 돌려준다(받은 경우).
  Future<Map<String, dynamic>> exchangeGoogleCodeFull(String code, String codeVerifier, String redirectUri) async {
    if (!googleConfigured) throw T.s('관리자 툴에서 구글 로그인(클라이언트 ID)을 먼저 설정해야 합니다');
    final u = Uri.tryParse(redirectUri);
    if (u == null || u.scheme != 'http' || (u.host != '127.0.0.1' && u.host != 'localhost')) {
      throw T.s('허용되지 않는 로그인 경로입니다');
    }
    final r = await http.post(Uri.parse(googleTokenUrl), body: {
      'grant_type': 'authorization_code', 'code': code, 'code_verifier': codeVerifier,
      'client_id': googleClientId, 'client_secret': _googleSecret, 'redirect_uri': redirectUri,
    }).timeout(const Duration(seconds: 12));
    final j = jsonDecode(utf8.decode(r.bodyBytes));
    if (r.statusCode != 200 || j is! Map || '${j['id_token'] ?? ''}'.isEmpty) {
      throw T.s('구글 로그인 확인에 실패했습니다');
    }
    return {'idToken': '${j['id_token']}', if ('${j['refresh_token'] ?? ''}'.isNotEmpty) 'refreshToken': '${j['refresh_token']}'};
  }

  /// 그룹 인증이 필요한 서버인가(그룹이 하나라도 있으면 필요). 클라이언트가 이 값으로 채팅을 잠근다.
  /// 그룹이 있거나 구글 확인이 켜져 있으면 모든 클라이언트는 허용받기 전까지 잠긴다.
  bool get groupGate => groups.isNotEmpty || googleRequired;

  /// 그룹 이름 없이 들어온 구글 확인 신청이 들어가는 기본 그룹.
  static const defaultGroupName = '기본';

  /// 신청자 확인 방식: 구글 로그인이 설정돼 있으면 google, 아니면 device(구글 없이 기기 단위 신청).
  /// device 방식은 신청자를 구글이 보증하지 않으므로, 관리자가 목록의 기기 이름·IP를 보고 허용한다.
  bool get googleRequired => googleConfigured || googleVerify != null;

  /// 구글 없이 신청하는 기기의 목록용 ID. 같은 기기(deviceId)는 항상 같은 ID로 돌아온다.
  String? deviceMemberId(String deviceId, String name) {
    final d = deviceId.trim();
    if (d.length < 16) return null;
    for (final m in members.cast<Map>()) {
      if (m['deviceId'] == d) return '${m['email']}';
    }
    var n = name.trim().replaceAll(RegExp(r'[\s#@]+'), '-');
    if (n.isEmpty) n = 'pc';
    if (n.length > 40) n = n.substring(0, 40);
    // 목록에 보이는 ID가 다른 기기와 겹치면(우연이든 흉내든) 더 긴 꼬리를 붙여 반드시 다른 줄이 되게 한다.
    for (var len = 8; len <= d.length; len += 4) {
      final id = '${n.toLowerCase()}#${d.substring(0, len).toLowerCase()}';
      if (memberByEmail(id) == null) return id;
    }
    return null;
  }

  /// 하드웨어 코드는 정해진 모양(HW-/SW- + 16진수)만 받는다(목록에 아무 글자나 넣지 못하게).
  static String _hw(Object? v) {
    final s = '${v ?? ''}'.trim().toUpperCase();
    return RegExp(r'^(HW|SW)-[0-9A-F]{4}(-[0-9A-F]{4}){3}$').hasMatch(s) ? s : '';
  }

  static String memberAccountId(String email) => 'g:${email.toLowerCase()}';

  /// 설치 PC 대수를 넘은 PC에 돌려주는 답(토큰 없음). 사용자는 "이 PC로 옮기기"를 고를 수 있다.
  Map<String, dynamic> _pcLimitReply(Map m, String email) => {
        'email': email, 'status': 'pc_limit', 'allowed': false, 'groupGate': groupGate,
        'maxDevices': maxDevicesOf(m), 'pcs': [for (final p in pcsOf(m)) '${p['name'] ?? ''}'],
      };

  /// 허용된 구글 멤버의 접속 세션(토큰). 허용이 아니면 null.
  /// 멤버마다 전용 계정을 두어 heartbeat·권한·원격 명령·업데이트가 기존 계정과 같은 길로 흐른다.
  Future<Map<String, dynamic>?> memberSession(String email) async {
    if (!isMemberAllowed(email)) return null;
    final id = memberAccountId(email);
    if (!accounts.containsKey(id)) {
      final salt = randomToken(16);
      accounts[id] = {
        'id': id, 'name': email.toLowerCase(), 'member': email.toLowerCase(),
        'salt': salt, 'hash': hashPassword(randomToken(), salt), // 비밀번호 로그인 불가(무작위)
        'token': randomToken(), 'perms': defaultPerms(), 'created': DateTime.now().toIso8601String(),
        'authMethod': 'google', 'totp': null, 'reauthDays': 0, 'lastAuthAt': DateTime.now().toIso8601String(),
      };
      _log(email, T.s('구글 멤버 접속 계정 생성'));
      await _save();
    }
    final a = accounts[id] as Map;
    return {'token': a['token'], 'perms': a['perms'], 'name': a['name'],
      'serverId': serverId, 'serverKey': serverKey, 'rootKey': rootPub,
      'publicUrl': db['publicUrl'], 'rendezvous': (db['rendezvous'] as Map)['readUrl']};
  }

  /// 허용이 꺼지면 발급했던 토큰을 바꿔 즉시 무효화한다.
  void _revokeMemberSession(String email, {bool remove = false}) {
    final id = memberAccountId(email);
    if (remove) {
      accounts.remove(id);
    } else if (accounts[id] is Map) {
      (accounts[id] as Map)['token'] = randomToken();
    }
  }

  Future<Map<String, dynamic>> createGroup(String name, {String by = 'admin'}) async {
    final n = name.trim();
    if (n.isEmpty) throw T.s('그룹 이름을 입력하세요');
    final id = randomToken(8);
    groups[id] = {'id': id, 'name': n, 'created': DateTime.now().toIso8601String()};
    _log(by, T.s('그룹 생성: {0}', [n]));
    await _save();
    return groups[id] as Map<String, dynamic>;
  }

  Future<void> deleteGroup(String id, {String by = 'admin'}) async {
    if (groups.remove(id) != null) {
      // 이 그룹 소속 멤버는 미지정으로 되돌림(대기)
      for (final m in members.cast<Map>()) {
        if (m['groupId'] == id) {
          m['groupId'] = '';
          if (m['status'] == 'allowed') {
            m['status'] = 'pending';
            _revokeMemberSession('${m['email']}');
          }
        }
      }
      _log(by, T.s('그룹 삭제: {0}', [id]));
      await _save();
    }
  }

  String? _groupIdByName(String name) {
    for (final g in groups.values.cast<Map>()) {
      if ('${g['name']}'.toLowerCase() == name.trim().toLowerCase()) return '${g['id']}';
    }
    return null;
  }

  Map<String, dynamic>? memberByEmail(String email) {
    final e = email.toLowerCase();
    for (final m in members.cast<Map>()) {
      if ('${m['email']}'.toLowerCase() == e) return m.cast<String, dynamic>();
    }
    return null;
  }

  Map<String, dynamic>? memberByKey(String key) {
    if (key.isEmpty) return null;
    for (final m in members.cast<Map>()) {
      if (m['key'] == key) return m.cast<String, dynamic>();
    }
    return null;
  }

  String memberStatus(String email) => memberByEmail(email)?['status'] as String? ?? 'none';
  bool isMemberAllowed(String email) {
    final m = memberByEmail(email);
    return m != null && m['status'] == 'allowed';
  }

  // ───── 회사 저장 위치(회사 구글 드라이브 또는 NAS 공유 폴더) ─────
  // 관리자가 회사 이름과 저장 위치를 정하고 그룹을 지정하면, 그 그룹 사용자의 공유 자료(리서치·툴 목록 등)는
  // 개인 드라이브가 아니라 회사 저장소에 모인다. 회사 계정 로그인 정보·NAS 접속 정보는 이 서버에만 두고
  // 사용자 PC에는 주지 않는다(자료는 관리자 서버를 거쳐 저장). 실제 올리기·받기는 다음 단계(PC 간 공유).
  Map<String, dynamic> get company => ((db['company'] as Map?) ?? (db['company'] = <String, dynamic>{
        'name': '', 'storage': 'none', 'driveEmail': '', 'nasPath': '', 'groups': <dynamic>[],
      })).cast<String, dynamic>();
  String get companyName => '${company['name'] ?? ''}';
  String get companyStorage => '${company['storage'] ?? 'none'}';
  List<String> get companyGroups => [for (final g in (company['groups'] as List? ?? const [])) '$g'];
  bool get companyReady =>
      companyName.isNotEmpty &&
      ((companyStorage == 'drive' && '${company['driveEmail'] ?? ''}'.isNotEmpty) ||
          (companyStorage == 'nas' && '${company['nasOkAt'] ?? ''}'.isNotEmpty));

  Future<void> setCompany({String? name, String? storage, String? nasPath, List<String>? groups, String by = 'admin'}) async {
    final c = company;
    if (name != null) c['name'] = name.trim().length > 60 ? name.trim().substring(0, 60) : name.trim();
    if (storage != null) c['storage'] = const ['none', 'drive', 'nas'].contains(storage) ? storage : 'none';
    if (nasPath != null && nasPath.trim() != c['nasPath']) {
      c['nasPath'] = nasPath.trim();
      c.remove('nasOkAt'); // 경로가 바뀌면 다시 확인해야 쓴다
    }
    if (groups != null) c['groups'] = [for (final g in groups) if (this.groups.containsKey(g)) g];
    _log(by, T.s('회사 저장 위치 설정: {0} ({1})', [companyName, companyStorage]));
    await _save();
  }

  /// 회사 구글 계정 연결(관리자가 회사 계정으로 구글 로그인). 갱신 토큰은 이 서버 파일에만.
  Future<void> setCompanyDrive(String email, String refreshToken, {String by = 'admin'}) async {
    company
      ..['driveEmail'] = email.trim().toLowerCase()
      ..['driveRefresh'] = refreshToken;
    _log(by, T.s('회사 구글 드라이브 연결: {0}', [maskEmail(email)]));
    await _save();
  }

  /// NAS 공유 폴더에 실제로 쓰고 지울 수 있는지 바로 확인한다(관리자 PC에서). 실패하면 사유를 던진다.
  Future<void> testNasPath({String by = 'admin'}) async {
    final p = '${company['nasPath'] ?? ''}';
    if (p.isEmpty) throw StateError(T.s('NAS 공유 폴더 경로를 넣어 주세요'));
    final dir = Directory(p);
    try {
      if (!await dir.exists()) throw StateError(T.s('폴더를 찾지 못했습니다: {0}', [p]));
      final f = File('${dir.path}${Platform.pathSeparator}.royalboss-write-test-${randomToken(4)}');
      await f.writeAsString('ok');
      await f.delete();
    } on StateError {
      rethrow;
    } catch (e) {
      throw StateError(T.s('이 폴더에 쓸 수 없습니다: {0}', [e]));
    }
    company['nasOkAt'] = clock().toIso8601String();
    _log(by, T.s('NAS 공유 폴더 쓰기 확인: {0}', [p]));
    await _save();
  }

  /// 이 멤버가 회사 저장소를 쓰는가(회사 그룹 소속). 클라이언트에는 이름·종류만 알려 준다(접속 정보 없음).
  Map<String, dynamic>? companyFor(Map? m) {
    if (m == null || !companyReady || !companyGroups.contains('${m['groupId'] ?? ''}')) return null;
    return {'name': companyName, 'storage': companyStorage};
  }

  // ───── 상위·하위 규칙 ─────
  // upper = ROYALBOSS 전체 규칙(상위), lower = 유료 3사(Claude·ChatGPT·Gemini)에만 붙는 하위 규칙.
  // 원문은 추가한 그대로 모두 보관하고, 정리본은 버전마다 저장해 언제든 되돌린다.
  static const ruleKinds = ['upper', 'lower'];
  Map<String, dynamic> _ruleStore(String kind) {
    if (!ruleKinds.contains(kind)) throw StateError(T.s('규칙 종류가 맞지 않습니다'));
    final all = (db['rules'] as Map?) ?? (db['rules'] = <String, dynamic>{});
    return ((all[kind] as Map?) ?? (all[kind] = <String, dynamic>{'originals': <dynamic>[], 'versions': <dynamic>[], 'current': -1}))
        .cast<String, dynamic>();
  }

  List<String> rulesOf(String kind) {
    final st = _ruleStore(kind);
    final v = st['versions'] as List, i = (st['current'] as num).toInt();
    return i < 0 || i >= v.length ? const [] : [for (final r in ((v[i] as Map)['rules'] as List)) '$r'];
  }

  List<Map> ruleVersions(String kind) => (_ruleStore(kind)['versions'] as List).cast<Map>();
  int ruleCurrent(String kind) => (_ruleStore(kind)['current'] as num).toInt();
  List<String> ruleOriginals(String kind) => [for (final r in _ruleStore(kind)['originals'] as List) '${(r as Map)['text']}'];

  /// 지금 정리본의 부딪힘(상위·하위 함께 확인).
  List<(String, String, String)> ruleConflicts(String kind) =>
      RuleBook.tidy(rulesOf(kind), higher: kind == 'lower' ? rulesOf('upper') : const []).conflicts;

  Future<RuleTidy> _saveRules(String kind, List<String> next, String why, String by) async {
    final t = RuleBook.tidy(next, higher: kind == 'lower' ? rulesOf('upper') : const []);
    final st = _ruleStore(kind);
    final v = st['versions'] as List;
    final cur = ruleCurrent(kind);
    // 되돌린 뒤 새로 고치면 그 뒤의 버전은 그대로 두고 맨 뒤에 새 버전을 붙인다(기록은 지우지 않는다).
    v.add({'at': clock().toIso8601String(), 'by': by, 'why': why, 'rules': t.rules,
      'removed': [for (final r in t.removed) {'rule': r.$1, 'reason': r.$2, 'kept': r.$3}], 'safe': t.safe, 'from': cur});
    if (v.length > 200) v.removeAt(0);
    st['current'] = v.length - 1;
    db['rulesVersion'] = RuleBook.version(rulesOf('upper'), rulesOf('lower'));
    _log(by, T.s('규칙 정리({0}): {1}줄, 지운 줄 {2}', [kind == 'upper' ? T.s('상위') : T.s('하위'), t.rules.length, t.removed.length]));
    await _save();
    return t;
  }

  /// 규칙을 추가한다(여러 줄 가능). 추가할 때마다 중복 제거·정리가 자동으로 된다.
  Future<RuleTidy> addRules(String kind, String text, {String by = 'admin'}) async {
    final lines = RuleBook.split(text);
    if (lines.isEmpty) throw StateError(T.s('추가할 규칙을 입력하세요'));
    final o = _ruleStore(kind)['originals'] as List;
    for (final l in lines) {
      o.add({'text': l, 'at': clock().toIso8601String(), 'by': by});
    }
    return _saveRules(kind, [...rulesOf(kind), ...lines], T.s('추가'), by);
  }

  /// 정리본에서 한 줄을 뺀다(부딪힘을 고를 때도 씀). 원문 기록은 그대로.
  Future<RuleTidy> removeRule(String kind, String rule, {String by = 'admin'}) =>
      _saveRules(kind, [for (final r in rulesOf(kind)) if (r != rule) r], T.s('빼기'), by);

  /// 예전 정리본으로 되돌린다(그 버전을 지금 버전으로).
  Future<void> revertRules(String kind, int version, {String by = 'admin'}) async {
    final v = ruleVersions(kind);
    if (version < 0 || version >= v.length) throw StateError(T.s('없는 버전입니다'));
    _ruleStore(kind)['current'] = version;
    db['rulesVersion'] = RuleBook.version(rulesOf('upper'), rulesOf('lower'));
    _log(by, T.s('규칙 되돌리기({0}): {1}번 버전', [kind == 'upper' ? T.s('상위') : T.s('하위'), version + 1]));
    await _save();
  }

  /// 클라이언트에 내려 주는 규칙(버전 값으로 바뀐 것만 받게).
  Map<String, dynamic> get rulesPayload =>
      {'version': '${db['rulesVersion'] ?? ''}', 'upper': rulesOf('upper'), 'lower': rulesOf('lower')};

  // ───── 설치 PC 대수 제한(구글 계정 기준) ─────
  // 계정마다 쓸 수 있는 PC 수를 센다. 기본 1대, 관리자가 계정별로 늘린다.
  // PC는 하드웨어 코드(HW-…, 같은 PC면 재설치해도 같음)로 구분하고, 없으면 앱이 만든 기기 ID로 구분한다.
  // 대수를 넘으면 이용할 수 없고, 사용자가 "이 PC로 옮기기"를 고르면 가장 오래 안 쓴 PC를 해제한다.
  static const maxDevicesLimit = 99;
  int get defaultMaxDevices => ((db['defaultMaxDevices'] as num?)?.toInt() ?? 1).clamp(1, maxDevicesLimit);
  Future<void> setDefaultMaxDevices(int n, {String by = 'admin'}) async {
    db['defaultMaxDevices'] = n.clamp(1, maxDevicesLimit);
    _log(by, T.s('계정당 기본 설치 PC 대수: {0}', [db['defaultMaxDevices']]));
    await _save();
  }

  int maxDevicesOf(Map m) => ((m['maxDevices'] as num?)?.toInt() ?? defaultMaxDevices).clamp(1, maxDevicesLimit);
  List<Map> pcsOf(Map m) => ((m['pcs'] as List?) ?? const []).cast<Map>();

  Future<void> setMemberMaxDevices(String email, int n, {String by = 'admin'}) async {
    final m = memberByEmail(email);
    if (m == null) return;
    m['maxDevices'] = n.clamp(1, maxDevicesLimit);
    _log(by, T.s('설치 PC 대수 {0}대: {1}', [m['maxDevices'], email]));
    await _save();
  }

  /// 관리자가 어떤 PC의 사용을 해제한다(그 PC는 다음 확인 때 잠긴다).
  Future<void> releasePc(String email, String pcId, {String by = 'admin'}) async {
    final m = memberByEmail(email);
    if (m == null) return;
    (m['pcs'] as List?)?.removeWhere((p) => (p as Map)['id'] == pcId);
    _log(by, T.s('설치 PC 해제: {0} ({1})', [email, pcId]));
    await _save();
  }

  /// 요청에서 PC 식별값을 고른다: 하드웨어 코드가 있으면 그것, 없으면 기기 ID(16~64자 16진수).
  static String pcIdOf(Map body) {
    final hw = _hw(body['hw']);
    if (hw.isNotEmpty) return hw;
    final d = '${body['deviceId'] ?? ''}'.trim().toLowerCase();
    return RegExp(r'^[0-9a-f]{16,64}$').hasMatch(d) ? 'ID-$d' : '';
  }

  /// 이 PC가 계정의 등록 PC인가. 식별값이 없거나(옛 앱) 아직 등록 PC가 없으면 막지 않는다.
  bool pcAllowed(Map m, String pc) => pc.isEmpty || pcsOf(m).isEmpty || pcsOf(m).any((p) => p['id'] == pc);

  /// PC를 계정에 등록한다. 대수를 넘으면 false. moveHere면 오래 안 쓴 PC부터 해제하고 등록한다.
  bool _claimPc(Map m, String pc, String name, {bool moveHere = false, String by = ''}) {
    if (pc.isEmpty) return true;
    final now = clock().toIso8601String();
    final list = (m['pcs'] as List?) ?? (m['pcs'] = <dynamic>[]);
    for (final p in list.cast<Map>()) {
      if (p['id'] == pc) {
        p['last'] = now;
        if (name.isNotEmpty) p['name'] = name;
        return true;
      }
    }
    final max = maxDevicesOf(m);
    if (list.length >= max) {
      if (!moveHere) return false;
      list.sort((a, b) => '${(a as Map)['last'] ?? ''}'.compareTo('${(b as Map)['last'] ?? ''}'));
      while (list.length >= max && list.isNotEmpty) {
        final old = list.removeAt(0) as Map;
        _log(by.isEmpty ? '${m['email']}' : by, T.s('이 PC로 옮기기: {0} 해제', ['${old['name'] ?? old['id']}']));
      }
    }
    list.add({'id': pc, 'name': name, 'first': now, 'last': now});
    return true;
  }

  /// 클라이언트 자가 가입(이용 신청). 차단된 계정은 거부. 이미 허용이면 유지.
  /// [pc]는 설치 PC 식별값. 대수를 넘으면 돌려주는 맵의 'pcLimited'가 true(이 PC는 쓸 수 없음).
  Future<Map<String, dynamic>> enroll(String email, String groupName,
      {String device = '', String ip = '', String location = '', String deviceId = '', String hw = '', String pc = '', bool moveHere = false}) async {
    final e = email.toLowerCase().trim();
    if (e.isEmpty) throw T.s('로그인이 필요합니다');
    // 목록에 아주 긴 글자가 들어가지 않게 자른다.
    if (device.length > 80) device = device.substring(0, 80);
    if (groupName.length > 60) groupName = groupName.substring(0, 60);
    if (location.length > 80) location = location.substring(0, 80);
    // 구글 확인만으로 들어온 신청(그룹 이름 없음)은 기본 그룹에 넣는다. 처음이면 기본 그룹을 만든다.
    if (groupName.trim().isEmpty && googleRequired && memberByEmail(e) == null) {
      groupName = defaultGroupName;
      if (_groupIdByName(groupName) == null) await createGroup(groupName, by: 'system');
    }
    var m = memberByEmail(e);
    if (m != null && m['status'] == 'blocked') {
      // 차단은 가입으로 풀 수 없다.
      m['lastSeen'] = DateTime.now().toIso8601String();
      if (ip.isNotEmpty) m['ip'] = ip;
      await _save();
      return m;
    }
    if (m == null) {
      m = {
        'email': e,
        'groupName': groupName.trim(),
        'groupId': _groupIdByName(groupName) ?? '',
        'device': device,
        'ip': ip,
        'location': location,
        if (hw.isNotEmpty) 'hw': hw,
        'status': 'pending',
        if (deviceId.isNotEmpty) 'deviceId': deviceId,
        'key': randomToken(),
        'created': DateTime.now().toIso8601String(),
        'lastSeen': DateTime.now().toIso8601String(),
      };
      members.add(m);
      _log(e, T.s('그룹 가입 신청: {0} ({1})', [groupName.trim(), ip]));
    } else {
      m['groupName'] = groupName.trim().isEmpty ? m['groupName'] : groupName.trim();
      m['groupId'] = _groupIdByName('${m['groupName']}') ?? (m['groupId'] ?? '');
      if (device.isNotEmpty) m['device'] = device;
      if (ip.isNotEmpty) m['ip'] = ip;
      if (location.isNotEmpty) m['location'] = location;
      if (hw.isNotEmpty) m['hw'] = hw;
      m['key'] ??= randomToken();
      m['lastSeen'] = DateTime.now().toIso8601String();
      // 허용 상태는 그대로 유지, 그 외는 pending.
      if (m['status'] != 'allowed') m['status'] = 'pending';
    }
    final ok = _claimPc(m, pc, device, moveHere: moveHere);
    await _save();
    return Map<String, dynamic>.of(m.cast<String, dynamic>())..['pcLimited'] = !ok;
  }

  Future<void> setMemberAllowed(String email, bool allow, {String by = 'admin'}) async {
    final m = memberByEmail(email);
    if (m == null) return;
    if (m['status'] == 'blocked') return; // 차단은 토글로 못 품(먼저 차단 해제 필요)
    final gid = _groupIdByName('${m['groupName']}') ?? '';
    // 허용은 반드시 실제 그룹 소속으로만(그룹 없는 허용 금지).
    if (allow && !groups.containsKey(gid)) throw T.s('신청한 그룹({0})이 없습니다. 그룹을 먼저 만드세요', [m['groupName']]);
    m['groupId'] = gid;
    m['status'] = allow ? 'allowed' : 'pending';
    if (!allow) _revokeMemberSession(email);
    _log(by, '${allow ? '허용' : '허용취소'}: $email');
    await _save();
    // 허용하는 즉시 접속 계정을 만들어 둔다 → 그 사람이 접속하기 전에도 계정 화면에서 메뉴·권한을 정할 수 있다.
    if (allow) await memberSession(email);
  }

  Future<void> blockAccount(String email, bool block, {String by = 'admin'}) async {
    final m = memberByEmail(email);
    if (m == null) return;
    m['status'] = block ? 'blocked' : 'pending';
    if (block) _revokeMemberSession(email);
    _log(by, '${block ? '계정 차단' : '차단 해제'}: $email');
    await _save();
  }

  Future<void> deleteMember(String email, {String by = 'admin'}) async {
    members.removeWhere((m) => '${(m as Map)['email']}'.toLowerCase() == email.toLowerCase());
    _revokeMemberSession(email, remove: true);
    _log(by, T.s('계정 삭제: {0}', [email]));
    await _save();
  }

  Future<void> start({int port = 31600}) async {
    this.port = port;
    _server = await HttpServer.bind(InternetAddress.anyIPv4, port);
    this.port = _server!.port;
    _startedAt = DateTime.now();
    _server!.listen(_handle, onError: (_) {});
    _responder = DiscoveryResponder('admin', serverId, port)..start();
  }

  Future<void> stop() async {
    _scoutTimer?.cancel();
    _responder?.stop();
    await _server?.close(force: true);
  }

  Future<void> _handle(HttpRequest req) async {
    final res = req.response;
    res.headers
      ..set('x-content-type-options', 'nosniff')
      ..set('x-frame-options', 'DENY')
      ..set('cache-control', 'no-store');
    try {
      final path = req.uri.path;
      final ip = req.connectionInfo?.remoteAddress.address ?? '?';
      if (req.method == 'GET' && (path == '/' || path == '/admin')) {
        res.headers.contentType = ContentType.html;
        res.write(webConsoleHtml);
        return;
      }
      if (req.method == 'GET' && path == '/healthz') {
        // 라이브 상태: 서버가 살아있는지 + 가벼운 운영 지표(비밀 비노출, 로컬/터널용).
        return _json(res, 200, {
          'ok': true,
          'service': 'admin',
          'serverId': serverId,
          'groupGate': groupGate,
          'googleClientId': googleClientId,
          'googleRequired': googleRequired,
          'qwenLatestTag': qwenLatestTag,
          'uptimeSec': _startedAt == null ? 0 : DateTime.now().difference(_startedAt!).inSeconds,
          'accounts': accounts.length,
          'devices': devices.length,
          'pending': pending.length,
          'setUp': isSetUp,
        });
      }
      if (path == '/hello') {
        // 앱이 IP가 바뀐 뒤 서버를 다시 찾을 때 진짜인지 확인 (토큰 없이, 비밀은 노출 안 함)
        final nonce = req.uri.queryParameters['nonce'] ?? '';
        return _json(res, 200, {
          'service': 'admin',
          'serverId': serverId,
          'groupGate': groupGate,
          'googleClientId': googleClientId,
          'googleRequired': googleRequired,
          'qwenLatestTag': qwenLatestTag,
          'proof': Discovery.sign(serverKey, '$nonce:$serverId'),
          // 관리자 PC 신원 증명: 루트가 서명한 인증서 + 이 PC가 개인키로 한 nonce 서명
          'cert': identity?.cert?.toJson(),
          'certProof': identity == null ? null : await identity!.proof(nonce),
        });
      }
      final body = (req.method == 'POST' || req.method == 'PATCH')
          ? (jsonDecode(await utf8.decodeStream(req).timeout(const Duration(seconds: 10))) as Map? ?? {})
          : <String, dynamic>{};
      final auth = req.headers.value('authorization')?.replaceFirst('Bearer ', '');

      // 클라이언트(ROYALBOSS 앱) API
      if (path == '/api/login' && req.method == 'POST') {
        final id = (body['account'] ?? '').toString().toLowerCase();
        final a = accounts[id] as Map?;
        if (a == null || hashPassword('${body['password']}', a['salt'] as String) != a['hash'] || (a['perms'] as Map)['disabled'] == true) {
          return _json(res, 401, {'error': T.s('계정 또는 비밀번호가 틀렸습니다')});
        }
        // 2단계 인증 계정은 코드까지 맞아야 한다.
        if (a['authMethod'] == 'password_totp') {
          final code = '${body['code'] ?? ''}';
          if (code.isEmpty) return _json(res, 401, {'error': T.s('2단계 코드가 필요합니다'), 'needCode': true});
          if (!Totp.verify('${a['totp']}', code)) return _json(res, 401, {'error': T.s('2단계 코드가 틀렸습니다'), 'needCode': true});
        }
        a['lastAuthAt'] = DateTime.now().toIso8601String(); // 재인증 주기 기준 갱신
        _log(id, T.s('앱 로그인 ({0})', [ip]));
        await _save();
        return _json(res, 200, {'token': a['token'], 'perms': a['perms'], 'name': a['name'],
          'serverId': serverId, 'serverKey': serverKey, 'rootKey': rootPub,
          'publicUrl': db['publicUrl'], 'rendezvous': (db['rendezvous'] as Map)['readUrl']});
      }
      // 그룹 가입(구글 로그인 후 이용 신청) — 토큰 이전 단계. idToken으로 구글 이메일 검증.
      // 처음 붙는 클라이언트가 '내 그룹이 있는 서버'를 고르기 위한 확인(로그인 전).
      if (path == '/api/group_exists' && req.method == 'POST') {
        return _json(res, 200, {'exists': _groupIdByName('${body['name'] ?? ''}') != null, 'serverId': serverId});
      }
      if (path == '/api/google_exchange' && req.method == 'POST') {
        try {
          final t = await exchangeGoogleCodeFull('${body['code'] ?? ''}', '${body['codeVerifier'] ?? ''}', '${body['redirectUri'] ?? ''}');
          return _json(res, 200, t);
        } catch (e) {
          return _json(res, 400, {'error': '$e'});
        }
      }
      if (path == '/api/enroll' && req.method == 'POST') {
        final String? email;
        var deviceId = '';
        if (googleRequired) {
          email = await verifyGoogle('${body['idToken'] ?? ''}');
          if (email == null) return _json(res, 401, {'error': T.s('구글 로그인 확인에 실패했습니다')});
        } else {
          deviceId = '${body['deviceId'] ?? ''}'.trim();
          email = deviceMemberId(deviceId, '${body['device'] ?? ''}');
          if (email == null) return _json(res, 400, {'error': T.s('기기 정보가 없어 신청할 수 없습니다')});
          // 한 주소에서 대기 신청을 무한정 쌓지 못하게(새 기기 ID를 계속 만들어 목록을 채우는 것 방지).
          final known = memberByEmail(email) != null;
          if (!known && members.cast<Map>().where((m) => m['status'] == 'pending' && m['ip'] == ip).length >= 5) {
            return _json(res, 429, {'error': T.s('이 주소에서 대기 중인 신청이 너무 많습니다. 관리자가 처리한 뒤 다시 신청하세요')});
          }
          if (_groupIdByName('${body['groupName'] ?? ''}') == null) {
            return _json(res, 404, {'error': T.s('그런 이름의 그룹이 없습니다')}); // 아무 이름으로 목록을 채우지 못하게
          }
        }
        final m = await enroll(email, '${body['groupName'] ?? ''}',
            device: '${body['device'] ?? ''}', ip: ip, location: '${body['location'] ?? ''}', deviceId: deviceId, hw: _hw(body['hw']),
            pc: pcIdOf(body), moveHere: body['moveHere'] == true);
        // 설치 PC 대수를 넘었으면 이 PC에는 접속 토큰을 주지 않는다.
        if (m['pcLimited'] == true) return _json(res, 200, _pcLimitReply(m, email));
        // memberKey: 이후 상태 확인은 구글 재로그인 없이 이 키로 한다(구글 토큰은 1시간이면 만료).
        return _json(res, 200, {'email': email, 'status': m['status'], 'groupId': m['groupId'],
          'allowed': m['status'] == 'allowed', 'groupGate': groupGate, 'memberKey': m['key'],
          'session': await memberSession(email)});
      }
      if (path == '/api/member_status' && req.method == 'POST') {
        final mk = '${body['memberKey'] ?? ''}';
        Map<String, dynamic>? m;
        String email;
        if (mk.isNotEmpty) {
          m = memberByKey(mk);
          // 삭제된 계정의 키: 오류가 아니라 '미가입' 상태로 알려 클라이언트가 스스로 잠그게 한다.
          if (m == null) return _json(res, 200, {'status': 'none', 'allowed': false, 'groupGate': groupGate, 'updateReady': false});
          email = '${m['email']}';
        } else {
          final e = await verifyGoogle('${body['idToken'] ?? ''}');
          if (e == null) return _json(res, 401, {'error': T.s('구글 로그인 확인에 실패했습니다')});
          email = e;
          m = memberByEmail(email);
        }
        // 접속할 때마다 관리자 화면의 IP·PC 이름·하드웨어 코드를 최신으로.
        if (m != null) {
          m['ip'] = ip;
          m['lastSeen'] = DateTime.now().toIso8601String();
          final dev = '${body['device'] ?? ''}'.trim(), hw = _hw(body['hw']);
          final changed = (dev.isNotEmpty && dev != m['device']) || (hw.isNotEmpty && hw != m['hw']);
          if (dev.isNotEmpty) m['device'] = dev.length > 80 ? dev.substring(0, 80) : dev;
          if (hw.isNotEmpty) m['hw'] = hw;
          if (changed) await _save();
        }
        // 등록되지 않은 PC(대수 초과로 해제됐거나 키를 옮겨 온 PC)는 잠근다.
        // 자리가 남아 있으면 이 PC를 등록하고(옛 버전에서 올라온 PC 포함), 넘으면 잠근다.
        if (m != null && m['status'] != 'blocked') {
          final pc = pcIdOf(body);
          final known = pcAllowed(m, pc) && pcsOf(m).isNotEmpty;
          if (!_claimPc(m, pc, '${body['device'] ?? ''}'.trim())) return _json(res, 200, _pcLimitReply(m, email));
          if (!known && pc.isNotEmpty) await _save();
        }
        final myGroup = '${m?['groupId'] ?? ''}';
        final build = (body['build'] as num?)?.toInt() ?? 0;
        // 내 그룹 기준 업데이트 롤아웃 신호(그룹 단위 '업데이트 시작'이면 자기 그룹만 참).
        // 승인 필요 정책은 여기서 우회하지 않는다('업데이트 시작'이 requireApproval을 끈다).
        final up = updateAllowed(target: 'client', build: build, clientGroupId: myGroup);
        return _json(res, 200, {'email': email, 'status': m?['status'] ?? 'none',
          'allowed': m?['status'] == 'allowed', 'groupId': myGroup,
          'groupName': m?['groupName'] ?? '',
          'policyVersion': db['policyVersion'], 'updatePolicy': updatePolicy,
          'updateReady': up.allowed && m?['status'] == 'allowed', 'updateReason': up.reason,
          'groupGate': groupGate, 'session': await memberSession(email),
          if (m?['status'] == 'allowed' && '${body['rulesVersion'] ?? ''}' != '${db['rulesVersion'] ?? ''}') 'rules': rulesPayload,
          'company': m?['status'] == 'allowed' ? companyFor(m) : null});
      }
      if (path.startsWith('/api/')) {
        final a = _accountByToken(auth);
        if (a == null) return _json(res, 401, {'error': T.s('로그인이 필요합니다')});
        // 상위·하위 규칙(로그인한 계정 누구나). 클라이언트는 버전이 바뀌었을 때만 받는다.
        if (path == '/api/rules') return _json(res, 200, rulesPayload);
        if (path == '/api/me') {
          return _json(res, 200, {'perms': a['perms'], 'name': a['name'], 'policyVersion': db['policyVersion'],
            'updatePolicy': updatePolicy, 'reauthDue': reauthDue(a), 'rulesVersion': '${db['rulesVersion'] ?? ''}',
            'publicUrl': db['publicUrl'], 'rendezvous': (db['rendezvous'] as Map)['readUrl']});
        }
        if (path == '/api/heartbeat' && req.method == 'POST') {
          final dev = '${body['device']}';
          devices[dev] = {
            'device': dev, 'account': a['id'], 'platform': body['platform'], 'version': body['version'],
            'current': body['current'], 'running': body['running'], 'cpu': body['cpu'], 'mem': body['mem'],
            'seen': DateTime.now().toIso8601String(), 'ip': ip,
          };
          final build = (body['build'] as num?)?.toInt() ?? 0;
          if (build > maxClientBuild) db['maxClientBuild'] = build;
          if (body['incidents'] is List) recordIncidents('${a['id']}', dev, build, body['incidents'] as List);
          final mine = commands.cast<Map>().where((c) => c['device'] == dev && c['status'] == 'queued').toList();
          for (final c in mine) {
            c['status'] = 'sent';
          }
          await _save();
          if (body['incidents'] is List) await _writePatchQueue();
          return _json(res, 200, {'commands': mine, 'perms': a['perms'], 'policyVersion': db['policyVersion'],
            'updatePolicy': updatePolicy,
            'providerNews': newsSince('${body['newsSince'] ?? ''}'), 'publicUrl': db['publicUrl'],
            'rootKey': rootPub, 'revoked': revoked.toList(),
            'feedback': feedback.cast<Map>().where((f) => f['account'] == a['id']).take(50).toList()});
        }
        if (path == '/api/ack' && req.method == 'POST') {
          final c = commands.cast<Map>().firstWhere((x) => x['id'] == body['id'], orElse: () => {});
          if (c.isNotEmpty) {
            c['status'] = body['ok'] == true ? 'done' : 'failed';
            c['result'] = body['result'];
            await _save();
          }
          return _json(res, 200, {'ok': true});
        }
        if (path == '/api/feedback') {
          if (req.method == 'POST') {
            final t = '${body['text'] ?? ''}'.trim();
            if (t.isEmpty || t.length > 4000) return _json(res, 400, {'error': T.s('내용을 1~4000자로 적어 주세요')});
            return _json(res, 200, await addFeedback(a['id'] as String, '${body['device'] ?? ''}', t));
          }
          return _json(res, 200, {'items': feedback.cast<Map>().where((f) => f['account'] == a['id']).take(200).toList()});
        }
        if (path == '/api/requests' && req.method == 'POST') {
          final r = await addRequest(a['id'] as String, '${body['type']}', '${body['detail']}');
          return _json(res, 200, r);
        }
        if (path.startsWith('/api/requests/')) {
          final id = path.split('/').last;
          final r = requests.cast<Map>().firstWhere((x) => x['id'] == id && x['account'] == a['id'], orElse: () => {});
          return r.isEmpty ? _json(res, 404, {'error': T.s('없음')}) : _json(res, 200, r);
        }
        return _json(res, 404, {'error': T.s('없는 주소')});
      }

      // 관리자 API
      if (path == '/admin/api/recover_send' && req.method == 'POST') {
        if ((_failures[ip] ?? 0) >= 5) return _json(res, 429, {'error': T.s('잠시 후 다시 시도하세요')});
        try {
          return _json(res, 200, {'sentTo': await sendRecoveryCode(ip: ip)});
        } on StateError catch (e) {
          return _json(res, 400, {'error': e.message});
        } catch (e) {
          _log('?', T.s('복구 메일 발송 실패: {0}', [e]));
          return _json(res, 502, {'error': T.s('복구 메일을 보내지 못했습니다. 관리자 PC에서 메일 서버 설정을 확인하세요')});
        }
      }
      if (path == '/admin/api/recover_login' && req.method == 'POST') {
        if ((_failures[ip] ?? 0) >= 5) return _json(res, 429, {'error': T.s('잠시 후 다시 시도하세요')});
        final t = await recoveryLogin('${body['code']}', ip: ip);
        if (t == null) {
          _failures[ip] = (_failures[ip] ?? 0) + 1;
          Timer(const Duration(minutes: 10), () => _failures.remove(ip));
          return _json(res, 401, {'error': T.s('복구 코드가 틀렸거나 시간이 지났습니다')});
        }
        return _json(res, 200, {'token': t, 'mustReset': admin['mustReset'] == true});
      }
      if (path == '/admin/api/login' && req.method == 'POST') {
        if ((_failures[ip] ?? 0) >= 5) return _json(res, 429, {'error': T.s('잠시 후 다시 시도하세요')});
        if (!checkAdmin('${body['password']}', '${body['code']}')) {
          _failures[ip] = (_failures[ip] ?? 0) + 1;
          Timer(const Duration(minutes: 10), () => _failures.remove(ip));
          _log('?', T.s('관리자 로그인 실패 ({0})', [ip]));
          await _save();
          return _json(res, 401, {'error': T.s('비밀번호 또는 2단계 코드가 틀렸습니다')});
        }
        final t = randomToken();
        _adminSessions[t] = clock().add(const Duration(hours: 8));
        _log('admin', T.s('관리자 로그인 ({0})', [ip]));
        await _save();
        return _json(res, 200, {'token': t});
      }
      if (path.startsWith('/admin/api/')) {
        final exp = auth == null ? null : _adminSessions[auth];
        if (exp == null || clock().isAfter(exp)) return _json(res, 401, {'error': T.s('관리자 로그인이 필요합니다')});
        final seg = path.substring('/admin/api/'.length).split('/');
        switch ((req.method, seg.first)) {
          case ('POST', 'reset_admin'):
            try {
              await resetAdmin('${body['password']}', keepSession: auth);
              return _json(res, 200, {'ok': true});
            } on StateError catch (e) {
              return _json(res, 400, {'error': e.message});
            }
          case ('POST', 'command'):
            final c = await queueCommand('${body['device']}', '${body['cmd']}', (body['args'] as Map? ?? {}).cast<String, dynamic>());
            return _json(res, 200, c);
          case ('GET', 'state'):
            return _json(res, 200, {
              'devices': devices.values.toList(),
              'commands': commands.take(100).toList(),
              'accounts': accounts.values.map((a) => {'id': (a as Map)['id'], 'name': a['name'], 'perms': a['perms'], 'created': a['created']}).toList(),
              'requests': requests.take(200).toList(),
              'audit': audit.take(200).toList(),
              'feedback': feedback.take(200).toList(), 'newFeedback': newFeedback,
              'incidents': [for (final i in incidents.take(200).cast<Map>()) {...i, 'state': incidentState(i)}],
              'openIncidents': openIncidents, 'maxClientBuild': maxClientBuild,
              'providerNews': providerNews.take(50).toList(), 'scoutAt': db['scoutAt'], 'publicUrl': db['publicUrl'],
              'updatePolicy': updatePolicy,
              'schedules': schedules.take(100).toList(),
              'groups': groups.values.toList(),
              'members': [for (final m in members.take(500).cast<Map>()) Map.of(m)..remove('key')..remove('deviceId')], // 가입 계정: email·groupName·ip·location·status
              'identity': {
                'adminId': serverId,
                'rootPub': rootPub,
                'fingerprint': keyFingerprint(rootPub),
                'isRoot': identity?.isRoot ?? false,
                'cert': identity?.cert?.toJson(),
                'revoked': revoked.toList(),
              },
            });
          case ('POST', 'accounts'):
            await createAccount('${body['name']}', '${body['password']}');
            return _json(res, 200, {'ok': true});
          case ('POST', 'perm'):
            await setPerm('${body['account']}', '${body['key']}', body['value'] as Object);
            return _json(res, 200, {'ok': true});
          case ('POST', 'frame_menus'):
            await setFrameMenus('${body['account']}', '${body['frame']}', (body['menus'] as List?)?.map((e) => '$e').toList());
            return _json(res, 200, {'ok': true});
          case ('POST', 'pii'):
            await allowPii('${body['account']}', '${body['provider']}', body['allow'] == true);
            return _json(res, 200, {'ok': true});
          case ('POST', 'decide'):
            await decide('${body['id']}', body['approve'] == true);
            return _json(res, 200, {'ok': true});
          case ('POST', 'provider'):
            await decideProvider('${body['id']}', body['approve'] == true);
            return _json(res, 200, {'ok': true});
          case ('POST', 'feedback'):
            await setFeedback('${body['id']}', status: body['status'] as String?, reply: body['reply'] as String?);
            return _json(res, 200, {'ok': true});
          case ('POST', 'incident'):
            await setIncident('${body['sig']}', status: body['status'] as String?, note: body['note'] as String?);
            await _writePatchQueue();
            return _json(res, 200, {'ok': true});
          case ('GET', 'patch_queue'):
            return _json(res, 200, {'maxClientBuild': maxClientBuild, 'items': patchQueue()});
          case ('POST', 'feedback_seen'):
            await markFeedbackSeen();
            return _json(res, 200, {'ok': true});
          case ('POST', 'scout'):
            return _json(res, 200, {'added': await scoutOnce()});
          case ('POST', 'rendezvous'):
            db['rendezvous'] = {'gistId': '${body['gistId'] ?? ''}', 'token': '${body['token'] ?? ''}', 'readUrl': '${body['readUrl'] ?? ''}'};
            _log('admin', T.s('랑데부 위치 설정'));
            await _save();
            return _json(res, 200, {'ok': true});
          case ('POST', 'delete'):
            await deleteAccount('${body['account']}');
            return _json(res, 200, {'ok': true});
          case ('POST', 'issue_cert'):
            final cert = await issueCert('${body['adminId']}', '${body['label']}', '${body['pub']}',
                caps: ((body['caps'] as List?) ?? const ['update', 'command']).map((e) => '$e').toList(),
                days: (body['days'] as num?)?.toInt() ?? 1825);
            return _json(res, 200, {'cert': cert});
          case ('POST', 'revoke'):
            await setRevoked('${body['adminId']}', body['revoke'] != false);
            return _json(res, 200, {'ok': true});
          case ('POST', 'sign_update'):
            return _json(res, 200, {'message': await signVersionFile('${body['path']}')});
          case ('POST', 'update_policy'):
            await setUpdatePolicy(body.cast<String, dynamic>());
            return _json(res, 200, {'updatePolicy': updatePolicy});
          case ('POST', 'start_group_update'): // 그룹 단위 '업데이트 시작'
            await startGroupUpdate('${body['groupId'] ?? ''}',
                minBuild: (body['minBuild'] as num?)?.toInt() ?? 0, target: '${body['target'] ?? 'client'}');
            return _json(res, 200, {'updatePolicy': updatePolicy});
          case ('POST', 'group'): // 그룹 생성
            return _json(res, 200, await createGroup('${body['name']}'));
          case ('POST', 'group_delete'):
            await deleteGroup('${body['id']}');
            return _json(res, 200, {'ok': true});
          case ('POST', 'member_allow'): // 허용/허용취소 토글
            await setMemberAllowed('${body['email']}', body['allow'] == true);
            return _json(res, 200, {'ok': true});
          case ('POST', 'member_block'): // 계정 차단/해제
            await blockAccount('${body['email']}', body['block'] != false);
            return _json(res, 200, {'ok': true});
          case ('POST', 'member_delete'): // 계정 삭제
            await deleteMember('${body['email']}');
            return _json(res, 200, {'ok': true});
        }
        return _json(res, 404, {'error': T.s('없는 주소')});
      }
      return _json(res, 404, {'error': T.s('없는 주소')});
    } catch (e) {
      _json(res, 400, {'error': '$e'});
    } finally {
      await res.close();
    }
  }

  void _json(HttpResponse res, int code, Object body) {
    res.statusCode = code;
    res.headers.contentType = ContentType.json;
    res.write(jsonEncode(body));
  }
}
