import 'package:auth_app/data/services/otp/hotp_engine.dart';
import 'package:auth_app/data/services/otp/motp_engine.dart';
import 'package:auth_app/data/services/otp/steam_engine.dart';
import 'package:auth_app/data/services/otp/totp_engine.dart';
import 'package:auth_app/data/services/otp/yaotp_engine.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/generated_code.dart';

/// Pure registry selecting the correct engine via an exhaustive switch.
/// Adding a new [AuthenticatorConfig] subtype fails compilation here.
class OtpEngineRegistry {
  const OtpEngineRegistry({
    this._hotp = const HotpEngine(),
    this._totp = const TotpEngine(),
    this._steam = const SteamEngine(),
    this._motp = const MotpEngine(),
    this._yaotp = const YaotpEngine(),
  });

  final HotpEngine _hotp;
  final TotpEngine _totp;
  final SteamEngine _steam;
  final MotpEngine _motp;
  final YaotpEngine _yaotp;

  GeneratedCode generate({
    required AuthenticatorAccount account,
    required DateTime now,
    String? pin,
    int? counterOverride,
  }) {
    final config = account.config;
    switch (config) {
      case TotpConfig(:final algorithm, :final digits, :final periodSeconds):
        final code = _totp.generate(
          base32Secret: account.secret,
          now: now,
          algorithm: algorithm,
          digits: digits,
          periodSeconds: periodSeconds,
        );
        final next = _totp.generate(
          base32Secret: account.secret,
          now: now.add(Duration(seconds: periodSeconds)),
          algorithm: algorithm,
          digits: digits,
          periodSeconds: periodSeconds,
        );
        final periodMs = periodSeconds * 1000;
        final elapsed = now.toUtc().millisecondsSinceEpoch % periodMs;
        final remaining = ((periodMs - elapsed) / 1000).ceil();
        return GeneratedCode(
          accountId: account.id,
          issuer: account.issuer,
          label: account.label,
          kind: config.type,
          code: code,
          nextCode: next,
          secondsRemaining: remaining,
          progress: remaining / periodSeconds,
        );
      case HotpConfig(:final algorithm, :final digits, :final counter):
        final counterToUse = counterOverride ?? counter;
        final code = _hotp.generateWithBase32(
          secret: account.secret,
          counter: counterToUse,
          algorithm: algorithm,
          digits: digits,
        );
        return GeneratedCode(
          accountId: account.id,
          issuer: account.issuer,
          label: account.label,
          kind: config.type,
          code: code,
          counter: counterToUse,
        );
      case SteamConfig(:final periodSeconds):
        final code = _steam.generate(
          sharedSecret: account.secret,
          now: now,
        );
        final elapsed =
            now.toUtc().millisecondsSinceEpoch % (periodSeconds * 1000);
        final remaining = (((periodSeconds * 1000 - elapsed) / 1000).ceil());
        return GeneratedCode(
          accountId: account.id,
          issuer: account.issuer,
          label: account.label,
          kind: config.type,
          code: code,
          secondsRemaining: remaining,
          progress: remaining / periodSeconds,
        );
      case MotpConfig(:final periodSeconds):
        if (pin == null || pin.isEmpty) {
          return GeneratedCode(
            accountId: account.id,
            issuer: account.issuer,
            label: account.label,
            kind: config.type,
            code: '',
            pinRequired: true,
            secondsRemaining: _remaining(now, periodSeconds),
            progress: _remaining(now, periodSeconds) / periodSeconds,
          );
        }
        final code = _motp.generate(
          initSecret: account.secret,
          pin: pin,
          now: now,
        );
        return GeneratedCode(
          accountId: account.id,
          issuer: account.issuer,
          label: account.label,
          kind: config.type,
          code: code,
          secondsRemaining: _remaining(now, periodSeconds),
          progress: _remaining(now, periodSeconds) / periodSeconds,
        );
      case YaotpConfig(:final periodSeconds, :final pinLength):
        if (pin == null || pin.isEmpty) {
          return GeneratedCode(
            accountId: account.id,
            issuer: account.issuer,
            label: account.label,
            kind: config.type,
            code: '',
            pinRequired: true,
            secondsRemaining: _remaining(now, periodSeconds),
            progress: _remaining(now, periodSeconds) / periodSeconds,
          );
        }
        if (pin.length != pinLength) {
          throw const FormatException(
            'The Yandex PIN length does not match the account.',
          );
        }
        final code = _yaotp.generate(
          base32Secret: account.secret,
          pin: pin,
          now: now,
        );
        return GeneratedCode(
          accountId: account.id,
          issuer: account.issuer,
          label: account.label,
          kind: config.type,
          code: code,
          secondsRemaining: _remaining(now, periodSeconds),
          progress: _remaining(now, periodSeconds) / periodSeconds,
        );
    }
  }

  static int _remaining(DateTime now, int periodSeconds) {
    final elapsed = now.toUtc().millisecondsSinceEpoch % (periodSeconds * 1000);
    return (((periodSeconds * 1000 - elapsed) / 1000).ceil());
  }
}
