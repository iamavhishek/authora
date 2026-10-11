import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter/foundation.dart';

class CryptoCompute {
  static Future<Uint8List> derive(
    String password,
    List<int> salt,
    int iterations,
  ) => compute(_derive, (
    password: password,
    salt: Uint8List.fromList(salt),
    iterations: iterations,
  ), debugLabel: 'password-kdf');

  static Future<SecretBox> encrypt(
    String plaintext,
    List<int> key,
    String aad,
  ) async {
    final ownedKey = Uint8List.fromList(key);
    try {
      return await compute(_encrypt, (
        plaintext: plaintext,
        key: ownedKey,
        aad: aad,
      ), debugLabel: 'vault-encrypt');
    } finally {
      ownedKey.fillRange(0, ownedKey.length, 0);
    }
  }

  static Future<String> decrypt(
    SecretBox box,
    List<int> key,
    String aad,
  ) async {
    final ownedKey = Uint8List.fromList(key);
    try {
      return await compute(_decrypt, (
        box: box,
        key: ownedKey,
        aad: aad,
      ), debugLabel: 'vault-decrypt');
    } finally {
      ownedKey.fillRange(0, ownedKey.length, 0);
    }
  }
}

// Workers use pure Dart algorithms: native plugin and biometric storage calls
// remain on the root isolate. Formats and AES associated data remain identical.
Future<SecretKey> derivePasswordKeyInWorker(
  String password,
  List<int> salt,
  int iterations,
) => DartPbkdf2(
  macAlgorithm: DartHmac.sha256(),
  iterations: iterations,
  bits: 256,
).deriveKeyFromPassword(password: password, nonce: salt);

Future<Uint8List> _derive(
  ({String password, Uint8List salt, int iterations}) request,
) async {
  final key = await derivePasswordKeyInWorker(
    request.password,
    request.salt,
    request.iterations,
  );
  try {
    return Uint8List.fromList(await key.extractBytes());
  } finally {
    key.destroy();
  }
}

Future<SecretBox> _encrypt(
  ({String plaintext, Uint8List key, String aad}) request,
) async {
  final key = SecretKeyData(request.key, overwriteWhenDestroyed: true);
  final bytes = Uint8List.fromList(utf8.encode(request.plaintext));
  try {
    return await DartAesGcm.with256bits().encrypt(
      bytes,
      secretKey: key,
      aad: utf8.encode(request.aad),
    );
  } finally {
    bytes.fillRange(0, bytes.length, 0);
    key.destroy();
  }
}

Future<String> _decrypt(
  ({SecretBox box, Uint8List key, String aad}) request,
) async {
  final key = SecretKeyData(request.key, overwriteWhenDestroyed: true);
  try {
    final bytes = Uint8List.fromList(
      await DartAesGcm.with256bits().decrypt(
        request.box,
        secretKey: key,
        aad: utf8.encode(request.aad),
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
}
