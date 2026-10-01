import 'package:flutter/material.dart';

import 'package:auth_app/app.dart';
import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/data/services/security_service.dart';
import 'package:auth_app/data/services/totp_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    AuthlyApp(
      authenticatorRepository: AuthenticatorRepository(
        store: const SecureAccountStore(),
        totpService: const TotpService(),
      ),
      securityRepository: SecurityRepository(SecurityService()),
    ),
  );
}
