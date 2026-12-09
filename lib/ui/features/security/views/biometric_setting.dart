import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class BiometricSetting extends StatelessWidget {
  const BiometricSetting({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
        builder: (context, state) {
          final busy = context.select(
            (SecurityMutationBloc bloc) =>
                bloc.state.status == SecurityMutationStatus.inProgress &&
                bloc.state.operation == SecurityMutationOperation.biometrics,
          );
          return AppTile.toggle(
            key: const ValueKey('biometric-setting'),
            icon: LucideIcons.fingerprint,
            color: Theme.of(context).colorScheme.primary,
            title: context.l10n.biometricsTitle,
            subtitle: context.l10n.biometricsSettingHint,
            value: state.biometricUnlockEnabled,
            onChanged: busy
                ? null
                : (enabled) => context.read<SecurityMutationBloc>().add(
                    SecurityMutationEvent.setBiometrics(enabled),
                  ),
          );
        },
      );
}
