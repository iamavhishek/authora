import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/ui/features/security/views/app_pin_dialog.dart';
import 'package:authora/ui/features/settings/views/setting_toggle.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AppPinSetting extends StatefulWidget {
  const AppPinSetting({
    super.key,
    required this.enabled,
    this.showBiometrics = true,
    this.onOpen,
  });
  final bool enabled;
  final bool showBiometrics;
  final VoidCallback? onOpen;
  @override
  State<AppPinSetting> createState() => _AppPinSettingState();
}

class _AppPinSettingState extends State<AppPinSetting> {
  bool _busy = false;

  Future<void> _manage({bool remove = false}) async {
    setState(() => _busy = true);
    try {
      final repository = context.read<SecurityRepository>();
      final protected = context.read<SecurityQueryBloc>().state.appLockEnabled;
      if ((await repository.hasAppPin() || protected) &&
          !await repository.authenticate()) {
        return;
      }
      if (!mounted) return;
      if (remove) {
        final biometrics = context
            .read<SecurityQueryBloc>()
            .state
            .biometricUnlockEnabled;
        if (!biometrics && !await repository.hasDeviceLock()) {
          if (!mounted) return;
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(context.l10n.removePinWithoutDeviceLockTitle),
              content: Text(context.l10n.removePinWithoutDeviceLockMessage),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(context.l10n.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(context.l10n.remove),
                ),
              ],
            ),
          );
          if (confirmed != true || !mounted) return;
        }
        await repository.removeAppPin();
      } else {
        final pin = await showDialog<String>(
          useRootNavigator: false,
          context: context,
          barrierDismissible: false,
          builder: (_) => const AppPinDialog(creating: true),
        );
        if (pin == null || !mounted) return;
        await repository.setAppPin(pin);
      }
      if (mounted) {
        context.read<SecurityQueryBloc>().add(
          const SecurityQueryEvent.refresh(),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.pinUnavailable)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => widget.onOpen != null
      ? SettingToggle(
          key: const ValueKey('app-pin-setting'),
          icon: LucideIcons.keyboard,
          color: Theme.of(context).colorScheme.primary,
          title: context.l10n.appPinTitle,
          subtitle: widget.enabled
              ? context.l10n.pinManageHint
              : context.l10n.pinSettingHint,
          value: widget.enabled,
          onOpen: _busy ? () {} : widget.onOpen,
          onChanged: _busy ? null : (enabled) => _manage(remove: !enabled),
        )
      : Column(
          children: [
            ListTile(
              key: const ValueKey('app-pin-setting'),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: SettingIcon(
                icon: LucideIcons.keyboard,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                widget.enabled
                    ? context.l10n.pinChangeTitle
                    : context.l10n.pinSetTitle,
              ),
              subtitle: Text(context.l10n.pinSettingHint),
              trailing: _busy
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(LucideIcons.chevronRight),
              onTap: _busy ? null : _manage,
            ),
            if (widget.enabled && widget.showBiometrics)
              const BiometricSetting(),
            if (widget.enabled) const Divider(height: 1, indent: 72),
            if (widget.enabled)
              ListTile(
                key: const ValueKey('app-pin-remove'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: SettingIcon(
                  icon: LucideIcons.lockKeyholeOpen,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  context.l10n.pinRemoveTitle,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                subtitle: Text(context.l10n.pinRemoveHint),
                onTap: _busy ? null : () => _manage(remove: true),
              ),
          ],
        );
}

class BiometricSetting extends StatefulWidget {
  const BiometricSetting({super.key});
  @override
  State<BiometricSetting> createState() => _BiometricSettingState();
}

class _BiometricSettingState extends State<BiometricSetting> {
  bool _busy = false;
  Future<void> _useBiometrics() async {
    setState(() => _busy = true);
    try {
      final repository = context.read<SecurityRepository>();
      final enabled = context
          .read<SecurityQueryBloc>()
          .state
          .biometricUnlockEnabled;
      bool switched;
      if (enabled) {
        switched = await repository.disableBiometrics();
      } else {
        switched = await repository.switchToBiometrics();
      }
      if (!mounted) return;
      if (switched) {
        context.read<SecurityQueryBloc>().add(
          const SecurityQueryEvent.refresh(),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.biometricSwitchFailed)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.biometricSwitchFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
        builder: (context, state) => SettingToggle(
          key: const ValueKey('biometric-setting'),
          icon: LucideIcons.fingerprint,
          color: Theme.of(context).colorScheme.primary,
          title: context.l10n.biometricsTitle,
          subtitle: context.l10n.biometricsSettingHint,
          value: state.biometricUnlockEnabled,
          onChanged: _busy ? null : (_) => _useBiometrics(),
        ),
      );
}
