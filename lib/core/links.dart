import 'dart:convert';

import 'package:http/http.dart' as http;

import 'catalog.dart';
import 'models.dart';

/// 키 발급 링크는 누를 때만 확인한다 (평소 부하 0).
/// 깨져 있으면 ① 최신 공개 목록에서 새 주소 ② 업체 홈페이지 ③ 검색 순서로 찾아 연결한다.
class LinkResolver {
  LinkResolver(this.catalog);
  final Catalog catalog;
  final http.Client _c = http.Client();

  Future<bool> alive(String url) async {
    if (url.isEmpty) return false;
    try {
      var r = await _c.head(Uri.parse(url)).timeout(const Duration(seconds: 8));
      if (r.statusCode == 405 || r.statusCode == 403) {
        r = await _c.get(Uri.parse(url)).timeout(const Duration(seconds: 8));
      }
      // 로그인 페이지로 돌려보내는 401/403도 "살아 있음"으로 본다.
      return r.statusCode < 400 || r.statusCode == 401 || r.statusCode == 403;
    } catch (_) {
      return false;
    }
  }

  Future<String> resolve(Provider p) async {
    if (await alive(p.keyUrl)) return p.keyUrl;
    // ① 최신 목록에서 같은 업체의 새 주소
    try {
      final r = await _c.get(Uri.parse(Catalog.sourceUrl)).timeout(const Duration(seconds: 20));
      if (r.statusCode == 200) {
        final fresh = Catalog.parse(utf8.decode(r.bodyBytes));
        for (final f in fresh) {
          if (f.id == p.id && f.keyUrl.isNotEmpty && f.keyUrl != p.keyUrl && await alive(f.keyUrl)) {
            p.keyUrl = f.keyUrl;
            return f.keyUrl;
          }
        }
      }
    } catch (_) {}
    // ② 업체 홈페이지
    final host = Uri.tryParse(p.keyUrl.isNotEmpty ? p.keyUrl : p.baseUrl)?.host ?? '';
    final parts = host.split('.');
    if (parts.length >= 2) {
      final home = 'https://${parts.sublist(parts.length - 2).join('.')}';
      if (await alive(home)) return home;
    }
    // ③ 검색
    return 'https://duckduckgo.com/?q=${Uri.encodeComponent('${p.name} API key')}';
  }
}
