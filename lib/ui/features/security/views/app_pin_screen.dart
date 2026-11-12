import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/ui/features/security/views/app_pin_setting.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppPinScreen extends StatelessWidget {
  const AppPinScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.appPinTitle)),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            Card(
              clipBehavior: Clip.antiAlias,
              child: BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
                builder: (context, state) => AppPinSetting(
                  enabled: state.appPinEnabled,
                  showBiometrics: false,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
