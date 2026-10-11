import 'package:cryptography/cryptography.dart';
import 'package:auth_app/data/services/crypto_compute.dart';

class PasswordKeyDerivation {
  static Future<SecretKey> derive(
    String password,
    List<int> salt,
    int iterations,
  ) async => SecretKeyData(
    await CryptoCompute.derive(password, salt, iterations),
    overwriteWhenDestroyed: true,
  );
}
