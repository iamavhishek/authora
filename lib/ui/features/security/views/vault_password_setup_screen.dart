import 'package:authora/ui/features/transfer/views/transfer_password_dialog.dart';
import 'package:material_ui/material_ui.dart';

class VaultPasswordSetupScreen extends StatelessWidget {
  const VaultPasswordSetupScreen({super.key});
  @override
  Widget build(BuildContext context) => const TransferPasswordDialog(
    creating: true,
    vault: true,
    fullScreen: true,
  );
}
