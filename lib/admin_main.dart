import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'admin/frame_menus_card.dart';
import 'admin/admin_ai.dart';
import 'admin/admin_server.dart';
import 'admin/client_logs_page.dart';
import 'admin/groups_page.dart';
import 'admin/system_care.dart';
import 'admin/tunnel.dart';
import 'app/app_state.dart';
import 'ui/shell.dart';
import 'core/catalog.dart';
import 'core/errors.dart';
import 'core/i18n.dart';
import 'core/router.dart';
import 'core/settings.dart';
import 'core/themes.dart';
import 'core/google_loopback.dart';
import 'admin/recovery_card.dart';
import 'admin/rules_page.dart';
import 'admin/source_mode_card.dart';
import 'core/updates.dart' show appIsAdmin, Updates;

/// ROYALBOSS Admin: 계정·권한·승인·원격 제어·새 업체 승인 + AI 비서.
/// 빌드: flutter build windows -t lib/admin_main.dart
Future<void> main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    // 업데이트 직후 새 버전이 거듭 죽으면 이전 버전으로 자동 롤백, 아니면 옛 파일 정리
    if (Updates.startGuard()) {
      await Process.start(Platform.resolvedExecutable, [], mode: ProcessStartMode.detached);
      exit(0);
    }
    appIsAdmin = true; // 이 빌드는 서버/관리자툴 → 업데이트 시 admin 아티팩트를 받는다.
    FlutterError.onError = (d) => ErrorLog.add(d.exception, d.stack);
    PlatformDispatcher.instance.onError = (e, st) {
      ErrorLog.add(e, st);
      return true;
    };
    await ErrorLog.init();
    final settings = await Settings.load();
    final dir = await getApplicationSupportDirectory();
    final server = AdminServer(File('${dir.path}${Platform.pathSeparator}royalboss_admin.json'));
    await server.load();
    try {
      await server.start();
    } catch (e) {
      ErrorLog.add('관리 서버 시작 실패 (이미 실행 중일 수 있음): $e');
    }
    server.startScout();
    final catalog = Catalog(settings);
    await catalog.load();
    // 관리자 앱은 클라이언트 기능을 전부 포함하는 '상위집합'이다. 클라이언트 전체 앱 상태를
    // 만들어 관리자 메뉴 옆 'ROYALBOSS 앱' 탭으로 넣는다(관리자는 같은 화면으로 업데이트 성공을
    // 바로 확인). 관리 서버가 이미 허브이므로 여기서 app.start()는 하지 않는다.
    final clientApp = await AppState.create();
    final ctl = AdminController(server, settings, AdminAssistant(server, LlmRouter(catalog, settings)), clientApp);
    ctl.startCare();
    runApp(AdminApp(ctl));
    Timer(const Duration(seconds: 20), Updates.markHealthy); // 20초 버티면 정상: 롤백 대기 해제
    if (server.isSetUp) unawaited(ctl.startTunnel());
  }, (e, st) => ErrorLog.add(e, st));
}

class AdminController extends ChangeNotifier {
  AdminController(this.server, this.settings, this.ai, this.app) {
    server.changes.listen((_) => notifyListeners());
    tunnel = Tunnel(localPort: server.port, onUrl: (u) async {
      await server.setPublicUrl(u);
      notifyListeners();
    });
  }
  final AdminServer server;
  final Settings settings;
  final AdminAssistant ai;
  final AppState app; // 관리자 앱에 포함된 클라이언트 전체 기능
  late final Tunnel tunnel;
  final SystemCare care = SystemCare();

  /// 시스템 안정화 설정을 저장소에서 읽고 감시 시작 (10초마다)
  void startCare() {
    care
      ..balanceEnabled = settings.getString('care.balance') != 'off'
      ..autoClean = settings.getString('care.autoClean') != 'off'
      ..cpuHighPercent = int.tryParse(settings.getString('care.cpuHigh') ?? '') ?? 85
      ..memHighPercent = int.tryParse(settings.getString('care.memHigh') ?? '') ?? 85
      ..procCpuPercent = int.tryParse(settings.getString('care.procCpu') ?? '') ?? 25;
    final extra = (settings.getString('care.exclude') ?? '').split(',').map((e) => e.trim().toLowerCase()).where((e) => e.isNotEmpty);
    care.exclude = {...SystemCare.protectedNames, ...extra};
    care.start();
    Timer.periodic(const Duration(seconds: 10), (_) => notifyListeners());
  }
  final List<(bool, String)> chat = [];

