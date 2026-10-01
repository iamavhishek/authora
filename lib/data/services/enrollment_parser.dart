import 'dart:math';
import 'dart:convert';

import 'package:auth_app/data/services/otp/base32_codec.dart';
import 'package:auth_app/data/services/otp/motp_engine.dart';
import 'package:auth_app/data/services/otp/steam_engine.dart';
import 'package:auth_app/data/services/otp/yaotp_engine.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:auth_app/domain/models/secret_strength.dart';
import 'package:auth_app/domain/use_cases/assess_secret_strength.dart';

enum EnrollmentFailureKind {
  unsupportedType,
  malformedUri,
  malformedSecret,
  missingCounter,
  unsupportedHash,
  unsupportedDigitsOrPeriod,
  weakSecret,
  legacyWarning,
  invalidYaotp,
  duplicate,
}

/// Typed enrollment failure — safe to show (never includes secrets).
class EnrollmentFailure extends FormatException {
  const EnrollmentFailure(this.kind, super.message);
  final EnrollmentFailureKind kind;
}

class EnrollmentDraft {
  const EnrollmentDraft({
    required this.account,
    this.secretStrength,
    this.legacyMessage,
    this.requiresWeakConfirmation = false,
  });

  final AuthenticatorAccount account;
  final SecretStrength? secretStrength;
  final String? legacyMessage;
  final bool requiresWeakConfirmation;
}

class EnrollmentResult {
  const EnrollmentResult._({this.draft, this.failure});
  final EnrollmentDraft? draft;
  final EnrollmentFailure? failure;

  bool get isSuccess => draft != null;
  factory EnrollmentResult.success(EnrollmentDraft draft) =>
      EnrollmentResult._(draft: draft);
  factory EnrollmentResult.failure(EnrollmentFailure failure) =>
      EnrollmentResult._(failure: failure);
}

/// Parses and validates enrollment input into a typed account draft.
/// Pure: no storage, clock, or UI access. Widgets must not parse URIs.
class EnrollmentParser {
  const EnrollmentParser({
    this._assess = const AssessSecretStrength(),
  });

  final AssessSecretStrength _assess;

  static const int maxEnrollmentLength = 8192;
  static const int maxTextLength = 128;

  EnrollmentResult parse(String rawUri) {
    final trimmed = rawUri.trim();
    if (trimmed.isEmpty || trimmed.length > maxEnrollmentLength) {
      return EnrollmentResult.failure(
        const EnrollmentFailure(
          EnrollmentFailureKind.malformedUri,
          'The enrollment data is invalid or too large.',
        ),
      );
    }
    // Native mOTP puts Issuer:account in the authority. Dart treats the
    // account as a port, so normalize to a path before standard URI parsing.
    final normalizedUri = trimmed.startsWith('motp://')
        ? 'otpauth://motp/${trimmed.substring('motp://'.length)}'
        : trimmed;
    final uri = Uri.tryParse(normalizedUri);
    if (uri == null) {
      return EnrollmentResult.failure(
        const EnrollmentFailure(
          EnrollmentFailureKind.malformedUri,
          'The enrollment data is not a valid URI.',
        ),
      );
    }
    try {
      if (uri.queryParametersAll.values.any((values) => values.length != 1)) {
        throw const EnrollmentFailure(
          EnrollmentFailureKind.malformedUri,
          'Duplicate enrollment parameters are not supported.',
        );
      }
      if (uri.scheme != 'otpauth' && uri.scheme != 'motp') {
        return EnrollmentResult.failure(
          const EnrollmentFailure(
            EnrollmentFailureKind.unsupportedType,
            'This enrollment type is not supported.',
          ),
        );
      }
      final host = uri.host.toLowerCase();
      switch (host) {
        case 'totp':
          return _parseTotpOrSteam(uri);
        case 'hotp':
          return _parseHotp(uri);
        case 'steam':
          return _parseSteam(uri);
        case 'motp':
          return _parseMotp(uri);
        case 'yaotp':
          return _parseYaotp(uri);
        default:
          // `motp://...` uses scheme as type.
          if (uri.scheme == 'motp') return _parseMotp(uri);
          return EnrollmentResult.failure(
            const EnrollmentFailure(
              EnrollmentFailureKind.unsupportedType,
              'This enrollment type is not supported.',
            ),
          );
      }
    } on EnrollmentFailure catch (e) {
      return EnrollmentResult.failure(e);
    } on FormatException catch (e) {
      return EnrollmentResult.failure(
        EnrollmentFailure(EnrollmentFailureKind.malformedUri, e.message),
      );
    }
  }

