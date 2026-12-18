import '../core/models.dart';
import '../core/router.dart';
import 'admin_server.dart';

/// 관리 프로그램의 AI 비서. 말로 계정·권한·승인·원격 명령을 처리한다.
/// 계정·비밀번호가 들어간 명령은 이 PC 안에서만 처리하고 AI(외부)로 보내지 않는다.
class AdminAssistant {
  AdminAssistant(this.server, this.router);
  final AdminServer server;
  final LlmRouter router;
  final List<ChatMessage> history = [];

  static const help = '이렇게 말하면 됩니다.\n'
      '· 계정 만들어 홍길동 비밀번호 abcd1234\n'
      '· 홍길동 개인정보 groq 허용 / 차단\n'
      '· 홍길동 프로젝트 실행 자동 허용 / 매번 승인\n'
      '· 홍길동 업데이트 자동 / 관리자 시작 · 홍길동 정지 / 다시 켜기 · 홍길동 계정 삭제\n'
      '· 승인 대기 보여줘 · 1번 승인 · 2번 거절 · 모두 승인\n'
      '· 새 업체 리서치 · 새 업체 보여줘 · 새 업체 모두 승인\n'
      '· 기기 목록 · PC이름 작업 중지 / 잠금 / 잠금 해제 / 업데이트 시작 / 재시작\n'
      '· 개선 요청 보여줘 · 주소 알려줘 · 로그 보여줘';

  Future<String> handle(String text) async {
    final t = text.trim();
    final low = t.toLowerCase();
    try {
      final local = await _local(t, low);
      if (local != null) return local;
    } catch (e) {
      return '처리하지 못했습니다: $e';
    }
    // 명령이 아니면 AI에게 (관리 도움말을 맥락으로). 개인정보는 라우터가 자동으로 가림.
    history.add(ChatMessage('user', t));
    final r = await router.chat([
      ChatMessage('system', '너는 ROYALBOSS 관리 프로그램의 비서다. 관리자가 쓸 수 있는 명령은 다음과 같다. 필요하면 정확한 명령 문장을 알려줘.\n$help'),
      ...history.length > 20 ? history.sublist(history.length - 20) : history,
    ]);
    history.add(ChatMessage('assistant', r.text, via: r.provider.name));
    return '${r.text}\n\n(${r.provider.name})';
  }

  String? _accountIn(String low) {
    for (final a in server.accounts.values) {
      final m = a as Map;
      if (low.contains('${m['id']}') || low.contains('${m['name']}'.toLowerCase())) return '${m['id']}';
    }
    return null;
  }

