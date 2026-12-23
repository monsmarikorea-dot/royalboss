/// 계정별·프레임별 클라이언트 메뉴 열기(관리자 툴에서 정한다).
///
/// 권한 `perms['frameMenus']` = {프레임: [열린 메뉴 id…]}. 프레임 키가 없으면 그 프레임은 전부 열림(예전 계정 호환).
/// 채팅과 설정은 항상 열려 있다(잠그면 앱을 쓸 수도, 다시 연결할 수도 없다).
class FrameMenus {
  /// 큰 프레임. 'auto' = 프레임을 고르지 않은 상태(예전 자동 라우팅) — 빼 두면 그쪽으로 우회할 수 있어 같이 다룬다.
  static const frames = ['claude', 'gemini', 'openai', 'free', 'auto'];

  /// 관리자가 열고 닫을 수 있는 메뉴(클라이언트 화면 id).
  static const menus = ['projects', 'freeai', 'keys', 'usage', 'feedback'];

  /// 항상 열려 있는 메뉴.
  static const always = ['chat', 'settings'];

  static String frameKey(String frameMain) => frames.contains(frameMain) ? frameMain : 'auto';

  /// 저장·전송용으로 다듬는다: 모르는 프레임·메뉴는 버리고, 순서를 고정한다.
  static Map<String, List<String>> clean(Object? raw) {
    final out = <String, List<String>>{};
    if (raw is! Map) return out;
    for (final f in frames) {
      final v = raw[f];
      if (v is List) out[f] = [for (final m in menus) if (v.contains(m)) m];
    }
    return out;
  }

  /// [frameMain] 프레임에서 [menu]가 열려 있는가.
  static bool open(Object? raw, String frameMain, String menu) {
    if (always.contains(menu)) return true;
    if (raw is! Map) return true;
    final v = raw[frameKey(frameMain)];
    if (v is! List) return true;
    return v.contains(menu);
  }
}
