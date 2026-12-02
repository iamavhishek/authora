import 'dart:convert';

import 'package:authora/data/services/crypto_compute.dart';
import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter/foundation.dart';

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

  static const _iterations = 600000;

  // The password KDF runs here, on the root isolate, so Android can use its
  // native PBKDF2 (the plugin is unavailable in worker isolates, where pure
  // Dart takes ~12 s for 600000 rounds). Only the AES step runs in a worker.
  Future<String> encrypt(String plaintext, String password) async {
    final error = validate(password);
    if (error != null) throw FormatException(error);
    final salt = SecretKeyData.random(length: 16).bytes;
    final key = await CryptoCompute.derive(password, salt, _iterations);
    try {
      final box = await compute(_encryptWithKey, (
        plaintext: plaintext,
        key: Uint8List.fromList(key),
      ), debugLabel: 'backup-encrypt');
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
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }

  Future<String> decrypt(String content, String password) async {
    final Uint8List key;
    final SecretBox box;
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
      box = SecretBox(
        base64Decode(raw['ciphertext'] as String),
        nonce: nonce,
        mac: Mac(mac),
      );
      key = await CryptoCompute.derive(password, salt, _iterations);
    } catch (_) {
      throw const FormatException(
        'Incorrect password or damaged .authora file.',
      );
    }
    try {
      return await compute(_decryptWithKey, (
        box: box,
        key: Uint8List.fromList(key),
      ), debugLabel: 'backup-decrypt');
    } catch (_) {
      throw const FormatException(
        'Incorrect password or damaged .authora file.',
      );
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }
}

Future<SecretBox> _encryptWithKey(
  ({String plaintext, Uint8List key}) request,
) async {
  final key = SecretKeyData(request.key, overwriteWhenDestroyed: true);
  final bytes = Uint8List.fromList(utf8.encode(request.plaintext));
  try {
    return await DartAesGcm.with256bits().encrypt(bytes, secretKey: key);
  } finally {
    bytes.fillRange(0, bytes.length, 0);
    key.destroy();
  }
}

Future<String> _decryptWithKey(
  ({SecretBox box, Uint8List key}) request,
) async {
  final key = SecretKeyData(request.key, overwriteWhenDestroyed: true);
  try {
    final bytes = Uint8List.fromList(
      await DartAesGcm.with256bits().decrypt(request.box, secretKey: key),
    );
    try {
      return utf8.decode(bytes);
    } finally {
      bytes.fillRange(0, bytes.length, 0);
    }
  } finally {
    key.destroy();
  }
}
