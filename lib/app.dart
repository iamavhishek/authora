import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:auth_app/core/router/app_router.dart';
import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:auth_app/ui/core/app_theme.dart';
import 'package:auth_app/ui/features/security/views/security_gate.dart';
import 'package:auth_app/ui/features/onboarding/views/onboarding_gate.dart';

class AuthlyApp extends StatelessWidget {
  const AuthlyApp({
    super.key,
    required this.authenticatorRepository,
    required this.securityRepository,
  });
  final AuthenticatorRepository authenticatorRepository;
  final SecurityRepository securityRepository;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: authenticatorRepository),
      RepositoryProvider.value(value: securityRepository),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthenticatorQueryBloc(authenticatorRepository),
        ),
        BlocProvider(
          create: (_) => AuthenticatorMutationBloc(authenticatorRepository),
        ),
        BlocProvider(
          create: (_) =>
              SecurityQueryBloc(securityRepository)
                ..add(const SecurityQueryEvent.load()),
        ),
        BlocProvider(create: (_) => SecurityMutationBloc(securityRepository)),
      ],
      child: BlocListener<SecurityQueryBloc, SecurityQueryState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.isLocked != current.isLocked,
        listener: (context, state) {
          context.read<AuthenticatorQueryBloc>().add(
            state.status == SecurityQueryStatus.loaded && !state.isLocked
                ? const AuthenticatorQueryEvent.load()
                : const AuthenticatorQueryEvent.clear(),
          );
        },
        child: BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
          buildWhen: (previous, current) =>
              previous.themeMode != current.themeMode ||
              previous.accentColor != current.accentColor ||
              previous.deviceAccent != current.deviceAccent,
          builder: (context, state) {
            final deviceAccent =
                state.accentColor == 'system' && state.deviceAccent != null
                ? Color(state.deviceAccent!)
                : null;
            return MaterialApp.router(
              title: 'Authly',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(
                state.accentColor,
                deviceAccent: deviceAccent,
              ),
              darkTheme: AppTheme.dark(
                state.accentColor,
                deviceAccent: deviceAccent,
              ),
              themeMode: switch (state.themeMode) {
                'light' => ThemeMode.light,
                'dark' => ThemeMode.dark,
                _ => ThemeMode.system,
              },
              routerConfig: appRouter,
              builder: (context, child) => SecurityGate(
                child: OnboardingGate(
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}
