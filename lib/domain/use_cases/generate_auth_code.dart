import 'package:auth_app/data/services/otp/otp_engine.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/generated_code.dart';

/// Pure use case: generate a display code for [account] at [now].
class GenerateAuthCode {
  const GenerateAuthCode({
    this._registry = const OtpEngineRegistry(),
  });
  final OtpEngineRegistry _registry;

  GeneratedCode call(
    AuthenticatorAccount account, {
    required DateTime now,
    String? pin,
    int? counterOverride,
  }) => _registry.generate(
    account: account,
    now: now,
    pin: pin,
    counterOverride: counterOverride,
  );
}
