import 'package:cryptography/cryptography.dart';
import 'package:cryptography_flutter/cryptography_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PasswordKeyDerivation {
  static const _channel = MethodChannel('tokn/password_kdf');

  static Future<SecretKey> derive(
    String password,
    List<int> salt,
    int iterations,
  ) async {
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        FlutterCryptography.isPluginPresent) {
      final bytes = await _channel.invokeMethod<Uint8List>('derive', {
        'password': password,
        'salt': Uint8List.fromList(salt),
        'iterations': iterations,
      });
      if (bytes == null) throw StateError('Password derivation failed.');
      return SecretKeyData(bytes, overwriteWhenDestroyed: true);
    }
    return FlutterCryptography.defaultInstance
        .pbkdf2(
          macAlgorithm: Hmac.sha256(),
          iterations: iterations,
          bits: 256,
        )
        .deriveKeyFromPassword(password: password, nonce: salt);
  }
}
