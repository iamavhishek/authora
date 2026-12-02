import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class CryptoCompute {
  static Future<Uint8List> derive(
    String password,
    List<int> salt,
    int iterations,
  ) async {
    // Android's native PBKDF2 (SecretKeyFactory) is 5-20x faster than pure
    // Dart. Keep Unicode passwords on the Dart path: Java's PBEKeySpec
    // encoding is not guaranteed to match the Dart UTF-8 implementation.
    if (_canUseNativePbkdf2(password)) {
      try {
        return await _deriveNative(password, salt, iterations);
      } catch (_) {
        // Fall through to the isolate-based Dart implementation.
      }
    }
    return compute(_derive, (
      password: password,
      salt: Uint8List.fromList(salt),
      iterations: iterations,
    ), debugLabel: 'password-kdf');
  }

  static bool _canUseNativePbkdf2(String password) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    return password.codeUnits.every((unit) => unit < 128);
  }

  /// Native PBKDF2 on a dedicated Android thread (see MainActivity). The
  /// call is asynchronous, so neither the Dart isolate nor the platform
  /// thread is blocked while it runs.
  static const _nativeChannel = MethodChannel('authly/crypto');

  /// Sends the derivation request to the native side. Replaced in tests,
  /// because the real channel returns a read-only view a fake cannot mimic.
  @visibleForTesting
  static Future<Uint8List?> Function(Map<String, Object?> arguments)
  nativeInvoker = (arguments) =>
      _nativeChannel.invokeMethod<Uint8List>('pbkdf2', arguments);

  static Future<Uint8List> _deriveNative(
    String password,
    List<int> salt,
    int iterations,
  ) async {
    final key = await nativeInvoker({
      'password': password,
      'salt': Uint8List.fromList(salt),
      'iterations': iterations,
    });
    if (key == null || key.length != 32) {
      throw StateError('Native key derivation returned no key.');
    }
    // The platform channel returns a read-only view; callers wipe their key
    // buffers when done, so hand back a normal, writable copy.
    return Uint8List.fromList(key);
  }

  static Future<SecretBox> encrypt(
    String plaintext,
    List<int> key,
    String aad,
  ) async =>
      (await encryptBatch([(plaintext: plaintext, aad: aad)], key)).single;

  static Future<List<SecretBox>> encryptBatch(
    List<({String plaintext, String aad})> requests,
    List<int> key,
  ) async {
    if (requests.isEmpty) return const [];
    final ownedKey = Uint8List.fromList(key);
    try {
      return await compute(_encryptBatch, (
        requests: requests,
        key: ownedKey,
      ), debugLabel: 'vault-encrypt');
    } finally {
      ownedKey.fillRange(0, ownedKey.length, 0);
    }
  }

  static Future<String> decrypt(
    SecretBox box,
    List<int> key,
    String aad,
  ) async => (await decryptBatch([(box: box, aad: aad)], key)).single;

  static Future<List<String>> decryptBatch(
    List<({SecretBox box, String aad})> requests,
    List<int> key,
  ) async {
    if (requests.isEmpty) return const [];
    final ownedKey = Uint8List.fromList(key);
    try {
      return await compute(_decryptBatch, (
        requests: requests,
        key: ownedKey,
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
  // The worker already runs away from the UI. Native workers need no
  // periodic event-loop sleeps; web compute still runs on the main thread.
  pauseFrequency: kIsWeb ? 2000 : 0,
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

Future<List<SecretBox>> _encryptBatch(
  ({List<({String plaintext, String aad})> requests, Uint8List key}) request,
) async {
  final key = SecretKeyData(request.key, overwriteWhenDestroyed: true);
  try {
    final algorithm = DartAesGcm.with256bits();
    final results = <SecretBox>[];
    for (final item in request.requests) {
      final bytes = Uint8List.fromList(utf8.encode(item.plaintext));
      try {
        results.add(
          await algorithm.encrypt(
            bytes,
            secretKey: key,
            aad: utf8.encode(item.aad),
          ),
        );
      } finally {
        bytes.fillRange(0, bytes.length, 0);
      }
    }
    return results;
  } finally {
    key.destroy();
  }
}

Future<List<String>> _decryptBatch(
  ({List<({SecretBox box, String aad})> requests, Uint8List key}) request,
) async {
  final key = SecretKeyData(request.key, overwriteWhenDestroyed: true);
  try {
    final algorithm = DartAesGcm.with256bits();
    final results = <String>[];
    for (final item in request.requests) {
      final bytes = Uint8List.fromList(
        await algorithm.decrypt(
          item.box,
          secretKey: key,
          aad: utf8.encode(item.aad),
        ),
      );
      try {
        results.add(utf8.decode(bytes));
      } finally {
        bytes.fillRange(0, bytes.length, 0);
      }
    }
    return results;
  } finally {
    key.destroy();
  }
}
