import 'dart:typed_data';

/// Canonical RFC 4648 Base32 codec.
///
/// - Accepts upper/lowercase and ignores ASCII whitespace.
/// - Validates canonical padding (`=` only as trailing pad, total length
///   must be a multiple of 8 when padding is present).
/// - Validates trailing bits are zero (non-canonical encodings rejected).
class Base32Codec {
  static const String _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

  static final List<int> _reverse = (() {
    final table = List<int>.filled(128, -1);
    for (var i = 0; i < _alphabet.length; i++) {
      final upper = _alphabet.codeUnitAt(i);
      table[upper] = i;
      // Lowercase mapping applies to A-Z only; digits have no lowercase.
      if (upper >= 65 && upper <= 90) table[upper + 32] = i;
    }
    return table;
  })();

  static Uint8List decode(String input) {
    final cleaned = input.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.isEmpty) {
      throw const FormatException('The setup key is empty.');
    }
    if (cleaned.length > 1024) {
      throw const FormatException('The setup key is too long.');
    }
    for (var i = 0; i < cleaned.length; i++) {
      final unit = cleaned.codeUnitAt(i);
      if (unit == 61) continue; // '='
      if (unit >= 128 || _reverse[unit] < 0) {
        throw const FormatException('The setup key is not valid Base32 data.');
      }
    }
    final padIndex = cleaned.indexOf('=');
    if (padIndex != -1) {
      if (cleaned.length % 8 != 0) {
        throw const FormatException('The setup key has invalid padding.');
      }
      for (var i = padIndex; i < cleaned.length; i++) {
        if (cleaned.codeUnitAt(i) != 61) {
          throw const FormatException('The setup key has invalid padding.');
        }
      }
      final padLen = cleaned.length - padIndex;
      if (padIndex == 0 || padLen == 8) {
        throw const FormatException('The setup key has invalid padding.');
      }
      if (!(padLen == 1 ||
          padLen == 3 ||
          padLen == 4 ||
          padLen == 6 ||
          padLen == 8)) {
        // padLen 8 means all padding (empty data) — reject explicitly.
        if (!(padLen == 8 && padIndex == 0)) {
          if (padLen != 8) {
            throw const FormatException(
              'The setup key has invalid padding.',
            );
          }
        }
        if (padIndex == 0) {
          throw const FormatException('The setup key is empty.');
        }
      }
    }

    final dataChars = padIndex == -1 ? cleaned : cleaned.substring(0, padIndex);
    // Unpadded length mod 8 of 1, 3, 6 is impossible per RFC 4648.
    if (padIndex == -1) {
      final mod = dataChars.length % 8;
      if (mod == 1 || mod == 3 || mod == 6) {
        throw const FormatException('The setup key has an invalid length.');
      }
    }

    final output = <int>[];
    var buffer = 0;
    var bitsLeft = 0;
    for (var i = 0; i < dataChars.length; i++) {
      final value = _reverse[dataChars.codeUnitAt(i)];
      buffer = (buffer << 5) | value;
      bitsLeft += 5;
      if (bitsLeft >= 8) {
        bitsLeft -= 8;
        output.add((buffer >> bitsLeft) & 0xFF);
      }
    }
    // Trailing bits must be zero for a canonical encoding.
    if (bitsLeft > 0) {
      final mask = (1 << bitsLeft) - 1;
      if ((buffer & mask) != 0) {
        throw const FormatException(
          'The setup key has invalid trailing bits.',
        );
      }
    }
    return Uint8List.fromList(output);
  }

  static String encode(Uint8List bytes, {bool pad = true}) {
    if (bytes.isEmpty) return '';
    final out = StringBuffer();
    var buffer = 0;
    var bitsLeft = 0;
    for (final byte in bytes) {
      buffer = (buffer << 8) | byte;
      bitsLeft += 8;
      while (bitsLeft >= 5) {
        bitsLeft -= 5;
        out.write(_alphabet[(buffer >> bitsLeft) & 31]);
      }
    }
    if (bitsLeft > 0) {
      out.write(_alphabet[(buffer << (5 - bitsLeft)) & 31]);
    }
    if (pad) {
      while (out.length % 8 != 0) {
        out.write('=');
      }
    }
    return out.toString();
  }
}
