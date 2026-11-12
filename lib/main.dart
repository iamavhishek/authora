import 'package:authora/app.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/account_access_guard.dart';
import 'package:authora/data/services/account_vault_cipher.dart';
import 'package:authora/data/services/enrollment_parser.dart';
import 'package:authora/data/services/secure_account_store.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:authora/data/services/sqlcipher_account_vault.dart';
import 'package:authora/domain/use_cases/generate_auth_code.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final accessGuard = AccountAccessGuard();
  final nativeInteractionTracker = NativeInteractionTracker();
  final accountStore = SecureAccountStore(
    accessGuard,
    sqlCipherVault: SqlCipherAccountVault.supported
        ? SqlCipherAccountVault()
        : null,
    vaultCipher: AccountVaultCipher(
      nativeInteractionTracker: nativeInteractionTracker,
    ),
  );
  runApp(
    AuthoraApp(
      accountAccessGuard: accessGuard,
      nativeInteractionTracker: nativeInteractionTracker,
      authenticatorRepository: AuthenticatorRepository(
        store: accountStore,
        enrollmentParser: const EnrollmentParser(),
        generateAuthCode: const GenerateAuthCode(),
      ),
      securityRepository: SecurityRepository(
        SecurityService(
          nativeInteractionTracker: nativeInteractionTracker,
          accountStore: accountStore,
        ),
      ),
    ),
  );
}
