import '../../domain/models/auth_account.dart';
import '../../domain/models/auth_code.dart';
import '../services/secure_account_store.dart';
import '../services/totp_service.dart';

class AuthenticatorRepository {
  AuthenticatorRepository({required this.store, required this.totpService});
  final SecureAccountStore store;
  final TotpService totpService;
  Future<List<AuthAccount>> loadAccounts() => store.read();
  Future<void> saveAccounts(List<AuthAccount> accounts) =>
      store.write(accounts);
  AuthAccount accountFromUri(String uri) => totpService.parseUri(uri);
  AuthCode codeFor(AuthAccount account, DateTime now) =>
      AuthCode(account: account, code: totpService.generate(account, now));
}
