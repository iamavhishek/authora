import 'package:flutter/material.dart';
import 'package:auth_app/ui/features/transfer/views/transfer_password_dialog.dart';

class VaultPasswordSetupScreen extends StatelessWidget {
  const VaultPasswordSetupScreen({super.key});
  @override
  Widget build(BuildContext context) => const TransferPasswordDialog(
    creating: true,
    vault: true,
    fullScreen: true,
  );
}
