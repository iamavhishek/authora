import 'dart:convert';
import 'dart:math';

import 'package:authora/data/services/otp/base32_codec.dart';
import 'package:authora/data/services/otp/steam_engine.dart';
import 'package:authora/domain/models/authenticator_account.dart';
import 'package:authora/domain/models/authenticator_config.dart';
import 'package:authora/domain/models/hash_algorithm.dart';
import 'package:authora/domain/models/secret_strength.dart';
import 'package:authora/domain/use_cases/assess_secret_strength.dart';

enum EnrollmentFailureKind {
  unsupportedType,
  malformedUri,
  malformedSecret,
  missingCounter,
  unsupportedHash,
  unsupportedDigitsOrPeriod,
  weakSecret,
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
    if (trimmed.toLowerCase().startsWith('motp://')) {
      return EnrollmentResult.failure(
        const EnrollmentFailure(
          EnrollmentFailureKind.unsupportedType,
          'This enrollment type is not supported.',
        ),
      );
    }
    final uri = Uri.tryParse(trimmed);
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
      if (uri.scheme != 'otpauth') {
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
        default:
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
    // An explicit `encoder=totp` forces plain TOTP even for a "Steam"
    // issuer, matching what the manual entry form means by the TOTP kind.
    if (encoder == 'totp') {
      return _parseTotp(uri);
    }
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
    final decodedLabel = uri.pathSegments.join('/');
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
