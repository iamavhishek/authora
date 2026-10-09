import 'dart:convert';

import 'package:cryptography/cryptography.dart';

class TransferPasswordCipher {
  static const rules =
      'Use 8–64 characters with an uppercase letter, a lowercase letter, a number, and a special character.';
  static ({
    bool length,
    bool uppercase,
    bool lowercase,
    bool number,
    bool special,
  })
  requirements(String password) => (
    length: password.runes.length >= 8 && password.runes.length <= 64,
    uppercase: RegExp(r'[A-Z]').hasMatch(password),
    lowercase: RegExp(r'[a-z]').hasMatch(password),
    number: RegExp(r'[0-9]').hasMatch(password),
    special: RegExp(r'[^A-Za-z0-9\s]').hasMatch(password),
  );

  static String? validate(String password) {
    final checks = requirements(password);
    return checks.length &&
            checks.uppercase &&
            checks.lowercase &&
            checks.number &&
            checks.special
        ? null
        : rules;
  }

  final _cipher = AesGcm.with256bits();
  static const _iterations = 600000;
  Future<SecretKey> _key(String password, List<int> salt) => Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _iterations,
    bits: 256,
  ).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);

  Future<String> encrypt(String plaintext, String password) async {
    final error = validate(password);
    if (error != null) throw FormatException(error);
    final salt = SecretKeyData.random(length: 16).bytes;
    final box = await _cipher.encrypt(
      utf8.encode(plaintext),
      secretKey: await _key(password, salt),
    );
    return jsonEncode({
      'format': 'tokn-encrypted',
      'version': 1,
      'kdf': 'PBKDF2-HMAC-SHA256',
      'iterations': _iterations,
      'cipher': 'AES-256-GCM',
      'salt': base64Encode(salt),
      'nonce': base64Encode(box.nonce),
      'ciphertext': base64Encode(box.cipherText),
      'mac': base64Encode(box.mac.bytes),
    });
  }

  Future<String> decrypt(String content, String password) async {
    try {
      final raw = jsonDecode(content) as Map<String, dynamic>;
      if (raw['format'] != 'tokn-encrypted' ||
          raw['version'] != 1 ||
          raw['kdf'] != 'PBKDF2-HMAC-SHA256' ||
          raw['iterations'] != _iterations ||
          raw['cipher'] != 'AES-256-GCM') {
        throw const FormatException();
      }
      final salt = base64Decode(raw['salt'] as String);
      final nonce = base64Decode(raw['nonce'] as String);
      final mac = base64Decode(raw['mac'] as String);
      if (salt.length != 16 || nonce.length != 12 || mac.length != 16) {
        throw const FormatException();
      }
      final bytes = await _cipher.decrypt(
        SecretBox(
          base64Decode(raw['ciphertext'] as String),
          nonce: nonce,
          mac: Mac(mac),
        ),
        secretKey: await _key(password, salt),
      );
      return utf8.decode(bytes);
    } catch (_) {
      throw const FormatException('Incorrect password or damaged .tokn file.');
    }
  }
}
