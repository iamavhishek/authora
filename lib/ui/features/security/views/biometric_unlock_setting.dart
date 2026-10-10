import 'package:auth_app/ui/features/settings/views/setting_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:auth_app/ui/features/transfer/views/transfer_password_dialog.dart';

class BiometricUnlockSetting extends StatefulWidget {
  const BiometricUnlockSetting({super.key});
  @override
  State<BiometricUnlockSetting> createState() => _BiometricUnlockSettingState();
}

class _BiometricUnlockSettingState extends State<BiometricUnlockSetting> {
  bool _busy = false;
  Future<void> _change(bool enabled) async {
    if (_busy) return;
    final repository = context.read<SecurityRepository>();
    final query = context.read<SecurityQueryBloc>();
    setState(() => _busy = true);
    try {
      if (enabled) {
        final password = await showDialog<String>(
          context: context,
          barrierDismissible: false,
          builder: (_) => TransferPasswordDialog(
            creating: false,
            vault: true,
            verifyPassword: (password) =>
                repository.setBiometricUnlock(true, password: password),
          ),
        );
        if (password == null) return;
      } else {
        await repository.setBiometricUnlock(false);
      }
      query.add(const SecurityQueryEvent.refresh());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.transferFailed)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
        builder: (context, state) => SettingToggle(
          key: const ValueKey('biometric-vault-unlock'),
          icon: Icons.lock_open_rounded,
          color: Theme.of(context).colorScheme.primary,
          title: context.l10n.biometricVaultUnlockTitle,
          subtitle: state.appLockEnabled
              ? context.l10n.biometricVaultUnlockHint
              : context.l10n.biometricVaultUnlockUnavailable,
          value: state.biometricUnlockEnabled,
          onChanged:
              _busy || !state.appLockEnabled || !state.vaultPasswordEnabled
              ? null
              : _change,
        ),
      );
}
