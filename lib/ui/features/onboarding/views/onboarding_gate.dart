import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:authora/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OnboardingGate extends StatefulWidget {
  const OnboardingGate({super.key, required this.child});
  final Widget child;

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate>
    with WidgetsBindingObserver {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async {
    final navigator = _navigatorKey.currentState;
    if (navigator != null && navigator.canPop()) {
      await navigator.maybePop();
      return true;
    }
    return false;
  }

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
          key: _navigatorKey,
          pages: const [MaterialPage<void>(child: OnboardingScreen())],
          onDidRemovePage: (_) {},
        );
      }
      return widget.child;
    },
  );
}
