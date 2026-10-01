import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;

import 'package:auth_app/data/services/otp/base32_codec.dart';

/// Legacy Yandex Key (YAOTP) compatibility engine.
///
/// Clean-room reimplementation from observed behavior (see `docs/yaotp.md`).
/// No implementation code is copied; the byte pipeline below was verified
/// against the independently published KeeYaOtp test vectors.
///
/// Payload layout (decoded bytes, big-endian CRC):
///
/// - `key` (16 bytes): `decoded[len-26 .. len-11]`
/// - `userId` (8 bytes, informational): `decoded[len-10 .. len-3]`
/// - `pinLength` (4 bits) + `checksum` (12 bits): last 2 bytes
/// - `pinLength = (decoded[len-2] >> 4) + 1`
///
/// Pipeline:
///
/// 1. Base32-decode the payload, require length >= 26 and valid CRC-13.
/// 2. Extract the 16-byte key and embedded pin length.
/// 3. Require `pin.length == pinLength`.
/// 4. `keyHash = SHA-256(pinUtf8 || key)`; strip leading `0x00` if present.
/// 5. `counter = floor(unixSeconds / 30)` as uint64 big-endian.
/// 6. `mac = HMAC-SHA256(keyHash, counter)`.
/// 7. 8-byte dynamic truncation, masked to 63 bits.
/// 8. Base-26 encode `value % 26^8` as 8 lowercase letters.
///
/// Compatibility algorithm only — never use for new credentials.
class YaotpEngine {
  const YaotpEngine();

  static const int periodSeconds = 30;
  static const int codeLength = 8;

  String generate({
    required String base32Secret,
    required String pin,
    required DateTime now,
  }) {
    final payload = YaotpPayload.parse(base32Secret);
    try {
      payload.requirePinLength(pin.length);
      validatePin(pin);
      final pinBytes = Uint8List.fromList(pin.codeUnits);
      final keyInput = Uint8List(pinBytes.length + payload.key.length)
        ..setAll(0, pinBytes)
        ..setAll(pinBytes.length, payload.key);
      var keyHash = Uint8List.fromList(
        crypto.sha256.convert(keyInput).bytes,
      );
      keyInput.fillRange(0, keyInput.length, 0);
      pinBytes.fillRange(0, pinBytes.length, 0);
      if (keyHash.isNotEmpty && keyHash[0] == 0x00) {
        final trimmed = Uint8List.fromList(keyHash.sublist(1));
        keyHash.fillRange(0, keyHash.length, 0);
        keyHash = trimmed;
      }
      try {
        final unixSeconds = now.toUtc().millisecondsSinceEpoch ~/ 1000;
        final counter = unixSeconds ~/ periodSeconds;
        final msg = ByteData(8)..setUint64(0, counter);
        final mac = crypto.Hmac(
          crypto.sha256,
          keyHash,
        ).convert(msg.buffer.asUint8List()).bytes;
        final offset = mac[mac.length - 1] & 0x0F;
        final slice = ByteData.sublistView(
          Uint8List.fromList(mac.sublist(offset, offset + 8)),
        ).getUint64(0);
        final masked = slice & 0x7FFFFFFFFFFFFFFF;
        var value = masked % _pow26(codeLength);
        final chars = List<String>.filled(codeLength, 'a');
        for (var i = codeLength - 1; i >= 0; i--) {
          chars[i] = String.fromCharCode(97 + (value % 26));
          value ~/= 26;
        }
        return chars.join();
      } finally {
        keyHash.fillRange(0, keyHash.length, 0);
      }
    } finally {
      payload.dispose();
    }
  }

  static void validatePin(String pin) {
    if (pin.length < 4 || pin.length > 16) {
      throw const FormatException('The Yandex PIN must be 4–16 digits.');
    }
    _validatePinChars(pin);
  }

  static void _validatePinChars(String pin) {
    for (var i = 0; i < pin.length; i++) {
      final unit = pin.codeUnitAt(i);
      if (unit < 0x30 || unit > 0x39) {
        throw const FormatException('The Yandex PIN must contain digits only.');
      }
    }
  }

