import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/ui/core/design/app_status_view.dart';
import 'package:material_ui/material_ui.dart';

class VaultDecryptingScreen extends StatelessWidget {
  const VaultDecryptingScreen({super.key, this.securing = false});

  final bool securing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: !securing,
      child: Scaffold(
        body: SafeArea(
          child: AppStatusView(
            leading: const CircularProgressIndicator(),
            title: securing ? l10n.securingVault : l10n.decryptingVault,
            message: securing
                ? l10n.securingVaultHint
                : l10n.decryptingVaultHint,
          ),
        ),
      ),
    );
  }
}
