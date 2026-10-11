import 'dart:convert';

import 'package:auth_app/data/services/password_key_derivation.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinVerification {
  const PinVerification(this.verified, {this.retryAfter = Duration.zero});
  final bool verified;
  final Duration retryAfter;
}

class AppPinService {
  AppPinService(
    this._storage, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const storageKey = 'tokn.app_pin.v1';
  final FlutterSecureStorage _storage;
  final DateTime Function() _now;
  Future<void> _pending = Future<void>.value();

  Future<bool> isConfigured() async =>
      await _storage.read(key: storageKey) != null;

  Future<List<int>> _derive(String pin, List<int> salt) async {
    final key = await PasswordKeyDerivation.derive(pin, salt, 100000);
    try {
      return List<int>.from(await key.extractBytes());
    } finally {
      key.destroy();
    }
  }

  Future<T> _serialize<T>(Future<T> Function() operation) {
    final result = _pending.then((_) => operation());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<void> setPin(String pin) => _serialize(() async {
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      throw const FormatException('Use a six-digit PIN.');
    }
    await _storage.write(
      key: storageKey,
      value: jsonEncode({
        'pin': pin,
        'failures': 0,
        'blockedUntil': 0,
      }),
    );
  });

  Future<PinVerification> verify(String pin) => _serialize(() async {
    final raw = await _storage.read(key: storageKey);
    if (raw == null) return const PinVerification(false);
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final now = _now().millisecondsSinceEpoch;
    final blockedUntil = data['blockedUntil'] as int;
    if (blockedUntil > now) {
      return PinVerification(
        false,
        retryAfter: Duration(milliseconds: blockedUntil - now),
      );
    }
    var matches = data['pin'] == pin;
    // Older installations stored a salted verifier. Migrate only after proof
    // of the existing PIN, preserving failures and lockout on incorrect input.
    if (!data.containsKey('pin')) {
      final expected = base64Decode(data['hash'] as String);
      final actual = await _derive(pin, base64Decode(data['salt'] as String));
      var difference = expected.length ^ actual.length;
      for (
        var index = 0;
        index < expected.length && index < actual.length;
        index++
      ) {
        difference |= expected[index] ^ actual[index];
      }
      matches = difference == 0;
    }
    final verified = RegExp(r'^\d{6}$').hasMatch(pin) && matches;
    if (verified) {
      data['pin'] = pin;
      data.remove('hash');
      data.remove('salt');
    }
    final failures = verified ? 0 : (data['failures'] as int) + 1;
    final waitSeconds = failures < 5
        ? 0
        : (30 * (1 << (failures - 5).clamp(0, 4))).clamp(0, 300);
    data['failures'] = failures;
    data['blockedUntil'] = verified ? 0 : now + waitSeconds * 1000;
    await _storage.write(key: storageKey, value: jsonEncode(data));
    return PinVerification(
      verified,
      retryAfter: Duration(seconds: waitSeconds),
    );
  });

  Future<void> remove() => _serialize(() => _storage.delete(key: storageKey));
}
