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
import 'package:auth_app/ui/core/app_theme.dart';
import 'package:auth_app/ui/features/security/views/security_gate.dart';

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
          create: (_) =>
              AuthenticatorQueryBloc(authenticatorRepository)
                ..add(const AuthenticatorQueryEvent.load()),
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
      child: MaterialApp.router(
        title: 'Authly',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        routerConfig: appRouter,
        builder: (context, child) =>
            SecurityGate(child: child ?? const SizedBox.shrink()),
      ),
    ),
  );
}
