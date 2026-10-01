import 'package:flutter/material.dart';

import 'ui/core/app_theme.dart';
import 'ui/features/home/view_models/authenticator_view_model.dart';
import 'ui/features/home/views/home_screen.dart';
import 'ui/features/security/view_models/security_view_model.dart';
import 'ui/features/security/views/security_gate.dart';

class AuthlyApp extends StatelessWidget {
  const AuthlyApp({
    super.key,
    required this.viewModel,
    required this.securityViewModel,
  });
  final AuthenticatorViewModel viewModel;
  final SecurityViewModel securityViewModel;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Authly',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    home: SecurityGate(
      viewModel: securityViewModel,
      child: HomeScreen(
        viewModel: viewModel,
        securityViewModel: securityViewModel,
      ),
    ),
  );
}
