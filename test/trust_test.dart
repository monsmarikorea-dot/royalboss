import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/net.dart';
import 'package:royalboss/admin/admin_server.dart';
import 'package:royalboss/core/discovery.dart';
import 'package:royalboss/core/trust.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => HttpOverrides.global = LoopbackOnly());

  group('canonicalJson', () {
    test('키 순서가 달라도 같은 문자열', () {
      expect(canonicalJson({'b': 1, 'a': 2}), canonicalJson({'a': 2, 'b': 1}));
      expect(canonicalJson({'a': {'y': 1, 'x': 2}}), '{"a":{"x":2,"y":1}}');
    });
  });

  group('관리자 인증서 검증', () {
    test('루트가 발급한 인증서는 검증되고, 개인키 증명도 통과', () async {
      final root = await AdminIdentity.createRoot('pc-1', '관리자 PC 1');
      final cert = root.cert!;
      expect(await AdminTrust.verifyCert(cert, root.rootPub), isTrue);
      final nonce = 'abc123';
      final proof = await root.proof(nonce);
      expect(await AdminTrust.verifyProof(cert, nonce, proof), isTrue);
      // 다른 nonce 로는 실패 (리플레이 방지)
      expect(await AdminTrust.verifyProof(cert, 'other', proof), isFalse);
    });

    test('두 번째 관리자 PC를 루트가 등록 → 같은 루트로 검증됨', () async {
      final root = await AdminIdentity.createRoot('pc-1', 'PC1');
      final pc2 = await KeyBox.generate();
      final cert2 = await root.issue('pc-2', 'PC2', pc2.pub, caps: ['update', 'command']);
      expect(await AdminTrust.verifyCert(cert2, root.rootPub), isTrue);
      // PC2 가 업데이트 매니페스트에 서명 → 핀닝된 루트까지 연결 검증 통과
      final payload = utf8.encode('update-v2');
      final sig = await pc2.sign(payload);
      expect(
          await AdminTrust.verifySignedByTrustedAdmin(payload, sig, cert2, root.rootPub, needCap: 'update'), isTrue);
    });

    test('가짜 관리자 PC: 다른 루트로 만든 인증서는 거부', () async {
      final real = await AdminIdentity.createRoot('pc-1', 'PC1');
      final fake = await AdminIdentity.createRoot('pc-x', '가짜');
      // 가짜가 자기 루트로 서명한 인증서를 진짜 루트로 검증하면 실패
      expect(await AdminTrust.verifyCert(fake.cert!, real.rootPub), isFalse);
      // 가짜가 만든 업데이트도 진짜 루트 기준으로 거부
      final payload = utf8.encode('evil-update');
      final sig = await fake.self.sign(payload);
      expect(await AdminTrust.verifySignedByTrustedAdmin(payload, sig, fake.cert!, real.rootPub), isFalse);
    });

    test('인증서 변조(권한 추가)는 서명 불일치로 거부', () async {
      final root = await AdminIdentity.createRoot('pc-1', 'PC1');
      final tampered = AdminCert(
        adminId: root.cert!.adminId,
        label: root.cert!.label,
        pub: root.cert!.pub,
        notBefore: root.cert!.notBefore,
        notAfter: root.cert!.notAfter,
        caps: const ['update', 'pii', 'command', 'root'],
        sig: root.cert!.sig,
      );
      expect(await AdminTrust.verifyCert(tampered, root.rootPub), isFalse);
    });

    test('폐기된 PC와 기간 만료는 거부', () async {
      final root = await AdminIdentity.createRoot('pc-1', 'PC1');
      expect(await AdminTrust.verifyCert(root.cert!, root.rootPub, revoked: {'pc-1'}), isFalse);
      final expired = await root.issue('pc-3', 'PC3', (await KeyBox.generate()).pub, days: 1);
      final later = DateTime.now().add(const Duration(days: 2));
      expect(await AdminTrust.verifyCert(expired, root.rootPub, now: later), isFalse);
    });

    test('권한 없는 인증서는 needCap 으로 거부', () async {
      final root = await AdminIdentity.createRoot('pc-1', 'PC1');
      final pc2 = await KeyBox.generate();
      final cert2 = await root.issue('pc-2', 'PC2', pc2.pub, caps: ['command']); // update 권한 없음
      final payload = utf8.encode('u');
      final sig = await pc2.sign(payload);
      expect(await AdminTrust.verifySignedByTrustedAdmin(payload, sig, cert2, root.rootPub, needCap: 'update'),
          isFalse);
    });
  });

  group('안티-스푸핑 end-to-end (Discovery.verify)', () {
    late AdminServer real, fake;
    late Directory t1, t2;
    setUp(() async {
      t1 = await Directory.systemTemp.createTemp('rbreal');
      t2 = await Directory.systemTemp.createTemp('rbfake');
      real = AdminServer(File('${t1.path}/db.json'));
      fake = AdminServer(File('${t2.path}/db.json'));
      await real.load();
      await fake.load();
      await real.start(port: 0);
      await fake.start(port: 0);
    });
    tearDown(() async {
      await real.stop();
      await fake.stop();
      await t1.delete(recursive: true);
      await t2.delete(recursive: true);
    });

    test('핀닝된 루트키로 진짜 서버는 통과, 가짜 서버는 거부', () async {
      final realUrl = 'http://127.0.0.1:${real.port}';
      final fakeUrl = 'http://127.0.0.1:${fake.port}';
      // 핀닝된 루트키(진짜) 기준
      final rootPub = real.rootPub;
      // 진짜 서버: serverId/키를 몰라도(여기선 key 생략) 루트 신원은 통과해야 함
      final okId = await Discovery.verify(realUrl, key: '', rootPub: rootPub);
      expect(okId, real.serverId);
      // 가짜 서버: 자기 루트 신원을 내밀지만 핀닝된 루트와 다름 → 거부(null)
      final badId = await Discovery.verify(fakeUrl, key: '', rootPub: rootPub);
      expect(badId, isNull);
    });
  });

  group('업데이트 매니페스트 서명 (AdminServer.signManifest)', () {
    test('서명한 매니페스트만 verify 통과', () async {
      final tmp = await Directory.systemTemp.createTemp('rbsign');
      final s = AdminServer(File('${tmp.path}/db.json'));
      await s.load();
      final manifest = {
        'version': '1.0.1',
        'build': 2,
        'windows': {'file': 'ROYALBOSS-windows-1.0.1.zip', 'sha256': 'deadbeef'},
      };
      final signed = await s.signManifest(Map<String, dynamic>.from(manifest));
      expect(signed['sig'], isNotEmpty);
      expect(signed['cert'], isNotNull);
      // 클라이언트 검증 재현
      final cert = AdminCert.fromJson(signed['cert'] as Map);
      final payload = utf8.encode(canonicalJson({...signed}..remove('sig')));
      expect(await AdminTrust.verifySignedByTrustedAdmin(payload, '${signed['sig']}', cert, s.rootPub, needCap: 'update'),
          isTrue);
      // build 를 몰래 바꾸면 서명 깨짐
      final tampered = {...signed, 'build': 9};
      final p2 = utf8.encode(canonicalJson({...tampered}..remove('sig')));
      expect(await AdminTrust.verifyPayload(p2, '${signed['sig']}', cert), isFalse);
      await tmp.delete(recursive: true);
    });
  });
}
