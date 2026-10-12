import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:auth_app/ui/features/security/views/app_pin_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AppPinSetting extends StatefulWidget {
  const AppPinSetting({super.key, required this.enabled});
  final bool enabled;
  @override
  State<AppPinSetting> createState() => _AppPinSettingState();
}

class _AppPinSettingState extends State<AppPinSetting> {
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
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(
        key: const ValueKey('app-pin-setting'),
        leading: Icon(
          LucideIcons.keyboard,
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
      if (widget.enabled)
        BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
          builder: (context, state) => SwitchListTile(
            key: const ValueKey('app-pin-use-biometrics'),
            secondary: const Icon(LucideIcons.fingerprint),
            title: Text(context.l10n.useBiometrics),
            subtitle: Text(context.l10n.useBiometricsHint),
            value: state.biometricUnlockEnabled,
            onChanged: _busy ? null : (_) => _useBiometrics(),
          ),
        ),
      if (widget.enabled)
        ListTile(
          key: const ValueKey('app-pin-remove'),
          leading: const Icon(LucideIcons.lockKeyholeOpen),
          title: Text(context.l10n.pinRemoveTitle),
          subtitle: Text(context.l10n.pinRemoveHint),
          onTap: _busy ? null : () => _manage(remove: true),
        ),
    ],
  );
}