  Future<String?> _local(String t, String low) async {
    if (low == '도움말' || low == 'help') return help;

    // 계정 만들기
    final mk = RegExp(r'계정\s*(?:만들어|생성|추가)\S*\s+(\S+)\s+(?:비밀번호|비번|pw)\s*(\S+)').firstMatch(t) ??
        RegExp(r'(\S+)\s*계정\s*(?:만들어|생성|추가)\S*\s*(?:비밀번호|비번|pw)\s*(\S+)').firstMatch(t);
    if (mk != null) {
      await server.createAccount(mk.group(1)!, mk.group(2)!, by: 'admin(AI)');
      return '${mk.group(1)} 계정을 만들었습니다. 기본 권한: 개인정보 차단, 프로젝트 실행은 매번 승인, 앱 업데이트는 관리자 시작.';
    }

    // 승인 대기
    final pend = server.pending;
    if (low.contains('승인 대기') || low.contains('대기 목록')) {
      if (pend.isEmpty) return '승인 대기 중인 요청이 없습니다.';
      return [for (final (i, r) in pend.indexed) '${i + 1}. ${_type(r['type'])} · ${r['account']} · ${r['detail']}'].join('\n');
    }
    final num = RegExp(r'(\d+)\s*번\s*(승인|허가|거절|거부|업데이트 시작)').firstMatch(t);
    if (num != null) {
      final i = int.parse(num.group(1)!) - 1;
      if (i < 0 || i >= pend.length) return '${i + 1}번 요청이 없습니다.';
      final ok = !num.group(2)!.contains('거');
      await server.decide('${pend[i]['id']}', ok, by: 'admin(AI)');
      return '${i + 1}번 ${_type(pend[i]['type'])} 요청을 ${ok ? '승인' : '거절'}했습니다.';
    }
    if (low.contains('모두 승인') && !low.contains('업체')) {
      for (final r in pend) {
        await server.decide('${r['id']}', true, by: 'admin(AI)');
      }
      return '${pend.length}건을 모두 승인했습니다.';
    }

    // 새 업체
    if (low.contains('업체') || low.contains('공급')) {
      if (low.contains('리서치') || low.contains('찾아') || low.contains('검색')) {
        final n = await server.scoutOnce();
        return n == 0 ? '새로 발견된 업체가 없습니다.' : '새 업체 $n곳을 찾았습니다. "새 업체 보여줘"로 확인하고 승인하세요.';
      }
      final waiting = server.providerNews.cast<Map>().where((n) => n['status'] == 'pending').toList();
      if (low.contains('모두 승인')) {
        for (final n in waiting) {
          await server.decideProvider('${n['id']}', true, by: 'admin(AI)');
        }
        return '${waiting.length}곳을 승인했습니다. 앱의 "키 미등록" 탭에 알림이 뜹니다.';
      }
      if (low.contains('보여') || low.contains('목록')) {
        if (waiting.isEmpty) return '승인을 기다리는 새 업체가 없습니다.';
        return [for (final n in waiting) '· ${n['name']} (${n['id']}) ${n['keyUrl']}'].join('\n');
      }
      for (final n in waiting) {
        if (low.contains('${n['id']}') || low.contains('${n['name']}'.toLowerCase())) {
          final ok = !low.contains('거절');
          await server.decideProvider('${n['id']}', ok, by: 'admin(AI)');
          return '${n['name']}을(를) ${ok ? '승인' : '거절'}했습니다.';
        }
      }
    }

    // 기기 원격 명령
    if (low.contains('기기 목록') || low == '기기') {
      if (server.devices.isEmpty) return '연결된 기기가 없습니다.';
      return [
        for (final d in server.devices.values.cast<Map>())
          '· ${d['device']} (${d['account']}) ${d['platform']} v${d['version']} · 마지막 ${('${d['seen']}').substring(5, 16).replaceAll('T', ' ')} · 작업 ${d['running']}'
      ].join('\n');
    }
    const cmds = {'작업 중지': 'stop_jobs', '중지': 'stop_jobs', '잠금 해제': 'unlock', '잠금': 'lock', '업데이트 시작': 'start_update', '재시작': 'restart_app', '동기화': 'sync'};
    for (final d in server.devices.keys) {
      if (low.contains(d.toLowerCase())) {
        for (final e in cmds.entries) {
          if (low.contains(e.key)) {
            await server.queueCommand(d, e.value, {}, by: 'admin(AI)');
            return '$d에 "${AdminServer.commandNames[e.value]}" 명령을 보냈습니다 (다음 연락 때 실행, 최대 90초).';
          }
        }
      }
    }

    // 계정 권한
    final acc = _accountIn(low);
    if (acc != null) {
      if (low.contains('삭제')) {
        await server.deleteAccount(acc, by: 'admin(AI)');
        return '$acc 계정을 삭제했습니다.';
      }
      if (low.contains('개인정보')) {
        final pm = RegExp(r'개인정보\s+(\S+)\s*(허용|차단|해제)').firstMatch(t);
        if (pm == null) return '어느 업체인지 알려 주세요. 예) $acc 개인정보 groq 허용';
        final allow = pm.group(2) == '허용';
        await server.allowPii(acc, pm.group(1)!.toLowerCase(), allow, by: 'admin(AI)');
        return '$acc: ${pm.group(1)}에 개인정보 ${allow ? '허용' : '차단'}.';
      }
      if (low.contains('프로젝트')) {
        final auto = low.contains('자동') || low.contains('허용');
        await server.setPerm(acc, 'runProjects', auto, by: 'admin(AI)');
        return '$acc: 프로젝트 실행 ${auto ? '자동 허용' : '매번 승인'}.';
      }
      if (low.contains('업데이트')) {
        final auto = low.contains('자동');
        await server.setPerm(acc, 'appUpdate', auto, by: 'admin(AI)');
        return '$acc: 앱 업데이트 ${auto ? '자동' : '관리자가 시작'}.';
      }
      if (low.contains('정지') || low.contains('막아')) {
        await server.setPerm(acc, 'disabled', true, by: 'admin(AI)');
        return '$acc 계정을 정지했습니다.';
      }
      if (low.contains('다시 켜') || low.contains('풀어')) {
        await server.setPerm(acc, 'disabled', false, by: 'admin(AI)');
        return '$acc 계정을 다시 켰습니다.';
      }
    }

    if (low.contains('개선 요청') || low.contains('기능 요청')) {
      final items = server.feedback.cast<Map>().take(15).toList();
      if (items.isEmpty) return '개선 요청이 없습니다.';
      await server.markFeedbackSeen();
      return items.map((f) => '· [${AdminServer.feedbackStatus[f['status']]}] ${f['account']}: ${f['text']}').join('\n');
    }
    if (low.contains('주소')) return '공개 주소: ${server.db['publicUrl'] ?? '(터널 꺼짐)'}\n이 PC: http://localhost:${server.port}';
    if (low.contains('로그')) return server.audit.take(15).map((a) => '${'${(a as Map)['at']}'.substring(5, 16).replaceAll('T', ' ')} ${a['who']} · ${a['what']}').join('\n');
    return null;
  }

  static String _type(Object? t) => switch ('$t') { 'pii' => '개인정보 허용', 'project_run' => '프로젝트 실행', 'app_update' => '앱 업데이트', _ => '$t' };
}
