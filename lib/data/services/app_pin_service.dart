import 'dart:convert';
import 'dart:math';

import 'package:authora/data/services/password_key_derivation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinVerification {
  const PinVerification(
    this.verified, {
    this.retryAfter = Duration.zero,
    this.interrupted = false,
  });

  final bool verified;
  final Duration retryAfter;

  /// The credential epoch changed while this attempt was being verified, so the
  /// result is neither a match nor a counted failure.
  final bool interrupted;
}

/// Verifies the six-digit app PIN without storing it.
///
/// The PIN is stored as a PBKDF2 verifier. Lockout state lives next to the
/// verifier, and a monotonic in-memory deadline prevents moving the wall clock
/// forward within one process from skipping a lock. A forward clock change
/// across a restart cannot be detected; see [lockRemaining].
class AppPinService {
  AppPinService(
    this._storage, {
    DateTime Function()? now,
    Duration Function()? monotonic,
  }) : _now = now ?? DateTime.now {
    _monotonic = monotonic ?? (() => _stopwatch.elapsed);
    _stopwatch.start();
  }

  static const storageKey = 'tokn.app_pin.v1';
  static const iterations = 100000;
  static const _saltLength = 16;
  static const _pinPattern = r'^\d{6}$';
  static final _random = Random.secure();

  final FlutterSecureStorage _storage;
  final DateTime Function() _now;
  final Stopwatch _stopwatch = Stopwatch();
  late final Duration Function() _monotonic;
  Duration? _monotonicDeadline;
  Future<void> _pending = Future<void>.value();

  Future<bool> isConfigured() async =>
      await _storage.read(key: storageKey) != null;

