import 'package:auth_app/ui/features/tags/views/tags_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/repositories/account_transfer_repository.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/data/services/transfer_file_service.dart';
import 'package:auth_app/presentation/transfer/bloc/account_transfer_bloc.dart';
import 'package:auth_app/ui/features/transfer/views/account_transfer_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/presentation/trash/bloc/query/trash_query_bloc.dart';
import 'package:auth_app/presentation/trash/bloc/query/trash_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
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
      name: RouteNames.tags,
      path: RoutePaths.tags,
      builder: (context, state) => const TagsScreen(),
    ),
    GoRoute(
      name: RouteNames.transfer,
      path: RoutePaths.transfer,
      builder: (context, state) {
        final query = context.read<SecurityQueryBloc>();
        return BlocProvider(
          create: (_) => AccountTransferBloc(
            AccountTransferRepository(
              accounts: context.read<AuthenticatorRepository>(),
              security: context.read<SecurityRepository>(),
              files: TransferFileService(
                context.read<NativeInteractionTracker>(),
              ),
              waitForAccess: () async {
                if (!query.state.secretsAccessible) {
                  await query.stream
                      .firstWhere((state) => state.secretsAccessible)
                      .timeout(const Duration(seconds: 5));
                }
              },
            ),
          ),
          child: const AccountTransferScreen(),
        );
      },
    ),
    GoRoute(
      name: RouteNames.trash,
      path: RoutePaths.trash,
      builder: (context, state) {
        final security = context.read<SecurityQueryBloc>().state;
        final trashBloc = TrashQueryBloc(
          context.read<AuthenticatorRepository>(),
        );
        if (security.secretsAccessible) {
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