  Future<void> startTunnel() async {
    await tunnel.start(token: settings.getString('tunnelToken') ?? '', fixedUrl: settings.getString('tunnelUrl') ?? '');
    notifyListeners();
  }

  void refresh() => notifyListeners();
}

class AdminApp extends StatelessWidget {
  const AdminApp(this.c, {super.key});
  final AdminController c;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([c, c.settings]),
        builder: (context, _) => MaterialApp(
          title: 'ROYALBOSS Admin',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(c.settings.theme, c.settings.fontScale),
          locale: const Locale('ko'),
          supportedLocales: T.supported,
          localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          home: c.server.isSetUp ? AdminHome(c) : SetupPage(c),
        ),
      );
}

/// 처음 실행: 구글 계정으로 로그인하면 그 계정이 관리자가 된다(OTP 없음).
/// 계정을 잃어버렸을 때를 위해 복구 메일(8자리 코드)을 함께 등록한다.
/// 구글 클라이언트가 아직 없으면 그 자리에서 넣거나, 비밀번호로 임시 시작할 수 있다.
class SetupPage extends StatefulWidget {
  const SetupPage(this.c, {super.key, this.openBrowser});
  final AdminController c;
  /// 테스트에서 브라우저 대신 쓰는 함수.
  final Future<void> Function(Uri url)? openBrowser;
  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  final pw = TextEditingController();
  final pw2 = TextEditingController();
  final rmail = TextEditingController();
  final cid = TextEditingController();
  final csec = TextEditingController();
  bool usePassword = false;
  bool busy = false;
  String msg = '';

  AdminServer get s => widget.c.server;

  Future<void> _finish() async {
    try {
      await s.setRecovery(email: rmail.text);
    } on StateError catch (_) {}
    unawaited(widget.c.startTunnel());
    widget.c.refresh();
  }