  Future<List<int>> _derive(String pin, List<int> salt, int rounds) async {
    final key = await PasswordKeyDerivation.derive(pin, salt, rounds);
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

  Future<Map<String, dynamic>> _hashPin(String pin) async {
    final salt = List<int>.generate(_saltLength, (_) => _random.nextInt(256));
    final hash = await _derive(pin, salt, iterations);
    return {
      'hash': base64Encode(hash),
      'salt': base64Encode(salt),
      'iterations': iterations,
    };
  }

  Future<void> setPin(String pin) => _serialize(() async {
    if (!RegExp(_pinPattern).hasMatch(pin)) {
      throw const FormatException('Use a six-digit PIN.');
    }
    final fields = await _hashPin(pin);
    _monotonicDeadline = null;
    await _storage.write(
      key: storageKey,
      value: jsonEncode({
        ...fields,
        'failures': 0,
        'blockedUntil': 0,
        'blockedFor': 0,
      }),
    );
  });

  Future<PinVerification> verify(String pin) => _serialize(() async {
    final raw = await _storage.read(key: storageKey);
    if (raw == null) return const PinVerification(false);
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final lock = _lockState(data);
    if (lock.remaining > Duration.zero) {
      if (lock.changed) {
        await _storage.write(key: storageKey, value: jsonEncode(data));
      }
      return PinVerification(false, retryAfter: lock.remaining);
    }

    final validFormat = RegExp(_pinPattern).hasMatch(pin);
    bool matches;
    if (data.containsKey('hash')) {
      // Records written before the format carried its iteration count used
      // the same 100000 rounds.
      final rounds = (data['iterations'] as int?) ?? iterations;
      final expected = base64Decode(data['hash'] as String);
      final actual = await _derive(
        pin,
        base64Decode(data['salt'] as String),
        rounds,
      );
      matches = _constantTimeEquals(expected, actual);
      data['iterations'] = rounds;
    } else if (data.containsKey('pin')) {
      matches = _constantTimeEqualsText(data['pin'] as String, pin);
    } else {
      matches = false;
    }

    final verified = validFormat && matches;
    if (verified) {
      if (!data.containsKey('hash')) {
        // A plaintext record only becomes a hash after proof of the PIN.
        final fields = await _hashPin(pin);
        data.addAll(fields);
      }
      data
        ..remove('pin')
        ..['failures'] = 0
        ..['blockedUntil'] = 0
        ..['blockedFor'] = 0;
      _monotonicDeadline = null;
      await _storage.write(key: storageKey, value: jsonEncode(data));
      return const PinVerification(true);
    }

    final failures = ((data['failures'] as int?) ?? 0) + 1;
    final wait = _lockDuration(failures);
    data['failures'] = failures;
    data['blockedUntil'] = wait > Duration.zero
        ? _now().millisecondsSinceEpoch + wait.inMilliseconds
        : 0;
    data['blockedFor'] = wait.inMilliseconds;
    _monotonicDeadline = wait > Duration.zero ? _monotonic() + wait : null;
    await _storage.write(key: storageKey, value: jsonEncode(data));
    return PinVerification(false, retryAfter: wait);
  });

  /// Converts a plaintext record to a hashed one without asking for the PIN.
  ///
  /// Used for users who unlock with biometrics and never type the PIN. It is a
  /// no-op for absent or already-hashed records and preserves lockout state.
  Future<void> migratePlaintext() => _serialize(() async {
    final raw = await _storage.read(key: storageKey);
    if (raw == null) return;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    if (data.containsKey('hash')) return;
    final pin = data['pin'];
    if (pin is! String) return;
    final fields = await _hashPin(pin);
    data
      ..remove('pin')
      ..addAll(fields);
    await _storage.write(key: storageKey, value: jsonEncode(data));
  });

  /// Remaining lockout time without counting a failed attempt.
  Future<Duration> lockRemaining() => _serialize(() async {
    final raw = await _storage.read(key: storageKey);
    if (raw == null) return Duration.zero;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final lock = _lockState(data);
    if (lock.changed) {
      await _storage.write(key: storageKey, value: jsonEncode(data));
    }
    return lock.remaining;
  });

  Future<void> remove() => _serialize(() async {
    _monotonicDeadline = null;
    await _storage.delete(key: storageKey);
  });

  /// Lock duration for a given consecutive-failure count.
  static Duration _lockDuration(int failures) {
    if (failures < 5) return Duration.zero;
    return switch (failures) {
      5 => const Duration(seconds: 30),
      6 => const Duration(seconds: 60),
      7 => const Duration(minutes: 2),
      8 => const Duration(minutes: 5),
      9 => const Duration(minutes: 15),
      _ => const Duration(hours: 1),
    };
  }

  /// Combines the persisted wall-clock deadline with the in-memory monotonic
  /// deadline. Returns the effective remaining time and whether the stored
  /// [blockedUntil] had to be rewritten because the clock moved backwards.
  ({Duration remaining, bool changed}) _lockState(
    Map<String, dynamic> data,
  ) {
    final blockedUntil = (data['blockedUntil'] as int?) ?? 0;
    if (blockedUntil <= 0) {
      return (remaining: Duration.zero, changed: false);
    }
    final now = _now().millisecondsSinceEpoch;
    final blockedFor = (data['blockedFor'] as int?) ?? 0;
    var changed = false;
    var remainingMs = blockedUntil - now;
    if (remainingMs < 0) remainingMs = 0;
    // A remaining time above the scheduled block means the clock moved
    // backwards. Never let that extend the lock.
    if (blockedFor > 0 && remainingMs > blockedFor) {
      remainingMs = blockedFor;
      data['blockedUntil'] = now + remainingMs;
      changed = true;
    }
    var deadline = _monotonicDeadline;
    if (deadline == null && remainingMs > 0) {
      // A lock loaded from storage anchors a monotonic deadline for this
      // process so a forward clock jump cannot skip it.
      deadline = _monotonic() + Duration(milliseconds: remainingMs);
      _monotonicDeadline = deadline;
    }
    if (deadline != null) {
      final monotonicMs = (deadline - _monotonic()).inMilliseconds;
      if (monotonicMs > remainingMs) remainingMs = monotonicMs;
    }
    if (blockedFor > 0 && remainingMs > blockedFor) remainingMs = blockedFor;
    return (
      remaining: Duration(milliseconds: remainingMs),
      changed: changed,
    );
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    var difference = a.length ^ b.length;
    final length = a.length > b.length ? a.length : b.length;
    for (var index = 0; index < length; index++) {
      final left = index < a.length ? a[index] : 0;
      final right = index < b.length ? b[index] : 0;
      difference |= left ^ right;
    }
    return difference == 0;
  }

  static bool _constantTimeEqualsText(String a, String b) {
    var difference = a.length ^ b.length;
    final length = a.length > b.length ? a.length : b.length;
    for (var index = 0; index < length; index++) {
      final left = index < a.length ? a.codeUnitAt(index) : 0;
      final right = index < b.length ? b.codeUnitAt(index) : 0;
      difference |= left ^ right;
    }
    return difference == 0;
  }
}