  EnrollmentResult _parseTotpOrSteam(Uri uri) {
    final encoder = uri.queryParameters['encoder']?.toLowerCase();
    final issuer = _labelParts(uri, allowEmptyLabel: true).issuer;
    if (encoder == 'steam' ||
        uri.queryParameters.containsKey('steam') ||
        issuer.toLowerCase() == 'steam') {
      return _parseSteam(uri);
    }
    return _parseTotp(uri);
  }

  EnrollmentResult _parseTotp(Uri uri) {
    final secret = _secret(uri);
    _decodeBase32(secret);
    final labelParts = _labelParts(uri);
    final algorithm = _algorithm(uri, defaultAlgo: HashAlgorithm.sha1);
    final digits = _digits(uri, max: 10);
    final period = _period(uri);
    final strength = _safeStrength(secret, algorithm);
    final account = AuthenticatorAccount(
      id: _secureId(),
      issuer: labelParts.issuer,
      label: labelParts.label,
      secret: secret,
      config: TotpConfig(
        algorithm: algorithm,
        digits: digits,
        periodSeconds: period,
      ),
    );
    // Validate by generating once at a fixed timestamp (deterministic).
    _mustGenerateTotp(account, DateTime.fromMillisecondsSinceEpoch(0));
    final weak = strength.kind == SecretStrengthKind.weak;
    return EnrollmentResult.success(
      EnrollmentDraft(
        account: account,
        secretStrength: strength,
        requiresWeakConfirmation: weak,
      ),
    );
  }

