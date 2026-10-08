import 'package:auth_app/domain/models/authenticator_config.dart';

/// Versioned account model for the v2 encrypted vault.
///
/// Secrets are intentionally redacted from [toString] so logs, crash reports,
/// and BLoC event output never carry key material.
class AuthenticatorAccount {
  const AuthenticatorAccount({
    required this.id,
    required this.issuer,
    required this.label,
    required this.secret,
    required this.config,
    this.schemaVersion = AuthenticatorAccount.currentSchemaVersion,
    this.createdAt,
    this.deletedAt,
    this.storedPin,
    this.tags = const [],
    this.notes = '',
    this.iconSlug = '',
  });

  static const int currentSchemaVersion = 2;

  final int schemaVersion;
  final String id;
  final String issuer;
  final String label;

  /// Stored in the representation required by the account kind:
  /// Base32 for TOTP/HOTP/Steam, raw init-secret text for mOTP,
  /// original Yandex payload for YAOTP.
  final String secret;
  final AuthenticatorConfig config;
  final DateTime? createdAt;
  final DateTime? deletedAt;

  /// Optional stored legacy PIN (mOTP/YAOTP only), kept exclusively inside
  /// the encrypted vault. Storing it means possession of the unlocked vault
  /// is sufficient to generate codes — callers must warn and authenticate
  /// before setting it. Never logged or exposed in UI state.
  final String? storedPin;
  final List<String> tags;
  final String notes;
  final String iconSlug;

  String get kind => config.type;

  AuthenticatorAccount copyWith({
    String? id,
    String? issuer,
    String? label,
    String? secret,
    AuthenticatorConfig? config,
    DateTime? createdAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    String? storedPin,
    bool clearStoredPin = false,
    List<String>? tags,
    String? notes,
    String? iconSlug,
  }) => AuthenticatorAccount(
    id: id ?? this.id,
    issuer: issuer ?? this.issuer,
    label: label ?? this.label,
    secret: secret ?? this.secret,
    config: config ?? this.config,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    storedPin: clearStoredPin ? null : (storedPin ?? this.storedPin),
    tags: List.unmodifiable(tags ?? this.tags),
    notes: notes ?? this.notes,
    iconSlug: iconSlug ?? this.iconSlug,
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'id': id,
    'issuer': issuer,
    'label': label,
    'secret': secret,
    'config': config.toJson(),
    'createdAt': createdAt?.toIso8601String(),
    'deletedAt': deletedAt?.toIso8601String(),
    if (storedPin != null) 'storedPin': storedPin,
    'tags': tags,
    'notes': notes,
    'iconSlug': iconSlug,
  };

  static AuthenticatorAccount fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final issuer = json['issuer'];
    final label = json['label'];
    final secret = json['secret'];
    final configJson = json['config'];
    if (id is! String ||
        issuer is! String ||
        label is! String ||
        secret is! String ||
        configJson is! Map) {
      throw const FormatException('Invalid authenticator account entry.');
    }
    DateTime? parseDate(Object? raw) {
      if (raw == null) return null;
      if (raw is! String) throw const FormatException('Invalid date.');
      return DateTime.parse(raw);
    }

    final storedPin = json['storedPin'];
    final tags = json['tags'] ?? <String>[];
    final notes = json['notes'] ?? '';
    final iconSlug = json['iconSlug'] ?? '';
    if (iconSlug is! String) {
      throw const FormatException('Invalid account icon.');
    }
    if (tags is! List ||
        tags.any((tag) => tag is! String) ||
        notes is! String) {
      throw const FormatException('Invalid account metadata.');
    }
    if (storedPin != null && storedPin is! String) {
      throw const FormatException('Invalid authenticator account entry.');
    }

    return AuthenticatorAccount(
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 2,
      id: id,
      issuer: issuer,
      label: label,
      secret: secret,
      config: AuthenticatorConfig.fromJson(
        Map<String, dynamic>.from(configJson),
      ),
      createdAt: parseDate(json['createdAt']),
      deletedAt: parseDate(json['deletedAt']),
      storedPin: storedPin as String?,
      tags: List<String>.unmodifiable(tags.cast<String>()),
      notes: notes,
      iconSlug: iconSlug,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuthenticatorAccount &&
          other.id == id &&
          other.issuer == issuer &&
          other.label == label &&
          other.secret == secret &&
          other.schemaVersion == schemaVersion &&
          other.createdAt == createdAt &&
          other.deletedAt == deletedAt &&
          other.storedPin == storedPin &&
          other.notes == notes &&
          other.iconSlug == iconSlug &&
          other.tags.length == tags.length &&
          Iterable<int>.generate(tags.length)
              .every((i) => other.tags[i] == tags[i]) &&
          _configEquals(other.config, config));

  @override
  int get hashCode => Object.hash(
    id,
    issuer,
    label,
    secret,
    schemaVersion,
    createdAt,
    deletedAt,
    config.type,
  );

  @override
  String toString() =>
      'AuthenticatorAccount(id: $id, issuer: $issuer, '
      'label: $label, kind: $kind, config: ${config.type}, '
      'deletedAt: $deletedAt)';

  static bool _configEquals(AuthenticatorConfig a, AuthenticatorConfig b) {
    if (a.runtimeType != b.runtimeType) return false;
    return a.toJson().toString() == b.toJson().toString();
  }
}
