import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// 2단계 인증 코드 (RFC 6238, 30초, 6자리). Google Authenticator 등과 호환.
class Totp {
  static const _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

  static String newSecret() {
    final r = Random.secure();
    return List.generate(32, (_) => _alphabet[r.nextInt(32)]).join();
  }

  static Uint8List _decode(String s) {
    final clean = s.toUpperCase().replaceAll(RegExp('[^A-Z2-7]'), '');
    var bits = 0, value = 0;
    final out = <int>[];
    for (final ch in clean.split('')) {
      value = (value << 5) | _alphabet.indexOf(ch);
      bits += 5;
      if (bits >= 8) {
        out.add((value >> (bits - 8)) & 0xff);
        bits -= 8;
      }
    }
    return Uint8List.fromList(out);
  }

  static String code(String secret, {DateTime? at}) {
    final t = (at ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000 ~/ 30;
    final msg = ByteData(8)..setUint64(0, t);
    final h = Hmac(sha1, _decode(secret)).convert(msg.buffer.asUint8List()).bytes;
    final o = h.last & 0x0f;
    final bin = ((h[o] & 0x7f) << 24) | (h[o + 1] << 16) | (h[o + 2] << 8) | h[o + 3];
    return (bin % 1000000).toString().padLeft(6, '0');
  }

  static bool verify(String secret, String input) {
    final now = DateTime.now();
    for (final d in [-30, 0, 30]) {
      if (code(secret, at: now.add(Duration(seconds: d))) == input.trim()) return true;
    }
    return false;
  }

  static String uri(String secret, String label) =>
      'otpauth://totp/ROYALBOSS:$label?secret=$secret&issuer=ROYALBOSS';
}

String hashPassword(String password, String salt) =>
    sha256.convert(utf8.encode('$salt::$password')).toString();

String randomToken([int n = 32]) {
  final r = Random.secure();
  const c = 'abcdefghijklmnopqrstuvwxyz0123456789';
  return List.generate(n, (_) => c[r.nextInt(c.length)]).join();
}
