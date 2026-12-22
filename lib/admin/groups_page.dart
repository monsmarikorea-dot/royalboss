import 'package:material_ui/material_ui.dart';

import 'admin_server.dart';

/// 관리자 툴 · 그룹 화면: 그룹 생성/삭제, 이용 신청한 구글 계정 목록(IP·위치),
/// 계정별 허용 켜기/끄기 · 차단 · 삭제, 그룹 단위 업데이트 시작.
class GroupsPage extends StatefulWidget {
  const GroupsPage(this.server, {super.key});
  final AdminServer server;
  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  AdminServer get s => widget.server;
  final gname = TextEditingController();

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<String?> _askText(String title, String initial) {
    final t = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(title: Text(title), content: TextField(controller: t, autofocus: true), actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: const Text('취소')),
        FilledButton(onPressed: () => Navigator.pop(d, t.text), child: const Text('확인')),
      ]),
    );
  }

  Future<void> _googleDialog() async {
    final id = TextEditingController(text: s.googleClientId), secret = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('구글 로그인 설정'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: id, decoration: const InputDecoration(labelText: '클라이언트 ID')),
          TextField(
              controller: secret,
              obscureText: true,
              decoration: const InputDecoration(labelText: '클라이언트 보안 비밀', helperText: '비워 두면 기존 값을 유지합니다')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('취소')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('저장')),
        ],
      ),
    );
    if (ok == true) await _try(() => s.setGoogleOAuth(id.text, secret.text), '저장했습니다');
  }

  Future<bool> _confirm(String q) async =>
      await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(content: Text(q), actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('취소')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('확인')),
        ]),
      ) ??
      false;

  static String _where(Map m) {
    final loc = '${m['location'] ?? ''}';
    if (loc.isNotEmpty) return loc;
    final ip = '${m['ip'] ?? ''}';
    if (ip.isEmpty) return '-';
    final local = ip.startsWith('127.') || ip.startsWith('10.') || ip.startsWith('192.168.') ||
        RegExp(r'^172\.(1[6-9]|2\d|3[01])\.').hasMatch(ip) || ip == '::1';
    return local ? '내부망' : '외부';
  }

  Future<void> _try(Future<void> Function() f, String ok) async {
    try {
      await f();
      _toast(ok);
    } catch (e) {
      _toast('$e');
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final groups = s.groups.values.cast<Map>().toList();
    final members = s.members.cast<Map>().toList()
      ..sort((a, b) => '${a['status']}'.compareTo('${b['status']}') != 0
          ? (a['status'] == 'pending' ? -1 : (b['status'] == 'pending' ? 1 : '${a['status']}'.compareTo('${b['status']}')))
          : '${a['email']}'.compareTo('${b['email']}'));
    final up = s.updatePolicy;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(
        color: s.googleConfigured ? null : th.colorScheme.error.withValues(alpha: 0.10),
        child: ListTile(
          leading: Icon(s.googleConfigured ? Icons.verified_user_outlined : Icons.warning_amber_outlined),
          title: Text(s.googleConfigured ? '구글 로그인 사용 중' : '구글 로그인 설정이 필요합니다'),
          subtitle: Text(s.googleConfigured
              ? '클라이언트 ID: ${s.googleClientId}'
              : '설정 전에는 클라이언트가 구글로 로그인·신청할 수 없습니다. Google Cloud에서 발급한 OAuth 클라이언트 ID(데스크톱 앱)를 넣어 주세요.'),
          trailing: OutlinedButton(onPressed: _googleDialog, child: Text(s.googleConfigured ? '변경' : '설정')),
        ),
      ),
      Card(
        child: ListTile(
          leading: const Icon(Icons.auto_awesome),
          title: const Text('Qwen 새 버전 알림'),
          subtitle: Text(s.qwenLatestTag.isEmpty
              ? '알릴 새 모델 태그가 없습니다. 태그를 넣으면 클라이언트에 "새 버전" 알림이 뜹니다(받을지는 각자 선택).'
              : '알리는 태그: ${s.qwenLatestTag}'),
          trailing: OutlinedButton(
            onPressed: () async {
              final t = await _askText('Qwen 최신 모델 태그 (예: qwen3)', s.qwenLatestTag);
              if (t != null) await _try(() => s.setQwenLatestTag(t), '저장했습니다');
            },
            child: const Text('태그 입력'),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text('그룹 (${groups.length})', style: th.textTheme.titleMedium),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: TextField(controller: gname, decoration: const InputDecoration(labelText: '새 그룹 이름', isDense: true))),
        const SizedBox(width: 8),
        FilledButton(
            onPressed: () => _try(() async {
                  await s.createGroup(gname.text);
                  gname.clear();
                }, '그룹을 만들었습니다'),
            child: const Text('그룹 만들기')),
      ]),
      const SizedBox(height: 8),
      for (final g in groups)
        Card(
          child: ListTile(
            leading: const Icon(Icons.groups_outlined),
            title: Text('${g['name']}'),
            subtitle: Text('허용 ${members.where((m) => m['groupId'] == g['id'] && m['status'] == 'allowed').length}명'
                ' · 대기 ${members.where((m) => m['groupId'] == g['id'] && m['status'] == 'pending').length}명'
                '${up['enabled'] == true && up['groupId'] == g['id'] ? ' · 업데이트 배포 중' : ''}'),
            trailing: Wrap(spacing: 4, children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.system_update_alt, size: 18),
                label: const Text('업데이트 시작'),
                onPressed: () async {
                  if (!await _confirm('"${g['name']}" 그룹의 클라이언트에 업데이트를 배포할까요?')) return;
                  await _try(() => s.startGroupUpdate('${g['id']}'), '"${g['name']}" 그룹 업데이트를 시작했습니다');
                },
              ),
              IconButton(
                tooltip: '그룹 삭제',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  if (!await _confirm('"${g['name']}" 그룹을 삭제할까요? 소속 계정은 대기 상태로 돌아갑니다.')) return;
                  await _try(() => s.deleteGroup('${g['id']}'), '삭제했습니다');
                },
              ),
            ]),
          ),
        ),
      const SizedBox(height: 16),
      Text('구글 계정 (${members.length})', style: th.textTheme.titleMedium),
      if (members.isEmpty)
        const Padding(padding: EdgeInsets.only(top: 8), child: Text('아직 이용 신청한 계정이 없습니다.')),
      for (final m in members) _member(m),
    ]);
  }

  Widget _member(Map m) {
    final th = Theme.of(context);
    final email = '${m['email']}';
    final st = '${m['status']}';
    final blocked = st == 'blocked';
    final (label, color) = switch (st) {
      'allowed' => ('허용', const Color(0xFF3DDC84)),
      'blocked' => ('차단', th.colorScheme.error),
      _ => ('대기', th.colorScheme.tertiary),
    };
    final noGroup = !s.groups.containsKey('${m['groupId']}');
    return Card(
      child: ListTile(
        title: Row(children: [
          Flexible(child: Text(email, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(5)),
            child: Text(label, style: th.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
          ),
        ]),
        subtitle: Text('그룹: ${m['groupName']}${noGroup ? ' (없는 그룹)' : ''} · IP ${m['ip'] ?? '-'} · 위치 ${_where(m)}'
            '${'${m['device'] ?? ''}'.isEmpty ? '' : ' · ${m['device']}'}'),
        trailing: Wrap(spacing: 0, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Tooltip(
            message: blocked ? '차단 중에는 허용할 수 없습니다' : (noGroup ? '신청한 그룹이 없습니다' : '허용 켜기/끄기'),
            child: Switch(
              value: st == 'allowed',
              onChanged: blocked || noGroup ? null : (v) => _try(() => s.setMemberAllowed(email, v), v ? '허용했습니다' : '허용을 껐습니다'),
            ),
          ),
          IconButton(
            tooltip: blocked ? '차단 해제' : '계정 차단',
            icon: Icon(blocked ? Icons.lock_open : Icons.block),
            onPressed: () => _try(() => s.blockAccount(email, !blocked), blocked ? '차단을 풀었습니다' : '차단했습니다'),
          ),
          IconButton(
            tooltip: '계정 삭제',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              if (!await _confirm('$email 계정을 목록에서 삭제할까요?')) return;
              await _try(() => s.deleteMember(email), '삭제했습니다');
            },
          ),
        ]),
      ),
    );
  }
}
