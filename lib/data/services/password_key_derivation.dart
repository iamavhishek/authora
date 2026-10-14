import 'package:authora/data/services/crypto_compute.dart';
import 'package:cryptography/cryptography.dart';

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
