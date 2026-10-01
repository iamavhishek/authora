import 'package:auth_app/domain/models/hash_algorithm.dart';

/// Typed per-kind configuration for an [AuthenticatorAccount].
///
/// This is a hand-written sealed union (no code generation) so the vault
/// payload stays explicit and every new kind forces an exhaustive-switch
/// update at call sites.
sealed class AuthenticatorConfig {
  const AuthenticatorConfig();

  String get type;

  Map<String, dynamic> toJson();

  static AuthenticatorConfig fromJson(Map<String, dynamic> json) {
    final type = json['type'];
    if (type is! String) {
      throw const FormatException('Missing authenticator config type.');
    }
    switch (type) {
      case 'totp':
        return TotpConfig.fromJson(json);
      case 'hotp':
        return HotpConfig.fromJson(json);
      case 'steam':
        return SteamConfig.fromJson(json);
      case 'motp':
        return MotpConfig.fromJson(json);
      case 'yaotp':
        return YaotpConfig.fromJson(json);
      default:
        throw FormatException('Unsupported authenticator type "$type".');
    }
  }
}

class TotpConfig extends AuthenticatorConfig {
  const TotpConfig({
    required this.algorithm,
    required this.digits,
    required this.periodSeconds,
  });

  final HashAlgorithm algorithm;
  final int digits;
  final int periodSeconds;

  @override
  String get type => 'totp';

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'algorithm': algorithm.wireName,
    'digits': digits,
    'periodSeconds': periodSeconds,
  };

  static TotpConfig fromJson(Map<String, dynamic> json) {
    final algorithm = json['algorithm'];
    final digits = json['digits'];
    final period = json['periodSeconds'] ?? json['period'];
    if (algorithm is! String || digits is! int || period is! int) {
      throw const FormatException('Invalid TOTP configuration.');
    }
    return TotpConfig(
      algorithm: HashAlgorithm.fromWireName(algorithm),
      digits: digits,
      periodSeconds: period,
    );
  }
}

class HotpConfig extends AuthenticatorConfig {
  const HotpConfig({
    required this.algorithm,
    required this.digits,
    required this.counter,
  });

  final HashAlgorithm algorithm;
  final int digits;
  final int counter;

  @override
  String get type => 'hotp';

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'algorithm': algorithm.wireName,
    'digits': digits,
    'counter': counter,
  };

  static HotpConfig fromJson(Map<String, dynamic> json) {
    final algorithm = json['algorithm'];
    final digits = json['digits'];
    final counter = json['counter'];
    if (algorithm is! String || digits is! int || counter is! int) {
      throw const FormatException('Invalid HOTP configuration.');
    }
    return HotpConfig(
      algorithm: HashAlgorithm.fromWireName(algorithm),
      digits: digits,
      counter: counter,
    );
  }
}

class SteamConfig extends AuthenticatorConfig {
  const SteamConfig({this.periodSeconds = 30});

  final int periodSeconds;

  @override
  String get type => 'steam';

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'periodSeconds': periodSeconds,
  };

  static SteamConfig fromJson(Map<String, dynamic> json) {
    final period = json['periodSeconds'];
    if (period == null) return const SteamConfig();
    if (period is! int) throw const FormatException('Invalid Steam config.');
    return SteamConfig(periodSeconds: period);
  }
}

enum MotpPinPolicy { askEveryTime, stored }

class MotpConfig extends AuthenticatorConfig {
  const MotpConfig({
    this.periodSeconds = 10,
    required this.pinPolicy,
    this.hasStoredPin = false,
  });

  final int periodSeconds;
  final MotpPinPolicy pinPolicy;
  final bool hasStoredPin;

  @override
  String get type => 'motp';

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'periodSeconds': periodSeconds,
    'pinPolicy': pinPolicy.name,
    'hasStoredPin': hasStoredPin,
  };

  static MotpConfig fromJson(Map<String, dynamic> json) {
    final period = (json['periodSeconds'] as num?)?.toInt() ?? 10;
    final policyRaw = json['pinPolicy'] as String? ?? 'askEveryTime';
    final policy = MotpPinPolicy.values.firstWhere(
      (v) => v.name == policyRaw,
      orElse: () => MotpPinPolicy.askEveryTime,
    );
    return MotpConfig(
      periodSeconds: period,
      pinPolicy: policy,
      hasStoredPin: json['hasStoredPin'] == true,
    );
  }
}

class YaotpConfig extends AuthenticatorConfig {
  const YaotpConfig({required this.pinLength, this.periodSeconds = 30});

  final int pinLength;
  final int periodSeconds;

  @override
  String get type => 'yaotp';

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'pinLength': pinLength,
    'periodSeconds': periodSeconds,
  };

  static YaotpConfig fromJson(Map<String, dynamic> json) {
    final pinLength = json['pinLength'];
    final period = (json['periodSeconds'] as num?)?.toInt() ?? 30;
    if (pinLength is! int) throw const FormatException('Invalid YAOTP config.');
    return YaotpConfig(pinLength: pinLength, periodSeconds: period);
  }
}
