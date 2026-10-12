import 'package:auth_app/domain/models/authenticator_account.dart';

enum TransferFormat {
  authora('authora', 'application/vnd.authora.backup'),
  json('json', 'application/json'),
  sql('sql', 'application/sql'),
  txt('txt', 'text/plain'),
  html('html', 'text/html');

  const TransferFormat(this.extension, this.mimeType);
  final String extension;
  final String mimeType;
}

class AccountTransfer {
  AccountTransfer(List<AuthenticatorAccount> accounts, List<String> tags)
    : accounts = List.unmodifiable(accounts),
      tags = List.unmodifiable(tags);

  final List<AuthenticatorAccount> accounts;
  final List<String> tags;

  @override
  String toString() => 'AccountTransfer(redacted)';
}
