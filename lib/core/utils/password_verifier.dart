import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Empreinte PBKDF2-HMAC-SHA256 du mot de passe, pour déverrouiller l'appareil
/// hors ligne sans jamais stocker le mot de passe.
abstract final class PasswordVerifier {
  static const _iterations = 60000;

  static Future<String> create(String password) async {
    final random = Random.secure();
    final salt = Uint8List.fromList(
      List.generate(16, (_) => random.nextInt(256)),
    );
    final hash = await Isolate.run(() => _derive(password, salt, _iterations));
    return '$_iterations:${base64Encode(salt)}:${base64Encode(hash)}';
  }

  static Future<bool> verify(String password, String verifier) async {
    final parts = verifier.split(':');
    if (parts.length != 3) return false;
    final iterations = int.parse(parts[0]);
    final salt = base64Decode(parts[1]);
    final expected = base64Decode(parts[2]);
    final actual = await Isolate.run(() => _derive(password, salt, iterations));
    var difference = 0;
    for (var i = 0; i < expected.length; i++) {
      difference |= expected[i] ^ actual[i];
    }
    return difference == 0;
  }

  static Uint8List _derive(String password, List<int> salt, int iterations) {
    final hmac = Hmac(sha256, utf8.encode(password));
    var block = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final result = Uint8List.fromList(block);
    for (var i = 1; i < iterations; i++) {
      block = hmac.convert(block).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= block[j];
      }
    }
    return result;
  }
}
