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

  bool get isLegacy => legacyMessage != null;

  String get kindLabel => switch (kind) {
    'totp' => 'Time-based (TOTP)',
    'hotp' => 'Counter-based (HOTP)',
    'steam' => 'Steam Guard',
    'motp' => 'Mobile-OTP (Legacy)',
    'yaotp' => 'Yandex Key (Legacy)',
    _ => kind,
  };

  @override
  String toString() =>
      'EnrollmentPreview(issuer: $issuer, label: $label, kind: $kind)';
}
