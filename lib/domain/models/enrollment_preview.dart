/// Safe enrollment preview for the review screen.
/// Carries no secrets or PINs — only display metadata and warnings.
class EnrollmentPreview {
  const EnrollmentPreview({
    required this.issuer,
    required this.label,
    required this.kind,
    this.algorithm,
    this.digits,
    this.periodSeconds,
    this.counter,
    this.strengthMessage,
    required this.requiresWeakConfirmation,
    this.legacyMessage,
    this.existingAccountId,
    this.existingInTrash = false,
  });

  final String issuer;
  final String label;
  final String kind;
  final String? algorithm;
  final int? digits;
  final int? periodSeconds;
  final int? counter;
  final String? strengthMessage;
  final bool requiresWeakConfirmation;
  final String? legacyMessage;

  /// Id of an account that already holds this exact credential, if any.
  final String? existingAccountId;

  /// Whether that existing account is in Trash (and can be restored).
  final bool existingInTrash;

  bool get alreadyExists => existingAccountId != null;

  EnrollmentPreview withExisting({
    required String id,
    required bool inTrash,
  }) => EnrollmentPreview(
    issuer: issuer,
    label: label,
    kind: kind,
    algorithm: algorithm,
    digits: digits,
    periodSeconds: periodSeconds,
    counter: counter,
    strengthMessage: strengthMessage,
    requiresWeakConfirmation: requiresWeakConfirmation,
    legacyMessage: legacyMessage,
    existingAccountId: id,
    existingInTrash: inTrash,
  );

  bool get isLegacy => legacyMessage != null;

  String get kindLabel => switch (kind) {
    'totp' => 'Time-based (TOTP)',
    'hotp' => 'Counter-based (HOTP)',
    'steam' => 'Steam Guard',
    _ => kind,
  };

  @override
  String toString() =>
      'EnrollmentPreview(issuer: $issuer, label: $label, kind: $kind)';
}
