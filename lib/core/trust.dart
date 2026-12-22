import 'dart:convert';

import 'package:crypto/crypto.dart' as c;
import 'package:cryptography/cryptography.dart';
import 'i18n.dart';

/// 관리자 PC 신원 검증 (안티-스푸핑).
///
/// 관리자 PC는 여러 대일 수 있다. 클라이언트(ROYALBOSS 앱)는 "인증된" 관리자
/// PC에게서만 업데이트·명령을 받아야 하고, 가짜 관리자 PC로 유도되면 안 된다.
///
/// 구조:
///  - 조직 "루트" 키쌍(Ed25519)을 한 번 만든다. 루트 **공개키**를 클라이언트에
///    핀닝(심어 둠)한다 = 신뢰 기준점(trust anchor). 루트 개인키는 루트 CA PC에만.
///  - 관리자 PC마다 자기 키쌍이 있고, 루트가 서명한 **관리자 인증서**(adminId·
///    공개키·유효기간·권한)를 받는다.
///  - 클라이언트는 (1) 인증서를 루트 공개키로 검증하고 (2) 랜덤값(nonce)에 대한
///    서명으로 그 PC가 인증서의 개인키를 실제로 가졌는지 확인한다. 둘 다 통과해야
///    신뢰한다. 가짜 PC는 서명을 못 만들어 바로 걸러진다.
///  - 업데이트 매니페스트·민감 승인도 관리자 키로 서명되고, 클라이언트가 검증한다.
///  - 탈취된 PC는 루트 서명 폐기목록(CRL, adminId 집합)으로 무효화한다.
final _ed = Ed25519();

String _b64(List<int> b) => base64Url.encode(b);
List<int> _unb64(String s) => base64Url.decode(base64Url.normalize(s.trim()));

/// 키쌍 하나 (개인키 시드 + 공개키, base64url). 개인키 시드가 비면 공개키만 보관.
class KeyBox {
  KeyBox(this.seed, this.pub);
  final String seed; // 32바이트 시드 (없으면 '')
  final String pub; // 32바이트 공개키
  bool get canSign => seed.isNotEmpty;

  Map<String, dynamic> toJson() => {'seed': seed, 'pub': pub};
  static KeyBox fromJson(Map j) => KeyBox('${j['seed'] ?? ''}', '${j['pub'] ?? ''}');
  KeyBox get publicOnly => KeyBox('', pub);

  static Future<KeyBox> generate() async {
    final kp = await _ed.newKeyPair();
    final seed = await kp.extractPrivateKeyBytes();
    final pub = await kp.extractPublicKey();
    return KeyBox(_b64(seed), _b64(pub.bytes));
  }

  Future<SimpleKeyPair> _kp() async => SimpleKeyPairData(_unb64(seed),
      publicKey: SimplePublicKey(_unb64(pub), type: KeyPairType.ed25519), type: KeyPairType.ed25519);

  Future<String> sign(List<int> msg) async {
    final s = await _ed.sign(msg, keyPair: await _kp());
    return _b64(s.bytes);
  }
}

/// 사람이 눈으로 대조할 수 있는 짧은 지문 (공개키 SHA-256 앞부분).
String keyFingerprint(String pubB64) {
  if (pubB64.isEmpty) return '-';
  final h = c.sha256.convert(_unb64(pubB64)).bytes;
  final hex = h.take(8).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return RegExp(r'.{4}').allMatches(hex).map((m) => m.group(0)).join(' ').toUpperCase();
}

/// 관리자 인증서: 루트 키가 서명한 "이 관리자 PC는 진짜다" 증명서.
class AdminCert {
  AdminCert({
    required this.adminId,
    required this.label,
    required this.pub,
    required this.notBefore,
    required this.notAfter,
    this.caps = const [],
    this.sig = '',
  });

  final String adminId; // 관리자 PC 식별자
  final String label; // 사람이 읽는 이름
  final String pub; // 이 PC의 공개키 (base64url)
  final int notBefore; // 유효 시작 (epoch ms)
  final int notAfter; // 유효 끝 (epoch ms)
  final List<String> caps; // 권한: update, pii, command
  final String sig; // 루트 개인키가 아래 canonical 에 한 서명 (base64url)

  Map<String, dynamic> _signed() => {
        'adminId': adminId,
        'label': label,
        'pub': pub,
        'notBefore': notBefore,
        'notAfter': notAfter,
        'caps': caps,
      };

  /// 서명 대상 바이트 (키 정렬로 양쪽이 동일하게 만든다).
  List<int> canonical() => utf8.encode(canonicalJson(_signed()));

  bool can(String cap) => caps.contains(cap);

  Map<String, dynamic> toJson() => {..._signed(), 'sig': sig};
  static AdminCert fromJson(Map j) => AdminCert(
        adminId: '${j['adminId']}',
        label: '${j['label']}',
        pub: '${j['pub']}',
        notBefore: (j['notBefore'] as num?)?.toInt() ?? 0,
        notAfter: (j['notAfter'] as num?)?.toInt() ?? 0,
        caps: (j['caps'] as List?)?.map((e) => '$e').toList() ?? const [],
        sig: '${j['sig'] ?? ''}',
      );

  AdminCert withSig(String s) => AdminCert(
      adminId: adminId, label: label, pub: pub, notBefore: notBefore, notAfter: notAfter, caps: caps, sig: s);
}

/// 어떤 값이든 키를 정렬해 같은 문자열로 만든다 (서명/검증 양쪽 일치용).
String canonicalJson(Object? v) {
  if (v is Map) {
    final keys = v.keys.map((e) => '$e').toList()..sort();
    return '{${keys.map((k) => '${jsonEncode(k)}:${canonicalJson(v[k])}').join(',')}}';
  }
  if (v is List) return '[${v.map(canonicalJson).join(',')}]';
  return jsonEncode(v);
}