  static int _pow26(int n) {
    var result = 1;
    for (var i = 0; i < n; i++) {
      result *= 26;
    }
    return result;
  }
}

/// Validated Yandex payload: retains the original blob (per plan) and the
/// extracted 16-byte key. Call [dispose] to wipe key material.
class YaotpPayload {
  YaotpPayload._({
    required this.decoded,
    required this.key,
    required this.pinLength,
  });

  final Uint8List decoded;
  final Uint8List key;
  final int pinLength;

  static YaotpPayload parse(String base32Secret) {
    final trimmed = base32Secret.trim().replaceAll(RegExp(r'\s+'), '');
    if (trimmed.isEmpty) {
      throw const FormatException('The Yandex payload is empty.');
    }
    final Uint8List decoded;
    try {
      decoded = Base32Codec.decode(trimmed.toUpperCase());
    } on FormatException {
      throw const FormatException(
        'The Yandex payload is not valid Base32.',
      );
    }
    try {
      // A raw export is exactly the 16-byte key, with no checksum/PIN metadata.
      // Never fall back to this path for a malformed full enrollment payload.
      if (decoded.length == 16) {
        return YaotpPayload._(
          decoded: decoded,
          key: Uint8List.fromList(decoded),
          pinLength: 0,
        );
      }
      if (decoded.length < 26) {
        throw const FormatException(
          'The Yandex payload is too short.',
        );
      }
      if (!_checksumIsValid(decoded)) {
        throw const FormatException(
          'The Yandex payload failed validation.',
        );
      }
      final pinLength = (decoded[decoded.length - 2] >> 4) + 1;
      final key = Uint8List.fromList(
        decoded.sublist(decoded.length - 26, decoded.length - 26 + 16),
      );
      return YaotpPayload._(
        decoded: decoded,
        key: key,
        pinLength: pinLength,
      );
    } catch (_) {
      decoded.fillRange(0, decoded.length, 0);
      rethrow;
    }
  }

  void requirePinLength(int actual) {
    if (pinLength != 0 && actual != pinLength) {
      throw const FormatException(
        'The Yandex PIN length does not match the payload.',
      );
    }
  }

  void dispose() {
    decoded.fillRange(0, decoded.length, 0);
    key.fillRange(0, key.length, 0);
  }

  // CRC-13 over decoded bytes except the trailing 12 checksum bits.
  // Polynomial 0b1_1000_1111_0011; checksum = low 4 bits of byte len-2
  // followed by byte len-1. Reimplemented from the documented layout
  // (no implementation code copied). All arithmetic is masked to 16 bits
  // to match the reference's unsigned-16-bit accumulator semantics.
  static bool _checksumIsValid(Uint8List input) {
    // 0b1_1000_1111_0011 (13 bits).
    const poly = 0x18F3;
    final checksumOrig =
        ((input[input.length - 2] & 0x0F) << 8) | input[input.length - 1];
    var accum = 0;
    var accumBits = 0;
    var total = input.length * 8 - 12;
    var index = 0;
    var avail = 8;
    while (total > 0) {
      var required = 13 - accumBits;
      if (total < required) required = total;
      while (required > 0) {
        final mask = (1 << avail) - 1;
        final cur = input[index] & mask;
        final take = required > avail ? avail : required;
        final shifted = cur >> (avail - take);
        accum = ((accum << take) | shifted) & 0xFFFF;
        total -= take;
        required -= take;
        avail -= take;
        accumBits += take;
        if (avail == 0) {
          index++;
          avail = 8;
        }
      }
      if (accumBits == 13) accum = (accum ^ poly) & 0xFFFF;
      accumBits = 16 - _leadingZeros16(accum);
    }
    return accum == checksumOrig;
  }

  static int _leadingZeros16(int value) {
    if (value == 0) return 16;
    var n = 0;
    var v = value;
    if ((v & 0xFF00) == 0) {
      n += 8;
      v <<= 8;
    }
    if ((v & 0xF000) == 0) {
      n += 4;
      v <<= 4;
    }
    if ((v & 0xC000) == 0) {
      n += 2;
      v <<= 2;
    }
    if ((v & 0x8000) == 0) n++;
    return n;
  }
}