  Future<void> _google() async {
    if (!rmail.text.contains('@')) return setState(() => msg = T.s('복구 메일 주소를 넣어 주세요'));
    if (cid.text.trim().isNotEmpty) await s.setGoogleOAuth(cid.text, csec.text, by: 'admin(PC)');
    if (!s.googleConfigured) return setState(() => msg = T.s('구글 클라이언트 ID를 먼저 넣어 주세요'));
    setState(() {
      busy = true;
      msg = T.s('브라우저에서 구글 계정을 고르세요…');
    });
    var why = '';
    final r = await googleDesktopLogin(
      clientId: s.googleClientId,
      openBrowser: widget.openBrowser ?? (u) => launchUrl(u, mode: LaunchMode.externalApplication),
      exchange: s.exchangeGoogleCodeFull,
      onError: (w) => why = w,
    );
    final email = r == null ? null : await s.verifyGoogle('${r['idToken']}');
    if (email == null) {
      if (mounted) setState(() {
        busy = false;
        msg = why.isNotEmpty ? why : T.s('구글 로그인 확인에 실패했습니다');
      });
      return;
    }
    try {
      await s.setupAdminGoogle(email);
      if ('${r!['refreshToken'] ?? ''}'.isNotEmpty) await s.setAdminDriveToken('${r['refreshToken']}');
      await _finish();
    } on StateError catch (e) {
      if (mounted) setState(() => msg = e.message);
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _password() async {
    if (!rmail.text.contains('@')) return setState(() => msg = T.s('복구 메일 주소를 넣어 주세요'));
    if (pw.text.length < 12) return setState(() => msg = T.s('12자 이상으로 정해 주세요'));
    if (pw.text != pw2.text) return setState(() => msg = T.s('두 비밀번호가 다릅니다'));
    await s.setupAdmin(pw.text);
    await _finish();
  }

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(24), children: [
            Text(T.s('ROYALBOSS Admin 처음 설정'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(T.s('구글 계정으로 로그인하면 그 계정이 이 관리자 서버의 관리자가 됩니다. 관리자 구글 계정에는 2단계 인증을 꼭 켜 두세요.'), style: small),
            const SizedBox(height: 16),
            TextField(
                key: const Key('setup.recoveryEmail'),
                controller: rmail,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: T.s('복구 메일 주소'), helperText: T.s('관리자 계정을 잃어버렸을 때 8자리 코드를 받을 메일입니다'), helperMaxLines: 2)),
            const SizedBox(height: 12),
            if (!s.googleConfigured) ...[
              Text(T.s('이 설치 파일에는 구글 로그인 정보가 들어 있지 않습니다. 구글 클라우드 콘솔에서 만든 "데스크톱 앱" 클라이언트를 넣어 주세요.'), style: small),
              const SizedBox(height: 6),
              TextField(key: const Key('setup.clientId'), controller: cid, decoration: InputDecoration(labelText: T.s('클라이언트 ID'), isDense: true)),
              const SizedBox(height: 6),
              TextField(key: const Key('setup.clientSecret'), controller: csec, obscureText: true, decoration: InputDecoration(labelText: T.s('클라이언트 보안 비밀'), isDense: true)),
              const SizedBox(height: 10),
            ],
            FilledButton.icon(
              key: const Key('setup.google'),
              onPressed: busy ? null : _google,
              icon: const Icon(Icons.login),
              label: Text(T.s('구글 계정으로 시작')),
            ),
            const SizedBox(height: 8),
            TextButton(
              key: const Key('setup.usePassword'),
              onPressed: () => setState(() => usePassword = !usePassword),
              child: Text(T.s('구글 로그인 준비 전: 비밀번호로 임시 시작')),
            ),
            if (usePassword) ...[
              TextField(key: const Key('setup.pw'), controller: pw, obscureText: true, decoration: InputDecoration(labelText: T.s('관리자 비밀번호 (12자 이상)'))),
              const SizedBox(height: 8),
              TextField(key: const Key('setup.pw2'), controller: pw2, obscureText: true, decoration: InputDecoration(labelText: T.s('비밀번호 확인'))),
              const SizedBox(height: 8),
              OutlinedButton(key: const Key('setup.pwStart'), onPressed: busy ? null : _password, child: Text(T.s('비밀번호로 시작'))),
              Text(T.s('나중에 관리자 툴의 그룹 화면에서 구글 로그인을 켜면 구글 계정으로 바꿀 수 있습니다.'), style: small),
            ],
            if (busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
            if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(msg, key: const Key('setup.msg'), style: const TextStyle(color: Colors.redAccent))),
          ]),
        ),
      ),
    );
  }
}

class AdminHome extends StatefulWidget {
  const AdminHome(this.c, {super.key});
  final AdminController c;
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int tab = 0;
  AdminController get c => widget.c;
  AdminServer get s => c.server;

