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

  final _cipher = DartAesGcm.with256bits();
  static const _iterations = 600000;
  Future<SecretKey> _key(String password, List<int> salt) async =>
      SecretKeyData(
        await CryptoCompute.derive(password, salt, _iterations),
        overwriteWhenDestroyed: true,
      );

  Future<String> encrypt(String plaintext, String password) => compute(
    _encryptTransfer,
    (plaintext: plaintext, password: password),
    debugLabel: 'backup-encrypt',
  );

  Future<String> decrypt(String content, String password) => compute(
    _decryptTransfer,
    (content: content, password: password),
    debugLabel: 'backup-decrypt',
  );

  Future<String> _encrypt(String plaintext, String password) async {
    final error = validate(password);
    if (error != null) throw FormatException(error);
    final salt = SecretKeyData.random(length: 16).bytes;
    final key = await _key(password, salt);
    final bytes = Uint8List.fromList(utf8.encode(plaintext));
    final SecretBox box;
    try {
      box = await _cipher.encrypt(bytes, secretKey: key);
    } finally {
      bytes.fillRange(0, bytes.length, 0);
      key.destroy();
    }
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

  Future<String> _decrypt(String content, String password) async {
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
      final key = await _key(password, salt);
      try {
        final bytes = Uint8List.fromList(
          await _cipher.decrypt(
            SecretBox(
              base64Decode(raw['ciphertext'] as String),
              nonce: nonce,
              mac: Mac(mac),
            ),
            secretKey: key,
          ),
        );
        try {
          return utf8.decode(bytes);
        } finally {
          bytes.fillRange(0, bytes.length, 0);
        }
      } finally {
        key.destroy();
      }
    } catch (_) {
      throw const FormatException(
        'Incorrect password or damaged .authora file.',
      );
    }
  }
}

Future<String> _encryptTransfer(
  ({String plaintext, String password}) request,
) => TransferPasswordCipher()._encrypt(request.plaintext, request.password);

Future<String> _decryptTransfer(({String content, String password}) request) =>
    TransferPasswordCipher()._decrypt(request.content, request.password);
