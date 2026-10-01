import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;

/// Offline Steam Guard login-code engine.
///
/// Time-based HMAC-SHA1 with a 30-second step, followed by Steam's custom
/// five-character mapping over its 26-symbol alphabet — not decimal
/// truncation. Scope is offline code generation only: no enrollment,
/// confirmations, or network credentials.
class SteamEngine {
  const SteamEngine();

  static const String alphabet = '23456789BCDFGHJKMNPQRTVWXY';
  static const int codeLength = 5;
  static const int periodSeconds = 30;

  /// [sharedSecret] is the provisioned Steam secret in its documented
  /// Base64 encoding (as exported by Steam-compatible tools). It is
  /// normalized once here; callers should already have validated it.
  String generate({required String sharedSecret, required DateTime now}) {
    final key = _decodeSecret(sharedSecret);
    try {
      final unixSeconds = now.toUtc().millisecondsSinceEpoch ~/ 1000;
      final counter = unixSeconds ~/ periodSeconds;
      final message = ByteData(8)..setUint64(0, counter);
      final digest = crypto.Hmac(
        crypto.sha1,
        key,
      ).convert(message.buffer.asUint8List()).bytes;
      final offset = digest[digest.length - 1] & 0x0F;
      var codeInt =
          ((digest[offset] & 0x7F) << 24) |
          ((digest[offset + 1] & 0xFF) << 16) |
          ((digest[offset + 2] & 0xFF) << 8) |
          (digest[offset + 3] & 0xFF);
      final chars = List<String>.filled(codeLength, '');
      for (var i = 0; i < codeLength; i++) {
        chars[i] = alphabet[codeInt % alphabet.length];
        codeInt ~/= alphabet.length;
      }
      return chars.join();
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }

  /// Stored Steam secrets use Base64. The enrollment parser converts
  /// Base32 otpauth exports explicitly before they enter the vault.
  static Uint8List _decodeSecret(String raw) {
    final trimmed = raw.trim().replaceAll(RegExp(r'\s+'), '');
    if (trimmed.isEmpty) {
      throw const FormatException('The Steam secret is empty.');
    }
    // Try Base64 first.
    try {
      final normalized = trimmed.replaceAll('-', '+').replaceAll('_', '/');
      final padded = normalized.padRight(
        normalized.length + (4 - normalized.length % 4) % 4,
        '=',
      );
      final bytes = base64.decode(padded);
      if (bytes.isNotEmpty) return Uint8List.fromList(bytes);
    } catch (_) {
      // Invalid encoded secrets must never fall back to another codec.
    }
    throw const FormatException('The Steam secret must be valid Base64.');
  }
}