  @override
  Widget build(BuildContext context) {
    final pendingN = s.pending.length + s.providerNews.cast<Map>().where((n) => n['status'] == 'pending').length;
    final dests = [
      (Icons.chat_bubble_outline, T.s('ROYALBOSS 앱'), 0),
      (Icons.dashboard_outlined, T.s('대시보드'), pendingN),
      (Icons.lightbulb_outline, T.s('개선 요청'), s.newFeedback),
      (Icons.bug_report_outlined, T.s('클라이언트 로그'), s.openIncidents),
      (Icons.monitor_heart_outlined, T.s('시스템'), 0),
      (Icons.groups_outlined, T.s('그룹'), s.members.cast<Map>().where((m) => m['status'] == 'pending').length),
      (Icons.people_outline, T.s('계정'), 0),
      (Icons.rule_folder_outlined, T.s('규칙'), 0),
      (Icons.smart_toy_outlined, T.s('AI 비서'), 0),
      (Icons.public, T.s('접속'), 0),
      (Icons.receipt_long_outlined, T.s('로그'), 0),
    ];
    // 맨 앞 탭 = 클라이언트 앱 전체(관리자는 클라 기능을 똑같이 쓰고, 같은 화면으로 업데이트 확인).
    final pages = [Shell(c.app), _dashboard(), _feedback(), ClientLogsPage(s), _system(), GroupsPage(s), _accounts(), RulesPage(s), AdminChat(c), _access(), _log()];
    final wide = MediaQuery.of(context).size.width >= 600;
    Widget icon((IconData, String, int) d) => d.$3 == 0 ? Icon(d.$1) : Badge(label: Text('${d.$3}'), child: Icon(d.$1));
    return Scaffold(
      appBar: AppBar(title: const Text('ROYALBOSS Admin', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1))),
      body: wide
          ? Row(children: [
              NavigationRail(
                selectedIndex: tab,
                labelType: NavigationRailLabelType.all,
                onDestinationSelected: _go,
                destinations: [for (final d in dests) NavigationRailDestination(icon: icon(d), label: Text(d.$2))],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: pages[tab]),
            ])
          : pages[tab],
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: _go,
              destinations: [for (final d in dests) NavigationDestination(icon: icon(d), label: d.$2)],
            ),
    );
  }

  void _go(int i) {
    setState(() => tab = i);
    if (i == 2) s.markFeedbackSeen(); // 개선 요청 메뉴를 열면 알림 배지가 사라짐
  }

  Widget _feedback() {
    final items = s.feedback.cast<Map>();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(T.s('기능 개선 요청 ({0})', [items.length]), style: Theme.of(context).textTheme.titleMedium),
      if (items.isEmpty) Padding(padding: EdgeInsets.all(16), child: Text(T.s('아직 요청이 없습니다'))),
      for (final f in items)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                if (f['status'] == 'new') const Padding(padding: EdgeInsets.only(right: 6), child: Badge(smallSize: 8)),
                Expanded(child: Text('${f['account']} · ${f['device']} · ${'${f['created']}'.substring(0, 16).replaceAll('T', ' ')}', style: Theme.of(context).textTheme.bodySmall)),
                Text(T.s(AdminServer.feedbackStatus['${f['status']}'] ?? '')),
              ]),
              const SizedBox(height: 4),
              SelectableText('${f['text']}'),
              if ('${f['reply']}'.isNotEmpty) Text(T.s('답변: {0}', [f['reply']]), style: Theme.of(context).textTheme.bodySmall),
              Wrap(spacing: 6, children: [
                for (final e in AdminServer.feedbackStatus.entries.where((e) => e.key != 'new'))
                  ChoiceChip(label: Text(T.s(e.value)), selected: f['status'] == e.key, onSelected: (_) => s.setFeedback('${f['id']}', status: e.key)),
                TextButton(
                  onPressed: () async {
                    final t = await _ask(T.s('답변 (요청한 사람 앱에 보입니다)'));
                    if (t != null) await s.setFeedback('${f['id']}', reply: t);
                  },
                  child: Text(T.s('답변')),
                ),
              ]),
            ]),
          ),
        ),
    ]);
  }

  Widget _system() {
    final k = c.care;
    final th = Theme.of(context);
    if (!k.supported) return Center(child: Text(T.s('시스템 안정화는 윈도우에서 동작합니다')));
    Widget gauge(String label, double v, String sub) => Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: th.textTheme.bodySmall),
                Text('${v.round()}%', style: th.textTheme.headlineSmall),
                LinearProgressIndicator(value: v / 100, minHeight: 6, borderRadius: BorderRadius.circular(3), color: v >= 85 ? Colors.redAccent : null),
                Text(sub, style: th.textTheme.bodySmall),
              ]),
            ),
          ),
        );
    Future<void> save(String key, String v) async {
      await c.settings.setString(key, v);
      c.care.stop();
      c.startCare();
      setState(() {});
    }

    Widget num(String label, String key, int v) => SizedBox(
          width: 150,
          child: TextFormField(
            initialValue: '$v',
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: label, isDense: true, suffixText: '%'),
            onFieldSubmitted: (x) => save(key, '${(int.tryParse(x) ?? v).clamp(10, 99)}'),
          ),
        );
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        gauge('CPU', k.cpu, T.s('낮춘 프로그램 {0}개', [k.lowered.length])),
        gauge(T.s('메모리'), k.mem, '${(k.totalGb - k.freeGb).toStringAsFixed(1)} / ${k.totalGb.toStringAsFixed(1)} GB'),
      ]),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        FilledButton.icon(icon: const Icon(Icons.cleaning_services_outlined), label: Text(T.s('지금 메모리 정리')), onPressed: () => _toast(k.cleanMemory())),
        OutlinedButton.icon(icon: const Icon(Icons.restore), label: Text(T.s('낮춘 우선순위 모두 되돌리기')), onPressed: () => setState(k.restoreAll)),
      ]),
      h(T.s('자동 안정화')),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(T.s('CPU 균형 (ProBalance 방식)')),
        subtitle: Text(T.s('CPU가 30초 이상 높으면, 보고 있지 않은 프로그램 중 많이 쓰는 것의 우선순위를 잠시 낮추고 진정되면 되돌립니다')),
        value: k.balanceEnabled,
        onChanged: (v) => save('care.balance', v ? 'on' : 'off'),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(T.s('메모리 자동 정리')),
        subtitle: Text(T.s('사용률이 기준을 넘으면 작업 집합을 비웁니다 (최소 {0}분 간격)', [k.cleanMinMinutes])),
        value: k.autoClean,
        onChanged: (v) => save('care.autoClean', v ? 'on' : 'off'),
      ),
      Wrap(spacing: 12, runSpacing: 8, children: [
        num(T.s('CPU 높음 기준'), 'care.cpuHigh', k.cpuHighPercent),
        num(T.s('프로그램 CPU 기준'), 'care.procCpu', k.procCpuPercent),
        num(T.s('메모리 정리 기준'), 'care.memHigh', k.memHighPercent),
      ]),
      const SizedBox(height: 8),
      TextFormField(
        initialValue: c.settings.getString('care.exclude') ?? '',
        decoration: InputDecoration(labelText: T.s('건드리지 않을 프로그램 (쉼표로, 예: obs64, game)'), isDense: true),
        onFieldSubmitted: (v) => save('care.exclude', v),
      ),
      const SizedBox(height: 6),
      Text(T.s('윈도우 보호 프로그램(Defender 등)·시스템 프로그램·다른 사용자 프로그램은 건드리지 않습니다. 관리자 권한·레지스트리·서비스 변경 없음, 프로그램 강제 종료 없음.'),
          style: th.textTheme.bodySmall),
      h(T.s('많이 쓰는 프로그램')),
      for (final p in k.top.take(12))
        ListTile(
          dense: true,
          leading: Icon(k.lowered.containsKey(p.pid) ? Icons.south : Icons.memory, size: 18),
          title: Text(p.name),
          trailing: Text('CPU ${p.cpu.toStringAsFixed(1)}% · ${p.memMb.round()}MB'),
        ),
      h(T.s('안정화 기록')),
      for (final l in k.log.take(30)) Text(l, style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5)),
    ]);
  }

  Widget h(String t) => Padding(padding: const EdgeInsets.fromLTRB(0, 16, 0, 8), child: Text(t, style: Theme.of(context).textTheme.titleSmall));

  Widget _dashboard() {
    final news = s.providerNews.cast<Map>().where((n) => n['status'] == 'pending').toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      h(T.s('승인 대기 ({0})', [s.pending.length])),
      if (s.pending.isEmpty) Text(T.s('대기 중인 요청이 없습니다')),
      for (final r in s.pending)
        Card(
          child: ListTile(
            title: Text('${switch ('${r['type']}') { 'pii' => T.s('개인정보 허용'), 'project_run' => T.s('프로젝트 실행'), 'app_update' => T.s('앱 업데이트'), _ => r['type'] }} · ${r['account']}'),
            subtitle: Text('${r['detail']}'),
            trailing: Wrap(spacing: 6, children: [
              FilledButton(onPressed: () => s.decide('${r['id']}', true), child: Text(r['type'] == 'app_update' ? T.s('업데이트 시작') : T.s('승인'))),
              OutlinedButton(onPressed: () => s.decide('${r['id']}', false), child: Text(T.s('거절'))),
            ]),
          ),
        ),
      h(T.s('새 API 업체 (정기 리서치 · 승인해야 앱에 알림)')),
      Row(children: [
        Expanded(child: Text(T.s('마지막 리서치: {0}', ['${s.db['scoutAt'] ?? T.s('아직 없음')}'.replaceAll('T', ' ').split('.').first]))),
        TextButton(onPressed: () async => _toast(T.s('새 업체 {0}곳', [await s.scoutOnce()])), child: Text(T.s('지금 리서치'))),
      ]),
      for (final n in news)
        Card(
          child: ListTile(
            title: Text('${n['name']}'),
            subtitle: Text(T.s('{0}\n키 발급: {1}', [n['baseUrl'], n['keyUrl']])),
            isThreeLine: true,
            trailing: Wrap(spacing: 6, children: [
              FilledButton(onPressed: () => s.decideProvider('${n['id']}', true), child: Text(T.s('승인'))),
              OutlinedButton(onPressed: () => s.decideProvider('${n['id']}', false), child: Text(T.s('거절'))),
            ]),
          ),
        ),
      h(T.s('기기 ({0})', [s.devices.length])),
      for (final d in s.devices.values.cast<Map>()) _device(d),
    ]);
  }

  Widget _device(Map d) {
    final seen = DateTime.tryParse('${d['seen']}');
    final online = seen != null && DateTime.now().difference(seen).inSeconds < 180;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.circle, size: 10, color: online ? const Color(0xFF3DDC84) : Colors.grey),
            const SizedBox(width: 8),
            Expanded(child: Text('${d['device']} · ${d['account']} · ${d['platform']} v${d['version']}')),
            Text(online ? T.s('온라인') : T.s('오프라인')),
          ]),
          Text(T.s('지금 AI: {0} · 작업 {1}개 · IP {2}', [d['current'] ?? '-', d['running'] ?? 0, d['ip']]), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final e in AdminServer.commandNames.entries.where((e) => e.key != 'set' && e.key != 'message'))
              OutlinedButton(
                onPressed: () async {
                  if (['stop_jobs', 'restart_app', 'lock'].contains(e.key) && !await _confirm(T.s('{0} 명령을 보낼까요?', [T.s(e.value)]))) return;
                  await s.queueCommand('${d['device']}', e.key, {});
                  _toast(T.s('보냈습니다 (최대 90초 안에 실행)'));
                },
                child: Text(T.s(e.value)),
              ),
            OutlinedButton(
              onPressed: () async {
                final t = await _ask(T.s('보낼 알림'));
                if (t != null && t.isNotEmpty) await s.queueCommand('${d['device']}', 'message', {'text': t});
              },
              child: Text(T.s('알림 보내기')),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _accounts() {
    final name = TextEditingController(), pw = TextEditingController();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        Expanded(child: TextField(controller: name, decoration: InputDecoration(labelText: T.s('새 계정 이름'), isDense: true))),
        const SizedBox(width: 8),
        Expanded(child: TextField(controller: pw, obscureText: true, decoration: InputDecoration(labelText: T.s('비밀번호'), isDense: true))),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: () async {
            try {
              await s.createAccount(name.text, pw.text);
              _toast(T.s('만들었습니다'));
            } catch (e) {
              _toast('$e');
            }
          },
          child: Text(T.s('계정 만들기')),
        ),
      ]),
      const SizedBox(height: 12),
      for (final a in s.accounts.values.cast<Map>()) _account(a),
    ]);
  }

  Widget _account(Map a) {
    final p = (a['perms'] as Map);
    final id = '${a['id']}';
    final pii = (p['piiProviders'] as List).cast<String>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('${a['name']}', style: Theme.of(context).textTheme.titleMedium)),
            TextButton(onPressed: () => s.setPerm(id, 'disabled', p['disabled'] != true), child: Text(p['disabled'] == true ? T.s('다시 켜기') : T.s('정지'))),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                if (await _confirm(T.s('{0} 계정을 삭제할까요?', [id]))) await s.deleteAccount(id);
              },
            ),
          ]),
          SwitchListTile(contentPadding: EdgeInsets.zero, dense: true, title: Text(T.s('프로젝트 실행 자동 허용 (끄면 매번 승인)')), value: p['runProjects'] == true, onChanged: (v) => s.setPerm(id, 'runProjects', v)),
          SwitchListTile(contentPadding: EdgeInsets.zero, dense: true, title: Text(T.s('앱 업데이트 자동 (끄면 관리자가 "업데이트 시작")')), value: p['appUpdate'] == true, onChanged: (v) => s.setPerm(id, 'appUpdate', v)),
          FrameMenusCard(s, id),
          Text(T.s('개인정보 허용 API: {0}', [pii.isEmpty ? T.s('없음 (Claude Code·Gemini CLI·Codex CLI만)') : ''])),
          Wrap(spacing: 6, children: [
            for (final x in pii) InputChip(label: Text(x), onDeleted: () => s.allowPii(id, x, false)),
            ActionChip(
              avatar: const Icon(Icons.add, size: 16),
              label: Text(T.s('업체 허용')),
              onPressed: () async {
                final x = await _ask(T.s('개인정보를 허용할 업체 id (예: claude, chatgpt, gemini)'));
                if (x != null && x.trim().isNotEmpty) {
                  try {
                    await s.allowPii(id, x.trim().toLowerCase(), true);
                  } on StateError catch (e) {
                    _toast(e.message);
                  }
                }
              },
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _access() {
    final pub = '${s.db['publicUrl'] ?? ''}';
    final rv = (s.db['rendezvous'] as Map).cast<String, dynamic>();
    final gist = TextEditingController(text: '${rv['gistId']}'), tok = TextEditingController(), read = TextEditingController(text: '${rv['readUrl']}');
    final tt = TextEditingController(text: c.settings.getString('tunnelToken') ?? ''), tu = TextEditingController(text: c.settings.getString('tunnelUrl') ?? '');
    Widget copy(String label, String v) => ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          subtitle: SelectableText(v.isEmpty ? '-' : v),
          trailing: IconButton(icon: const Icon(Icons.copy), onPressed: () => Clipboard.setData(ClipboardData(text: v))),
        );
    return ListView(padding: const EdgeInsets.all(16), children: [
      RecoveryCard(s),
      SourceModeCard(s),
      const SizedBox(height: 12),
      Text(T.s('터널: {0}', [c.tunnel.state])),
      copy(T.s('어디서든 접속 (공개 주소)'), pub),
      copy(T.s('이 PC에서'), 'http://localhost:${s.port}'),
      Text(T.s('앱은 IP가 바뀌어도 ① 같은 와이파이 자동 탐색 ② 최근 주소 ③ 아래 랑데부 위치 순서로 이 관리 서버를 다시 찾습니다. 가짜 서버는 서버 ID·서명으로 걸러냅니다.')),
      h(T.s('고정 주소 (선택 · Cloudflare 이름 있는 터널)')),
      TextField(controller: tt, obscureText: true, decoration: InputDecoration(labelText: T.s('터널 토큰'), isDense: true)),
      const SizedBox(height: 6),
      TextField(controller: tu, decoration: InputDecoration(labelText: T.s('고정 주소 (예: https://admin.mydomain.com)'), isDense: true)),
      const SizedBox(height: 6),
      FilledButton.tonal(
        onPressed: () async {
          await c.settings.setString('tunnelToken', tt.text.trim());
          await c.settings.setString('tunnelUrl', tu.text.trim());
          c.tunnel.stop();
          await c.startTunnel();
        },
        child: Text(T.s('저장 후 터널 다시 시작')),
      ),
      h(T.s('랑데부 위치 (선택 · 빠른 터널 주소가 바뀔 때 앱에 알려줌)')),
      TextField(controller: gist, decoration: const InputDecoration(labelText: 'GitHub Gist ID', isDense: true)),
      const SizedBox(height: 6),
      TextField(controller: tok, obscureText: true, decoration: InputDecoration(labelText: T.s('Gist 수정 토큰 (gist 권한만)'), isDense: true)),
      const SizedBox(height: 6),
      TextField(controller: read, decoration: InputDecoration(labelText: T.s('앱이 읽을 주소 (Gist raw URL)'), isDense: true)),
      const SizedBox(height: 6),
      FilledButton.tonal(
        onPressed: () async {
          s.db['rendezvous'] = {'gistId': gist.text.trim(), 'token': tok.text.trim().isEmpty ? rv['token'] : tok.text.trim(), 'readUrl': read.text.trim()};
          final u = '${s.db['publicUrl']}';
          s.db['publicUrl'] = '';
          await s.setPublicUrl(u); // 바로 한 번 올림
          _toast(T.s('저장했습니다'));
        },
        child: Text(T.s('저장')),
      ),
    ]);
  }

  Widget _log() => ListView(padding: const EdgeInsets.all(16), children: [
        for (final a in s.audit.take(300).cast<Map>())
          Text('${'${a['at']}'.substring(0, 19).replaceAll('T', ' ')} · ${a['who']} · ${a['what']}', style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5)),
      ]);

  void _toast(String m) {
    if (!mounted) return; // 닫힌 화면에는 알림을 띄우지 않는다
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<bool> _confirm(String q) async =>
      await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(content: Text(q), actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(T.s('취소'))),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(T.s('확인'))),
        ]),
      ) ??
      false;

  Future<String?> _ask(String q) {
    final t = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(title: Text(q), content: TextField(controller: t, autofocus: true), actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: Text(T.s('취소'))),
        FilledButton(onPressed: () => Navigator.pop(d, t.text), child: Text(T.s('확인'))),
      ]),
    );
  }
}

