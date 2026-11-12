import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:authora/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OnboardingGate extends StatelessWidget {
  const OnboardingGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
    buildWhen: (previous, current) =>
        previous.onboardingComplete != current.onboardingComplete ||
        previous.status != current.status,
    builder: (context, state) {
      if (state.status != AuthStatus.initial &&
          state.status != AuthStatus.loading &&
          state.status != AuthStatus.error &&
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
