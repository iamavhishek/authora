import 'package:flutter/material.dart';

import 'package:auth_app/app.dart';
import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:auth_app/data/services/account_vault_cipher.dart';
import 'package:auth_app/data/services/enrollment_parser.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/data/services/security_service.dart';
import 'package:auth_app/data/services/sqlcipher_account_vault.dart';
import 'package:auth_app/domain/use_cases/generate_auth_code.dart';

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
