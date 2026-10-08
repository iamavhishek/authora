import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/account_summary.dart';

/// Editable metadata and immutable configuration, without secrets or PINs.
class AccountEditorDetails {
  const AccountEditorDetails({
    required this.summary,
    required this.config,
    required this.iconSlug,
  });

  factory AccountEditorDetails.fromAccount(AuthenticatorAccount account) =>
      AccountEditorDetails(
        summary: AccountSummary.fromAccount(account),
        config: account.config,
        iconSlug: account.iconSlug,
      );

  final AccountSummary summary;
  final AuthenticatorConfig config;
  final String iconSlug;
  String get id => summary.id;
  String get issuer => summary.issuer;
  String get label => summary.label;
  String get kind => summary.kind;
  List<String> get tags => summary.tags;
  String get notes => summary.notes;
}
