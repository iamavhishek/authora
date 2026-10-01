import 'dart:math';

import 'package:otp/otp.dart';

import 'package:auth_app/domain/models/auth_account.dart';

class TotpService {
  const TotpService();

  static final RegExp _base32Pattern = RegExp(r'^[A-Z2-7]+=*$');
  static const int _minimumSecretLength = 8;
  static const int _maximumEnrollmentLength = 8192;
  static const int _maximumTextLength = 128;

  AuthAccount parseUri(String rawUri) {
    final trimmedUri = rawUri.trim();
    if (trimmedUri.isEmpty || trimmedUri.length > _maximumEnrollmentLength) {
      throw const FormatException(
        'The enrollment data is invalid or too large.',
      );
    }
    final uri = Uri.tryParse(trimmedUri);
    if (uri == null) {
      throw const FormatException('The enrollment data is not a valid URI.');
    }
    if (uri.scheme != 'otpauth' || uri.host != 'totp') {
      throw const FormatException('Only TOTP QR codes are supported.');
    }
    final secret = uri.queryParameters['secret']
        ?.replaceAll(RegExp(r'\s+'), '')
        .toUpperCase();
    if (secret == null || secret.isEmpty) {
      throw const FormatException('This code does not contain a secret.');
    }
    if (secret.length < _minimumSecretLength ||
        secret.length > 1024 ||
        !_base32Pattern.hasMatch(secret)) {
      throw const FormatException('The setup key is not valid Base32 data.');
    }
    final decodedLabel = uri.pathSegments.join('/');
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
    if (issuer.trim().length > _maximumTextLength ||
        label.trim().length > _maximumTextLength) {
      throw const FormatException('Issuer and account name are too long.');
    }
    if (digits != 6 && digits != 8) {
      throw const FormatException('Only 6 or 8 digit codes are supported.');
    }
    if (period < 15 || period > 300) {
      throw const FormatException('The code period must be 15–300 seconds.');
    }
    if (!const {'SHA1', 'SHA256', 'SHA512'}.contains(algorithm)) {
      throw const FormatException('The code algorithm is not supported.');
    }
    final account = AuthAccount(
      id: _secureId(),
      issuer: issuer.trim(),
      label: label.trim(),
      secret: secret,
      digits: digits,
      period: period,
      algorithm: algorithm,
    );
    try {
      generate(account, DateTime.now());
    } catch (_) {
      throw const FormatException('The setup key could not generate a code.');
    }
    return account;
  }

  String _secureId() {
    final random = Random.secure();
    return List<int>.generate(
      16,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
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
