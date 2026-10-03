import 'package:auth_app/domain/models/authenticator_account.dart';

/// Safe list-view model for trashed accounts. Carries no secrets or PINs.
class AccountSummary {
  const AccountSummary({
    required this.id,
    required this.issuer,
    required this.label,
    required this.kind,
    this.deletedAt,
    this.tags = const [],
    this.notes = '',
  });

  factory AccountSummary.fromAccount(AuthenticatorAccount account) =>
      AccountSummary(
        id: account.id,
        issuer: account.issuer,
        label: account.label,
        kind: account.kind,
        deletedAt: account.deletedAt,
        tags: account.tags,
        notes: account.notes,
      );

  final String id;
  final String issuer;
  final String label;
  final String kind;
  final DateTime? deletedAt;
  final List<String> tags;
  final String notes;

  @override
  String toString() =>
      'AccountSummary(id: $id, issuer: $issuer, label: $label, kind: $kind)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountSummary &&
          other.id == id &&
          other.issuer == issuer &&
          other.label == label &&
          other.kind == kind &&
          other.notes == notes &&
          other.tags.length == tags.length &&
          Iterable<int>.generate(tags.length)
              .every((i) => other.tags[i] == tags[i]) &&
          other.deletedAt == deletedAt);

  @override
  int get hashCode => Object.hash(
    id,
    issuer,
    label,
    kind,
    deletedAt,
    notes,
    Object.hashAll(tags),
  );
}
