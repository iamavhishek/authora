import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;

import 'package:auth_app/data/services/otp/base32_codec.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';

/// Shared RFC 4226 HOTP primitive (dynamic truncation, §5.3–§5.4).
///
/// All engines funnel through here so behavior cannot drift between TOTP,
/// HOTP, and Steam. Pure function: no clock, storage, or UI access.
class HotpEngine {
  const HotpEngine();

  /// Computes an HOTP value for [counter] using raw [keyBytes].
  String generateWithKey({
    required Uint8List keyBytes,
    required int counter,
    required HashAlgorithm algorithm,
    required int digits,
  }) {
    if (counter < 0 || counter > 0x7FFFFFFFFFFFFFFF) {
      throw const FormatException('Counter is out of range.');
    }
    if (digits <= 0 || digits > 10) {
      throw const FormatException('Unsupported digit length.');
    }
    final counterBytes = Uint8List(8);
    var value = counter;
    for (var i = 7; i >= 0; i--) {
      counterBytes[i] = value & 0xFF;
      value >>= 8;
    }
    final hmac = crypto.Hmac(_dartHash(algorithm), keyBytes);
    final digest = hmac.convert(counterBytes).bytes;
    final offset = digest[digest.length - 1] & 0x0F;
    final binary =
        ((digest[offset] & 0x7F) << 24) |
        ((digest[offset + 1] & 0xFF) << 16) |
        ((digest[offset + 2] & 0xFF) << 8) |
        (digest[offset + 3] & 0xFF);
    var mod = 1;
    for (var i = 0; i < digits; i++) {
      mod *= 10;
    }
    return (binary % mod).toString().padLeft(digits, '0');
  }

  /// Decodes a Base32 [secret] then generates.
  String generateWithBase32({
    required String secret,
    required int counter,
    required HashAlgorithm algorithm,
    required int digits,
  }) {
    final key = Base32Codec.decode(secret);
    try {
      if (key.isEmpty) {
        throw const FormatException('The setup key is empty.');
      }
      return generateWithKey(
        keyBytes: key,
        counter: counter,
        algorithm: algorithm,
        digits: digits,
      );
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }

  static crypto.Hash _dartHash(HashAlgorithm algorithm) => switch (algorithm) {
    HashAlgorithm.sha1 => crypto.sha1,
    HashAlgorithm.sha256 => crypto.sha256,
    HashAlgorithm.sha512 => crypto.sha512,
  };
}