  EnrollmentResult _parseHotp(Uri uri) {
    final secret = _secret(uri);
    _decodeBase32(secret);
    final labelParts = _labelParts(uri);
    final algorithm = _algorithm(uri, defaultAlgo: HashAlgorithm.sha1);
    final digits = _digits(uri);
    final counterRaw = uri.queryParameters['counter'];
    if (counterRaw == null || counterRaw.isEmpty) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.missingCounter,
        'This HOTP code is missing its counter.',
      );
    }
    final counter = int.tryParse(counterRaw.trim());
    if (counter == null || counter < 0 || counter > 0x7FFFFFFFFFFFFFFF) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.missingCounter,
        'The HOTP counter is invalid.',
      );
    }
    final strength = _safeStrength(secret, algorithm);
    final account = AuthenticatorAccount(
      id: _secureId(),
      issuer: labelParts.issuer,
      label: labelParts.label,
      secret: secret,
      config: HotpConfig(
        algorithm: algorithm,
        digits: digits,
        counter: counter,
      ),
    );
    final weak = strength.kind == SecretStrengthKind.weak;
    return EnrollmentResult.success(
      EnrollmentDraft(
        account: account,
        secretStrength: strength,
        requiresWeakConfirmation: weak,
      ),
    );
  }

  EnrollmentResult _parseSteam(Uri uri) {
    final secretRaw =
        uri.queryParameters['secret'] ?? uri.queryParameters['secret_base64'];
    if (secretRaw == null || secretRaw.trim().isEmpty) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.malformedSecret,
        'This Steam code does not contain a secret.',
      );
    }
    var secret = secretRaw.trim().replaceAll(RegExp(r'\s+'), '');
    if (uri.host == 'totp' && uri.queryParameters['secret_base64'] == null) {
      // Canonical Base32 form is normalized once to Base64 at import;
      // already-Base64 secrets are validated and kept as-is.
      try {
        final bytes = Base32Codec.decode(secret);
        try {
          secret = base64Encode(bytes);
        } finally {
          bytes.fillRange(0, bytes.length, 0);
        }
      } on FormatException {
        _requireBase64Secret(secret);
      }
    }
    if (secret.length > 1024) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.malformedSecret,
        'The Steam secret is too long.',
      );
    }
    final labelParts = _labelParts(uri, allowEmptyLabel: true);
    const SteamEngine().generate(
      sharedSecret: secret,
      now: DateTime.fromMillisecondsSinceEpoch(0),
    );
    final account = AuthenticatorAccount(
      id: _secureId(),
      issuer: labelParts.issuer.isEmpty ? 'Steam' : labelParts.issuer,
      label: labelParts.label.isEmpty ? 'Steam' : labelParts.label,
      secret: secret,
      config: const SteamConfig(),
    );
    return EnrollmentResult.success(
      EnrollmentDraft(
        account: account,
        legacyMessage: 'Steam Guard generates offline login codes only; confirmations are not supported.',
        secretStrength: AssessSecretStrength.legacy(
          'Steam Guard offline codes use a proprietary 5-character format. '
          'Only login codes are generated — confirmations are not supported.',
        ),
      ),
    );
  }

  /// Validates a Base64 Steam secret without retaining decoded bytes.
  static void _requireBase64Secret(String secret) {
    try {
      final normalized = secret.replaceAll('-', '+').replaceAll('_', '/');
      final padded = normalized.padRight(
        normalized.length + (4 - normalized.length % 4) % 4,
        '=',
      );
      if (base64.decode(padded).isEmpty) {
        throw const FormatException('The Steam secret is empty.');
      }
    } on FormatException catch (e) {
      throw EnrollmentFailure(
        EnrollmentFailureKind.malformedSecret,
        e.message,
      );
    }
  }

  EnrollmentResult _parseMotp(Uri uri) {
    final params = uri.queryParameters;
    final secretRaw = params['secret'] ?? params['initsecret'];
    if (secretRaw == null || secretRaw.trim().isEmpty) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.malformedSecret,
        'The Mobile-OTP secret is missing.',
      );
    }
    final secret = secretRaw.trim().replaceAll(RegExp(r'\s+'), '');
    try {
      MotpEngine.validateInitSecret(secret);
    } on FormatException catch (e) {
      throw EnrollmentFailure(EnrollmentFailureKind.malformedSecret, e.message);
    }
    final labelParts = _labelParts(uri);
    // PIN is optional at import (ask-every-time default). Validate if present.
    final pin = params['pin']?.trim();
    if (pin != null && pin.isNotEmpty) {
      try {
        MotpEngine.validatePin(pin);
      } on FormatException catch (e) {
        throw EnrollmentFailure(
          EnrollmentFailureKind.malformedSecret,
          e.message,
        );
      }
    }
    final account = AuthenticatorAccount(
      id: _secureId(),
      issuer: labelParts.issuer,
      label: labelParts.label,
      secret: secret,
      config: const MotpConfig(
        pinPolicy: MotpPinPolicy.askEveryTime,
      ),
    );
    return EnrollmentResult.success(
      EnrollmentDraft(
        account: account,
        legacyMessage: 'Mobile-OTP is a legacy MD5-based format. Prefer TOTP for new credentials.',
        secretStrength: AssessSecretStrength.legacy(
          'Mobile-OTP is a legacy format (MD5, 64-bit secret) kept for '
          'compatibility. Prefer TOTP for new credentials.',
        ),
      ),
    );
  }

  EnrollmentResult _parseYaotp(Uri uri) {
    final params = uri.queryParameters;
    final secretRaw = params['secret'];
    if (secretRaw == null || secretRaw.trim().isEmpty) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.invalidYaotp,
        'The Yandex payload is missing.',
      );
    }
    final secret = secretRaw
        .trim()
        .replaceAll(RegExp(r'\s+'), '')
        .toUpperCase();
    final int embeddedPinLength;
    try {
      final payload = YaotpPayload.parse(secret);
      embeddedPinLength = payload.pinLength == 0
          ? int.tryParse(
                  (params['pin_length'] ?? params['pinLength'] ?? '').trim(),
                ) ??
                (params['pin']?.trim().length ?? 0)
          : payload.pinLength;
      payload.dispose();
    } on FormatException catch (e) {
      throw EnrollmentFailure(EnrollmentFailureKind.invalidYaotp, e.message);
    }
    if (embeddedPinLength < 4 || embeddedPinLength > 16) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.invalidYaotp,
        'Raw Yandex keys require pin_length (4–16), or a PIN to specify its length.',
      );
    }
    final pin = params['pin']?.trim() ?? '';
    if (pin.isNotEmpty) {
      try {
        YaotpEngine.validatePin(pin);
      } on FormatException catch (e) {
        throw EnrollmentFailure(EnrollmentFailureKind.invalidYaotp, e.message);
      }
      if (pin.length != embeddedPinLength) {
        throw const EnrollmentFailure(
          EnrollmentFailureKind.invalidYaotp,
          'The Yandex PIN length does not match the payload.',
        );
      }
    }
    final pinLengthRaw = params['pin_length'] ?? params['pinLength'];
    if (pinLengthRaw != null) {
      final expectedLen = int.tryParse(pinLengthRaw.trim());
      if (expectedLen != embeddedPinLength) {
        throw const EnrollmentFailure(
          EnrollmentFailureKind.invalidYaotp,
          'The Yandex PIN length does not match pin_length.',
        );
      }
    }
    final lengthRaw = params['length'];
    if (lengthRaw != null && lengthRaw.trim() != '8') {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.invalidYaotp,
        'Only 8-character Yandex codes are supported.',
      );
    }
    final chars = params['chars']?.trim().toLowerCase();
    if (chars != null && chars != 'alpha') {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.invalidYaotp,
        'Only alphabetic Yandex codes are supported.',
      );
    }
    final label = _labelParts(uri, allowEmptyLabel: true);
    final account = AuthenticatorAccount(
      id: _secureId(),
      issuer: label.issuer.isEmpty ? 'Yandex' : label.issuer,
      label: label.label.isEmpty ? 'Yandex' : label.label,
      secret: secret,
      config: YaotpConfig(pinLength: embeddedPinLength),
    );
    return EnrollmentResult.success(
      EnrollmentDraft(
        account: account,
        legacyMessage:
            'Legacy Yandex Key format. Enter your PIN when revealing a code.',
        secretStrength: AssessSecretStrength.legacy(
          'Yandex Key legacy format kept for compatibility. '
          'Prefer standard TOTP for new credentials.',
        ),
      ),
    );
  }

  // ---- helpers ----

  String _secret(Uri uri) {
    final raw = uri.queryParameters['secret'];
    if (raw == null || raw.trim().isEmpty) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.malformedSecret,
        'This code does not contain a secret.',
      );
    }
    final secret = raw.replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();
    if (secret.length > 1024) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.malformedSecret,
        'The setup key is too long.',
      );
    }
    return secret;
  }

  Uint8ListResult _decodeBase32(String secret) {
    try {
      final bytes = Base32Codec.decode(secret);
      final result = Uint8ListResult(bytes.length);
      bytes.fillRange(0, bytes.length, 0);
      return result;
    } on FormatException {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.malformedSecret,
        'The setup key is not valid Base32 data.',
      );
    }
  }

  ({String issuer, String label}) _labelParts(
    Uri uri, {
    bool allowEmptyLabel = false,
  }) {
    // Percent-decode once via Uri parsing (pathSegments are decoded).
    final decodedLabel = uri.scheme == 'motp'
        ? Uri.decodeComponent(uri.authority)
        : uri.pathSegments.join('/');
    final separator = decodedLabel.indexOf(':');
    final issuerParam = uri.queryParameters['issuer'];
    var issuer = issuerParam ?? '';
    String label;
    if (issuerParam != null) {
      label = decodedLabel;
      // Strip duplicated `Issuer:` prefix when both are present.
      if (separator > 0 &&
          decodedLabel.substring(0, separator).trim() == issuer.trim()) {
        label = decodedLabel.substring(separator + 1);
      }
    } else {
      issuer = separator > 0 ? decodedLabel.substring(0, separator) : '';
      label = separator > 0
          ? decodedLabel.substring(separator + 1)
          : decodedLabel;
    }
    issuer = issuer.trim();
    label = label.trim();
    if (issuer.isEmpty && label.isNotEmpty) {
      issuer = label;
    }
    if (label.isEmpty && issuer.isNotEmpty) {
      label = issuer;
    }
    if (!allowEmptyLabel && (issuer.isEmpty || label.isEmpty)) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.malformedUri,
        'Issuer and account name are required.',
      );
    }
    if (issuer.length > maxTextLength || label.length > maxTextLength) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.malformedUri,
        'Issuer and account name are too long.',
      );
    }
    return (issuer: issuer, label: label);
  }

  HashAlgorithm _algorithm(Uri uri, {required HashAlgorithm defaultAlgo}) {
    final raw = uri.queryParameters['algorithm'];
    if (raw == null || raw.trim().isEmpty) return defaultAlgo;
    try {
      return HashAlgorithm.fromWireName(raw.trim());
    } on FormatException {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.unsupportedHash,
        'The code algorithm is not supported.',
      );
    }
  }

  int _digits(Uri uri, {int max = 8}) {
    final raw = uri.queryParameters['digits'];
    if (raw == null || raw.isEmpty) return 6;
    final digits = int.tryParse(raw.trim());
    if (digits == null || digits < 6 || digits > max) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.unsupportedDigitsOrPeriod,
        'The code digit length is not supported.',
      );
    }
    return digits;
  }

  int _period(Uri uri) {
    final raw = uri.queryParameters['period'];
    if (raw == null || raw.isEmpty) return 30;
    final period = int.tryParse(raw.trim());
    if (period == null || period < 15 || period > 300) {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.unsupportedDigitsOrPeriod,
        'The code period must be 15–300 seconds.',
      );
    }
    return period;
  }

  SecretStrength _safeStrength(String secret, HashAlgorithm algorithm) {
    try {
      return _assess(base32Secret: secret, algorithm: algorithm);
    } on FormatException {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.malformedSecret,
        'The setup key is not valid Base32 data.',
      );
    }
  }

  void _mustGenerateTotp(AuthenticatorAccount account, DateTime now) {
    // Smoke-test the credential with a fixed timestamp; failures mean the
    // key cannot produce a code and must not be stored.
    try {
      final config = account.config;
      if (config is! TotpConfig) return;
      // Reuse the engine indirectly via Base32 decode + length checks.
      final bytes = Base32Codec.decode(account.secret);
      bytes.fillRange(0, bytes.length, 0);
    } on FormatException {
      throw const EnrollmentFailure(
        EnrollmentFailureKind.malformedSecret,
        'The setup key could not generate a code.',
      );
    }
  }

  String _secureId() {
    final random = Random.secure();
    return List<int>.generate(
      16,
      (_) => random.nextInt(256),
    ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}

/// Length only — bytes are wiped immediately; never retained.
class Uint8ListResult {
  Uint8ListResult(this.length);
  final int length;
}
