import 'package:material_ui/material_ui.dart';

import 'admin_server.dart';
import 'company_card.dart';
import 'frame_menus_card.dart';
import '../core/i18n.dart';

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

  // 저장이 끝나기 전에 화면을 닫았으면 알림을 띄우지 않는다(닫힌 화면을 건드리면 오류).
  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<String?> _askText(String title, String initial) {
    final t = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(title),
        content: TextField(controller: t, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(T.s('취소'))),
          FilledButton(onPressed: () => Navigator.pop(d, t.text), child: Text(T.s('확인'))),
        ],
      ),
    );
  }

  Future<void> _googleDialog() async {
    final id = TextEditingController(text: s.googleClientId), secret = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(T.s('구글 로그인 설정')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: id,
              decoration: InputDecoration(labelText: T.s('클라이언트 ID')),
            ),
            TextField(
              controller: secret,
              obscureText: true,
              decoration: InputDecoration(labelText: T.s('클라이언트 보안 비밀'), helperText: T.s('비워 두면 기존 값을 유지합니다')),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(T.s('취소'))),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(T.s('저장'))),
        ],
      ),
    );
    if (ok == true) await _try(() => s.setGoogleOAuth(id.text, secret.text), T.s('저장했습니다'));
  }

  Future<bool> _confirm(String q) async =>
      await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          content: Text(q),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(T.s('취소'))),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(T.s('확인'))),
          ],
        ),
      ) ??
      false;

  static String _where(Map m) {
    final loc = '${m['location'] ?? ''}';
    if (loc.isNotEmpty) return loc;
    final ip = '${m['ip'] ?? ''}';
    if (ip.isEmpty) return '-';
    final local =
        ip.startsWith('127.') || ip.startsWith('10.') || ip.startsWith('192.168.') || RegExp(r'^172\.(1[6-9]|2\d|3[01])\.').hasMatch(ip) || ip == '::1';
    return local ? T.s('내부망') : T.s('외부');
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
      ..sort(
        (a, b) => '${a['status']}'.compareTo('${b['status']}') != 0
            ? (a['status'] == 'pending' ? -1 : (b['status'] == 'pending' ? 1 : '${a['status']}'.compareTo('${b['status']}')))
            : '${a['email']}'.compareTo('${b['email']}'),
      );
    final up = s.updatePolicy;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: Icon(s.googleConfigured ? Icons.verified_user_outlined : Icons.devices_other_outlined),
            title: Text(s.googleConfigured ? T.s('구글 로그인 사용 중') : T.s('구글 로그인 없이 운영 중')),
            subtitle: Text(
              s.googleConfigured
                  ? T.s('클라이언트 ID: {0}', [s.googleClientId])
                  : T.s('지금은 클라이언트가 그룹 이름만으로 신청합니다. 신청자를 구글이 확인해 주지 않으므로 기기 이름과 IP를 보고 허용하세요. 구글 로그인은 나중에 여기서 켤 수 있습니다.'),
            ),
            trailing: OutlinedButton(onPressed: _googleDialog, child: Text(s.googleConfigured ? T.s('변경') : T.s('설정'))),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.auto_awesome),
            title: Text(T.s('Qwen 새 버전 알림')),
            subtitle: Text(
              s.qwenLatestTag.isEmpty ? T.s('알릴 새 모델 태그가 없습니다. 태그를 넣으면 클라이언트에 "새 버전" 알림이 뜹니다(받을지는 각자 선택).') : T.s('알리는 태그: {0}', [s.qwenLatestTag]),
            ),
            trailing: OutlinedButton(
              onPressed: () async {
                final t = await _askText(T.s('Qwen 최신 모델 태그 (예: qwen3)'), s.qwenLatestTag);
                if (t != null) await _try(() => s.setQwenLatestTag(t), T.s('저장했습니다'));
              },
              child: Text(T.s('태그 입력')),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(T.s('그룹 ({0})', [groups.length]), style: th.textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: gname,
                decoration: InputDecoration(labelText: T.s('새 그룹 이름'), isDense: true),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => _try(() async {
                await s.createGroup(gname.text);
                gname.clear();
              }, T.s('그룹을 만들었습니다')),
              child: Text(T.s('그룹 만들기')),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final g in groups)
          Card(
            child: ListTile(
              leading: const Icon(Icons.groups_outlined),
              title: Text('${g['name']}'),
              subtitle: Text(
                T.s('허용 {0}명', [members.where((m) => m['groupId'] == g['id'] && m['status'] == 'allowed').length]) +
                    T.s(' · 대기 {0}명', [members.where((m) => m['groupId'] == g['id'] && m['status'] == 'pending').length]) +
                    (up['enabled'] == true && up['groupId'] == g['id'] ? T.s(' · 업데이트 배포 중') : ''),
              ),
              trailing: Wrap(
                spacing: 4,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.system_update_alt, size: 18),
                    label: Text(T.s('업데이트 시작')),
                    onPressed: () async {
                      if (!await _confirm(T.s('"{0}" 그룹의 클라이언트에 업데이트를 배포할까요?', [g['name']]))) return;
                      await _try(() => s.startGroupUpdate('${g['id']}'), T.s('"{0}" 그룹 업데이트를 시작했습니다', [g['name']]));
                    },
                  ),
                  IconButton(
                    tooltip: T.s('그룹 삭제'),
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      if (!await _confirm(T.s('"{0}" 그룹을 삭제할까요? 소속 계정은 대기 상태로 돌아갑니다.', [g['name']]))) return;
                      await _try(() => s.deleteGroup('${g['id']}'), T.s('삭제했습니다'));
                    },
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        Text(T.s('신청 계정 ({0})', [members.length]), style: th.textTheme.titleMedium),
        if (members.isEmpty) Padding(padding: EdgeInsets.only(top: 8), child: Text(T.s('아직 이용 신청한 계정이 없습니다.'))),
        for (final m in members) _member(m),
        const SizedBox(height: 16),
        CompanyCard(s),
        Card(
          child: ListTile(
            key: const Key('gp.pcDefault'),
            leading: const Icon(Icons.computer_outlined),
            title: Text(T.s('계정당 기본 설치 PC 대수: {0}대', [s.defaultMaxDevices])),
            subtitle: Text(T.s('구글 계정 하나로 쓸 수 있는 PC 수입니다. 사람마다 다르게 하려면 아래 계정에서 바꾸세요.')),
            trailing: Wrap(children: [
              IconButton(icon: const Icon(Icons.remove), onPressed: s.defaultMaxDevices <= 1 ? null : () => _try(() => s.setDefaultMaxDevices(s.defaultMaxDevices - 1), T.s('저장했습니다'))),
              IconButton(icon: const Icon(Icons.add), onPressed: () => _try(() => s.setDefaultMaxDevices(s.defaultMaxDevices + 1), T.s('저장했습니다'))),
            ]),
          ),
        ),

      ],
    );
  }

  Widget _member(Map m) {
    final th = Theme.of(context);
    final email = '${m['email']}';
    final st = '${m['status']}';
    final blocked = st == 'blocked';
    final (label, color) = switch (st) {
      'allowed' => (T.s('허용'), const Color(0xFF3DDC84)),
      'blocked' => (T.s('차단'), th.colorScheme.error),
      _ => (T.s('대기'), th.colorScheme.tertiary),
    };
    final noGroup = !s.groups.containsKey('${m['groupId']}');
    final accId = AdminServer.memberAccountId(email);
    return Card(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Row(
              children: [
                Flexible(child: Text(email, overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(5)),
                  child: Text(
                    label,
                    style: th.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            subtitle: Text(
              T.s('그룹: {0}{1} · IP {2} · 위치 {3}', [m['groupName'], noGroup ? T.s(' (없는 그룹)') : '', m['ip'] ?? '-', _where(m)]) +
                  '\n${T.s('PC 이름 {0} · 하드웨어 코드 {1}', ['${m['device'] ?? ''}'.isEmpty ? '-' : m['device'], '${m['hw'] ?? ''}'.isEmpty ? '-' : m['hw']])}',
            ),
            isThreeLine: true,
            trailing: Wrap(
              spacing: 0,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Tooltip(
                  message: blocked ? T.s('차단 중에는 허용할 수 없습니다') : (noGroup ? T.s('신청한 그룹이 없습니다') : T.s('허용 켜기/끄기')),
                  child: Switch(
                    value: st == 'allowed',
                    onChanged: blocked || noGroup ? null : (v) => _try(() => s.setMemberAllowed(email, v), v ? T.s('허용했습니다') : T.s('허용을 껐습니다')),
                  ),
                ),
                IconButton(
                  tooltip: blocked ? T.s('차단 해제') : T.s('계정 차단'),
                  icon: Icon(blocked ? Icons.lock_open : Icons.block),
                  onPressed: () => _try(() => s.blockAccount(email, !blocked), blocked ? T.s('차단을 풀었습니다') : T.s('차단했습니다')),
                ),
                IconButton(
                  tooltip: T.s('계정 삭제'),
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    if (!await _confirm(T.s('{0} 계정을 목록에서 삭제할까요?', [email]))) return;
                    await _try(() => s.deleteMember(email), T.s('삭제했습니다'));
                  },
                ),
              ],
            ),
          ),
          // 설치 PC: 쓰는 PC 목록과 대수(구글 계정 기준). 해제하면 그 PC는 다음 확인 때 잠긴다.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(T.s('설치 PC {0}/{1}대', [s.pcsOf(m).length, s.maxDevicesOf(m)]), key: Key('gp.pcs.$email')),
              IconButton(
                  tooltip: T.s('대수 줄이기'),
                  icon: const Icon(Icons.remove, size: 18),
                  onPressed: s.maxDevicesOf(m) <= 1 ? null : () => _try(() => s.setMemberMaxDevices(email, s.maxDevicesOf(m) - 1), T.s('저장했습니다'))),
              IconButton(
                  key: Key('gp.pcAdd.$email'),
                  tooltip: T.s('대수 늘리기'),
                  icon: const Icon(Icons.add, size: 18),
                  onPressed: () => _try(() => s.setMemberMaxDevices(email, s.maxDevicesOf(m) + 1), T.s('저장했습니다'))),
              for (final p in s.pcsOf(m))
                InputChip(
                  label: Text('${p['name'] ?? ''}'.isEmpty ? '${p['id']}' : '${p['name']}'),
                  tooltip: T.s('마지막 사용 {0}', ['${p['last'] ?? '-'}']),
                  onDeleted: () => _try(() => s.releasePc(email, '${p['id']}'), T.s('이 PC를 해제했습니다')),
                ),
            ]),
          ),
          // 허용된 사람은 여기서 바로 프레임별 메뉴를 정한다(계정 화면과 같은 설정).
          if (m['status'] == 'allowed' && s.accounts.containsKey(accId))
            Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 4), child: FrameMenusCard(s, accId)),
        ],
      ),
    );
  }
}
