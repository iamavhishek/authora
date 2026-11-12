import 'package:authora/data/services/otp/otp_engine.dart';
import 'package:authora/domain/models/authenticator_account.dart';
import 'package:authora/domain/models/generated_code.dart';

/// Pure use case: generate a display code for [account] at [now].
class GenerateAuthCode {
  const GenerateAuthCode({
    this._registry = const OtpEngineRegistry(),
  });
  final OtpEngineRegistry _registry;

  GeneratedCode call(
    AuthenticatorAccount account, {
    required DateTime now,
    int? counterOverride,
  }) => _registry.generate(
    account: account,
    now: now,
    counterOverride: counterOverride,
  );
}
