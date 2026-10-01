import 'package:auth_app/data/services/otp/hotp_engine.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';

/// RFC 6238 TOTP engine (T0 = 0).
class TotpEngine {
  const TotpEngine({this._hotp = const HotpEngine()});
  final HotpEngine _hotp;

  String generate({
    required String base32Secret,
    required DateTime now,
    required HashAlgorithm algorithm,
    required int digits,
    required int periodSeconds,
  }) {
    if (periodSeconds <= 0) {
      throw const FormatException('Invalid TOTP period.');
    }
    final unixSeconds = now.toUtc().millisecondsSinceEpoch ~/ 1000;
    final counter = unixSeconds ~/ periodSeconds;
    return _hotp.generateWithBase32(
      secret: base32Secret,
      counter: counter,
      algorithm: algorithm,
      digits: digits,
    );
  }

  int counterFor(DateTime now, int periodSeconds) =>
      (now.toUtc().millisecondsSinceEpoch ~/ 1000) ~/ periodSeconds;

  DateTime nextBoundary(DateTime now, int periodSeconds) {
    final millis = now.toUtc().millisecondsSinceEpoch;
    final periodMillis = periodSeconds * 1000;
    final elapsed = millis % periodMillis;
    return DateTime.fromMillisecondsSinceEpoch(
      millis - elapsed + periodMillis,
      isUtc: true,
    );
  }
}
