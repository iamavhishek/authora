import 'package:crypto/crypto.dart' as crypto;

/// Historical Mobile-OTP (mOTP) compatibility engine.
///
/// step   = floor(unixSeconds / 10)
/// digest = MD5_HEX(decimal(step) + initSecret + pin)
/// code   = first 6 lowercase hex chars
///
/// mOTP is a legacy compatibility algorithm (MD5, 64-bit init secret), not a
/// recommended choice for new credentials. It is retained only so existing
/// tokens keep working.
class MotpEngine {
  const MotpEngine();

  static const int periodSeconds = 10;
  static final RegExp _pinPattern = RegExp(r'^\d{4}$');

  String generate({
    required String initSecret,
    required String pin,
    required DateTime now,
  }) {
    validateInitSecret(initSecret);
    validatePin(pin);
    final unixSeconds = now.toUtc().millisecondsSinceEpoch ~/ 1000;
    final step = unixSeconds ~/ periodSeconds;
    final preimage = '$step$initSecret$pin';
    final digest = crypto.md5.convert(_latin1(preimage)).toString();
    return digest.substring(0, 6).toLowerCase();
  }

  static void validateInitSecret(String secret) {
    if (secret.length < 16 ||
        secret.length > 1024 ||
        secret.codeUnits.any((unit) => unit < 0x21 || unit > 0x7e)) {
      throw const FormatException(
        'The Mobile-OTP secret must be 16–1024 printable ASCII characters.',
      );
    }
  }

  static void validatePin(String pin) {
    if (!_pinPattern.hasMatch(pin)) {
      throw const FormatException(
        'The Mobile-OTP PIN must be exactly 4 digits.',
      );
    }
  }

  static List<int> _latin1(String value) {
    // mOTP hashes the raw text bytes; init secrets are hex ASCII and PINs
    // are decimal digits, so Latin-1 is the faithful historical encoding.
    final out = List<int>.filled(value.length, 0);
    for (var i = 0; i < value.length; i++) {
      final unit = value.codeUnitAt(i);
      if (unit > 0xFF) {
        throw const FormatException('Invalid mOTP character.');
      }
      out[i] = unit;
    }
    return out;
  }
}