class AdminChat extends StatefulWidget {
  const AdminChat(this.c, {super.key});
  final AdminController c;
  @override
  State<AdminChat> createState() => _AdminChatState();
}

class _AdminChatState extends State<AdminChat> {
  final input = TextEditingController();
  bool busy = false;

  Future<void> send() async {
    final t = input.text.trim();
    if (t.isEmpty || busy) return;
    input.clear();
    // 비밀번호가 담긴 문장은 화면 기록에서 가린다
    setState(() {
      widget.c.chat.add((true, t.replaceAllMapped(RegExp(r'(비밀번호|비번|pw)\s*\S+'), (m) => '${m.group(1)} ••••')));
      busy = true;
    });
    String r;
    try {
      r = await widget.c.ai.handle(t);
    } catch (e) {
      r = T.s('AI에 연결하지 못했습니다: {0}', [ErrorLog.redact('$e')]);
    }
    setState(() {
      widget.c.chat.add((false, r));
      busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final chat = widget.c.chat;
    return Column(children: [
      Expanded(
        child: chat.isEmpty
            ? Center(child: Text(AdminAssistant.help, style: TextStyle(color: th.hintColor)))
            : ListView(padding: const EdgeInsets.all(16), children: [
                for (final (me, m) in chat)
                  Align(
                    alignment: me ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(10),
                      constraints: const BoxConstraints(maxWidth: 680),
                      decoration: BoxDecoration(color: me ? th.colorScheme.primary.withValues(alpha: 0.14) : th.cardTheme.color, borderRadius: BorderRadius.circular(8)),
                      child: SelectableText(m),
                    ),
                  ),
                if (busy) const Padding(padding: EdgeInsets.all(8), child: LinearProgressIndicator()),
              ]),
      ),
      Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Expanded(child: TextField(controller: input, onSubmitted: (_) => send(), decoration: InputDecoration(hintText: T.s('예) 계정 만들어 홍길동 비밀번호 …, 승인 대기 보여줘'), isDense: true))),
          const SizedBox(width: 8),
          IconButton.filled(onPressed: send, icon: const Icon(Icons.arrow_upward)),
        ]),
      ),
    ]);
  }
}
