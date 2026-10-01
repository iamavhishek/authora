import 'package:otp/otp.dart';

import 'package:auth_app/domain/models/auth_account.dart';

class TotpService {
  const TotpService();
  AuthAccount parseUri(String rawUri) {
    final uri = Uri.parse(rawUri.trim());
    if (uri.scheme != 'otpauth' || uri.host != 'totp') {
      throw const FormatException('Only TOTP QR codes are supported.');
    }
    final secret = uri.queryParameters['secret']?.replaceAll(' ', '');
    if (secret == null || secret.isEmpty) {
      throw const FormatException('This code does not contain a secret.');
    }
    final decodedLabel = Uri.decodeComponent(uri.pathSegments.join('/'));
    final separator = decodedLabel.indexOf(':');
    final issuer =
        uri.queryParameters['issuer'] ??
        (separator > 0 ? decodedLabel.substring(0, separator) : '');
    final label = separator > 0
        ? decodedLabel.substring(separator + 1)
        : decodedLabel;
    final digits = int.tryParse(uri.queryParameters['digits'] ?? '') ?? 6;
    final period = int.tryParse(uri.queryParameters['period'] ?? '') ?? 30;
    final algorithm = (uri.queryParameters['algorithm'] ?? 'SHA1')
        .toUpperCase();
    if (issuer.trim().isEmpty || label.trim().isEmpty) {
      throw const FormatException('Issuer and account name are required.');
    }
    if (digits != 6 && digits != 8) {
      throw const FormatException('Only 6 or 8 digit codes are supported.');
    }
    return AuthAccount(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      issuer: issuer.trim(),
      label: label.trim(),
      secret: secret.toUpperCase(),
      digits: digits,
      period: period,
      algorithm: algorithm,
    );
  }

  String generate(AuthAccount account, DateTime now) =>
      OTP.generateTOTPCodeString(
        account.secret,
        now.millisecondsSinceEpoch,
        length: account.digits,
        interval: account.period,
        algorithm: switch (account.algorithm.toUpperCase()) {
          'SHA256' => Algorithm.SHA256,
          'SHA512' => Algorithm.SHA512,
          _ => Algorithm.SHA1,
        },
        isGoogle: true,
      );
}
