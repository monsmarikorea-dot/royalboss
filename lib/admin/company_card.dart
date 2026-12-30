import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/google_loopback.dart';
import '../core/i18n.dart';
import 'admin_server.dart';

/// 회사 저장 위치: 회사 이름 + 회사 구글 드라이브 또는 NAS 공유 폴더 + 적용할 그룹.
/// 회사 계정·NAS 접속 정보는 관리자 서버에만 두고 사용자 PC에는 주지 않는다.
class CompanyCard extends StatefulWidget {
  const CompanyCard(this.s, {super.key, this.openBrowser});
  final AdminServer s;
  final Future<void> Function(Uri url)? openBrowser;
  @override
  State<CompanyCard> createState() => _CompanyCardState();
}

class _CompanyCardState extends State<CompanyCard> {
  AdminServer get s => widget.s;
  late final name = TextEditingController(text: s.companyName);
  late final nas = TextEditingController(text: '${s.company['nasPath'] ?? ''}');
  late String storage = s.companyStorage;
  late Set<String> groups = s.companyGroups.toSet();
  String msg = '';
  bool busy = false;

  Future<void> _save() => s.setCompany(name: name.text, storage: storage, nasPath: nas.text, groups: groups.toList());

  Future<void> _do(Future<void> Function() f, String ok) async {
    setState(() => busy = true);
    try {
      await f();
      msg = ok;
    } on StateError catch (e) {
      msg = e.message;
    } catch (e) {
      msg = '$e';
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _connectDrive() async {
    await _save();
    if (!s.googleConfigured) throw StateError(T.s('구글 로그인(클라이언트 ID)을 먼저 설정하세요'));
    var why = '';
    final r = await googleDesktopLogin(
      clientId: s.googleClientId,
      openBrowser: widget.openBrowser ?? (u) => launchUrl(u, mode: LaunchMode.externalApplication),
      exchange: s.exchangeGoogleCodeFull,
      onError: (w) => why = w,
    );
    final email = r == null ? null : await s.verifyGoogle('${r['idToken']}');
    if (email == null) throw StateError(why.isNotEmpty ? why : T.s('구글 로그인 확인에 실패했습니다'));
    await s.setCompanyDrive(email, '${r!['refreshToken'] ?? ''}');
  }

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    final driveEmail = '${s.company['driveEmail'] ?? ''}';
    final nasOk = '${s.company['nasOkAt'] ?? ''}'.isNotEmpty;
    return Card(
      key: const Key('company.card'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(s.companyReady ? Icons.business : Icons.business_outlined, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(T.s('회사 저장 위치'), style: const TextStyle(fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 4),
          Text(T.s('지정한 그룹 사용자의 공유 자료는 개인 드라이브가 아니라 회사 저장소에 모입니다. 회사 계정·NAS 접속 정보는 이 관리자 서버에만 있고 사용자 PC에는 가지 않습니다.'), style: small),
          const SizedBox(height: 10),
          TextField(key: const Key('company.name'), controller: name, decoration: InputDecoration(labelText: T.s('회사 이름'), isDense: true)),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'none', label: Text(T.s('사용 안 함'))),
              ButtonSegment(value: 'drive', label: Text(T.s('회사 구글 드라이브'))),
              ButtonSegment(value: 'nas', label: Text(T.s('NAS 공유 폴더'))),
            ],
            selected: {storage},
            onSelectionChanged: (v) => setState(() => storage = v.first),
          ),
          const SizedBox(height: 10),
          if (storage == 'drive')
            Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(driveEmail.isEmpty ? T.s('회사 구글 계정이 아직 연결되지 않았습니다') : T.s('연결된 회사 계정: {0}', [driveEmail])),
              OutlinedButton(
                  key: const Key('company.drive'),
                  onPressed: busy ? null : () => _do(_connectDrive, T.s('회사 구글 드라이브를 연결했습니다')),
                  child: Text(driveEmail.isEmpty ? T.s('회사 구글 계정 연결') : T.s('다른 계정으로 바꾸기'))),
            ]),
          if (storage == 'nas') ...[
            TextField(
                key: const Key('company.nas'),
                controller: nas,
                decoration: InputDecoration(labelText: T.s('NAS 공유 폴더 경로 (예: {0})', [r'\\nas\share\ROYALBOSS']), isDense: true)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              OutlinedButton(
                  key: const Key('company.nasTest'),
                  onPressed: busy
                      ? null
                      : () => _do(() async {
                            await _save();
                            await s.testNasPath();
                          }, T.s('이 폴더에 쓸 수 있습니다')),
                  child: Text(T.s('저장하고 쓰기 확인'))),
              Text(nasOk ? T.s('쓰기 확인됨') : T.s('아직 쓰기 확인 전'), style: small),
            ]),
          ],
          const SizedBox(height: 10),
          Text(T.s('회사 저장소를 쓸 그룹'), style: small),
          Wrap(spacing: 6, children: [
            for (final g in s.groups.values.cast<Map>())
              FilterChip(
                label: Text('${g['name']}'),
                selected: groups.contains('${g['id']}'),
                onSelected: (v) => setState(() => v ? groups.add('${g['id']}') : groups.remove('${g['id']}')),
              ),
            if (s.groups.isEmpty) Text(T.s('그룹을 먼저 만드세요'), style: small),
          ]),
          const SizedBox(height: 10),
          FilledButton(key: const Key('company.save'), onPressed: busy ? null : () => _do(_save, T.s('저장했습니다')), child: Text(T.s('저장'))),
          if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(msg, key: const Key('company.msg'), style: small)),
        ]),
      ),
    );
  }
}