class AdminTrust {
  static Future<bool> _verify(List<int> msg, String sigB64, String pubB64) async {
    if (sigB64.isEmpty || pubB64.isEmpty) return false;
    try {
      final pub = SimplePublicKey(_unb64(pubB64), type: KeyPairType.ed25519);
      return await _ed.verify(msg, signature: Signature(_unb64(sigB64), publicKey: pub));
    } catch (_) {
      return false;
    }
  }

  /// 인증서가 루트 공개키로 서명됐고, 유효기간 안이며, 폐기되지 않았는지.
  static Future<bool> verifyCert(AdminCert cert, String rootPub,
      {Set<String> revoked = const {}, DateTime? now}) async {
    if (rootPub.isEmpty || cert.sig.isEmpty) return false;
    if (revoked.contains(cert.adminId)) return false;
    final t = (now ?? DateTime.now()).millisecondsSinceEpoch;
    if (cert.notBefore != 0 && t < cert.notBefore) return false;
    if (cert.notAfter != 0 && t > cert.notAfter) return false;
    return _verify(cert.canonical(), cert.sig, rootPub);
  }

  /// 그 PC가 인증서의 개인키를 실제로 가졌는지 (nonce 서명).
  static Future<bool> verifyProof(AdminCert cert, String nonce, String proofSig) =>
      _verify(utf8.encode('royalboss-proof:$nonce'), proofSig, cert.pub);

  /// 임의 바이트가 인증서의 키로 서명됐는지 (업데이트/승인 매니페스트).
  static Future<bool> verifyPayload(List<int> payload, String sig, AdminCert cert) =>
      _verify(payload, sig, cert.pub);

  /// 핀닝된 루트까지 연결 검증: 인증서 유효 + 그 인증서 키로 매니페스트 서명.
  static Future<bool> verifySignedByTrustedAdmin(List<int> payload, String sig, AdminCert cert, String rootPub,
      {Set<String> revoked = const {}, DateTime? now, String needCap = ''}) async {
    if (!await verifyCert(cert, rootPub, revoked: revoked, now: now)) return false;
    if (needCap.isNotEmpty && !cert.can(needCap)) return false;
    return verifyPayload(payload, sig, cert);
  }
}

/// 관리자 PC의 신원. 루트 CA(조직 루트 키)와 이 PC의 키/인증서를 관리한다.
class AdminIdentity {
  AdminIdentity({required this.self, this.rootKey, String rootPub = '', this.cert, this.revoked = const {}})
      : rootPub = rootKey != null ? rootKey.pub : rootPub;

  KeyBox self; // 이 PC의 키 (개인키 포함)
  KeyBox? rootKey; // 루트 키 (개인키 포함) — 루트 CA PC에만
  String rootPub; // 루트 공개키 (모든 관리자 PC가 보유, 클라이언트에 핀닝됨)
  AdminCert? cert; // 이 PC의 인증서 (루트가 서명)
  Set<String> revoked; // 폐기된 adminId (루트가 관리)

  bool get isRoot => rootKey != null && rootKey!.canSign;

  /// 루트 CA 새로 만들기 + 이 PC 인증서 자체 발급 (처음 설치할 때 한 번).
  static Future<AdminIdentity> createRoot(String adminId, String label) async {
    final root = await KeyBox.generate();
    final self = await KeyBox.generate();
    final id = AdminIdentity(self: self, rootKey: root);
    id.cert = await id.issue(adminId, label, self.pub, caps: const ['update', 'pii', 'command'], days: 3650);
    return id;
  }

  /// 루트 개인키로 다른(또는 자기) 관리자 PC 인증서를 발급한다. 루트 CA에서만.
  Future<AdminCert> issue(String adminId, String label, String pub,
      {List<String> caps = const ['update', 'command'], int days = 1825}) async {
    final rk = rootKey;
    if (rk == null || !rk.canSign) throw StateError(T.s('이 PC는 루트 CA가 아닙니다 (루트 개인키 없음)'));
    final now = DateTime.now().millisecondsSinceEpoch;
    final cert = AdminCert(
      adminId: adminId,
      label: label,
      pub: pub,
      notBefore: now - 60000,
      notAfter: now + days * 86400000,
      caps: caps,
    );
    return cert.withSig(await rk.sign(cert.canonical()));
  }

  /// nonce 질문에 대한 서명 (이 PC가 인증서 키를 가졌음을 증명).
  Future<String> proof(String nonce) => self.sign(utf8.encode('royalboss-proof:$nonce'));

  /// 업데이트/승인 매니페스트 서명.
  Future<String> signPayload(List<int> payload) => self.sign(payload);

  void revoke(String adminId) => revoked = {...revoked, adminId};

  Map<String, dynamic> toJson() => {
        'self': self.toJson(),
        if (rootKey != null) 'rootKey': rootKey!.toJson(),
        'rootPub': rootPub,
        if (cert != null) 'cert': cert!.toJson(),
        'revoked': revoked.toList(),
      };

  static AdminIdentity fromJson(Map j) => AdminIdentity(
        self: KeyBox.fromJson((j['self'] as Map?) ?? {}),
        rootKey: j['rootKey'] != null ? KeyBox.fromJson(j['rootKey'] as Map) : null,
        rootPub: '${j['rootPub'] ?? ''}',
        cert: j['cert'] != null ? AdminCert.fromJson(j['cert'] as Map) : null,
        revoked: ((j['revoked'] as List?) ?? const []).map((e) => '$e').toSet(),
      );
}
