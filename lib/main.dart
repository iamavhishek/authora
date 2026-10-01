import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/authenticator_repository.dart';
import 'data/services/secure_account_store.dart';
import 'data/services/security_service.dart';
import 'data/services/totp_service.dart';
import 'ui/features/home/view_models/authenticator_view_model.dart';
import 'ui/features/security/view_models/security_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final viewModel = AuthenticatorViewModel(
    repository: AuthenticatorRepository(
      store: const SecureAccountStore(),
      totpService: const TotpService(),
    ),
  );
  await viewModel.initialize();
  final securityViewModel = SecurityViewModel(SecurityService());
  await securityViewModel.initialize();
  runApp(AuthlyApp(viewModel: viewModel, securityViewModel: securityViewModel));
}
