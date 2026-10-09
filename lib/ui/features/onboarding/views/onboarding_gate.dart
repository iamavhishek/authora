import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:auth_app/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OnboardingGate extends StatelessWidget {
  const OnboardingGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
        buildWhen: (previous, current) =>
            previous.onboardingComplete != current.onboardingComplete ||
            previous.status != current.status,
        builder: (context, state) {
          if (state.status == SecurityQueryStatus.loaded &&
              !state.onboardingComplete) {
            return Navigator(
              pages: const [MaterialPage<void>(child: OnboardingScreen())],
              onDidRemovePage: (_) {},
            );
          }
          return child;
        },
      );
}
