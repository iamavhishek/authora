import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/presentation/trash/bloc/query/trash_query_bloc.dart';
import 'package:auth_app/presentation/trash/bloc/query/trash_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:auth_app/ui/features/trash/views/trash_screen.dart';

import 'package:auth_app/ui/features/home/views/home_screen.dart';
import 'package:auth_app/ui/features/settings/views/settings_screen.dart';
import 'package:auth_app/core/router/route_names.dart';
import 'package:auth_app/core/router/route_paths.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: RoutePaths.home,
  routes: [
    GoRoute(
      name: RouteNames.home,
      path: RoutePaths.home,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      name: RouteNames.settings,
      path: RoutePaths.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      name: RouteNames.trash,
      path: RoutePaths.trash,
      builder: (context, state) {
        final security = context.read<SecurityQueryBloc>().state;
        final trashBloc = TrashQueryBloc(
          context.read<AuthenticatorRepository>(),
        );
        if (security.status == SecurityQueryStatus.loaded &&
            !security.isLocked) {
          trashBloc.add(const TrashQueryEvent.load());
        }
        return BlocProvider(
          create: (_) => trashBloc,
          child: const TrashScreen(),
        );
      },
    ),
  ],
);
