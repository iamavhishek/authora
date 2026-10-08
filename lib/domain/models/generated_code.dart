/// Safe UI-facing code model. Never carries secrets or PINs.
class GeneratedCode {
  const GeneratedCode({
    required this.accountId,
    required this.issuer,
    required this.label,
    required this.kind,
    required this.code,
    this.nextCode,
    this.counter,
    this.secondsRemaining,
    this.progress,
    this.pinRequired = false,
    this.tags = const [],
    this.iconSlug = '',
  });

  final String accountId;
  final String issuer;
  final String label;
  final String kind;
  final String code;
  final String? nextCode;
  final int? counter;
  final int? secondsRemaining;
  final double? progress;
  final bool pinRequired;
  final List<String> tags;
  final String iconSlug;

  GeneratedCode copyWith({
    String? issuer,
    String? label,
    List<String>? tags,
    String? iconSlug,
  }) => GeneratedCode(
    accountId: accountId,
    issuer: issuer ?? this.issuer,
    label: label ?? this.label,
    kind: kind,
    code: code,
    nextCode: nextCode,
    counter: counter,
    secondsRemaining: secondsRemaining,
    progress: progress,
    pinRequired: pinRequired,
    tags: tags ?? this.tags,
    iconSlug: iconSlug ?? this.iconSlug,
  );

  @override
  String toString() =>
      'GeneratedCode(accountId: $accountId, kind: $kind, '
      'counter: $counter, pinRequired: $pinRequired)';

  // Display equality: countdown position participates so time-based cards
  // re-render every tick (smooth rail), while HOTP cards (no countdown
  // fields) correctly stay silent until an explicit advance.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeneratedCode &&
          other.accountId == accountId &&
          other.issuer == issuer &&
          other.label == label &&
          other.iconSlug == iconSlug &&
          other.tags.length == tags.length &&
          Iterable<int>.generate(tags.length)
              .every((i) => other.tags[i] == tags[i]) &&
          other.code == code &&
          other.nextCode == nextCode &&
          other.counter == counter &&
          other.secondsRemaining == secondsRemaining &&
          other.pinRequired == pinRequired);

  @override
  int get hashCode => Object.hash(
    accountId,
    issuer,
    label,
    Object.hashAll(tags),
    iconSlug,
    code,
    nextCode,
    counter,
    secondsRemaining,
    pinRequired,
  );
}
