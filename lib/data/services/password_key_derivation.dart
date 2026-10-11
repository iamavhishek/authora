import 'package:cryptography/cryptography.dart';
import 'package:cryptography_flutter/cryptography_flutter.dart';

class PasswordKeyDerivation {
  static Future<SecretKey> derive(
    String password,
    List<int> salt,
    int iterations,
  ) async {
    return FlutterCryptography.defaultInstance
        .pbkdf2(
          macAlgorithm: Hmac.sha256(),
          iterations: iterations,
          bits: 256,
        )
        .deriveKeyFromPassword(password: password, nonce: salt);
  }
}
