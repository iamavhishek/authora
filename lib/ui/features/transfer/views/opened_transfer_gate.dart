import 'package:authora/core/router/route_names.dart';
import 'package:authora/core/router/route_paths.dart';
import 'package:authora/data/services/opened_transfer_service.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class OpenedTransferGate extends StatefulWidget {
  const OpenedTransferGate({required this.child, super.key});
  final Widget child;
  @override
  State<OpenedTransferGate> createState() => _OpenedTransferGateState();
}

class _OpenedTransferGateState extends State<OpenedTransferGate> {
  late final OpenedTransferService service;
  @override
  void initState() {
    super.initState();
    service = context.read<OpenedTransferService>()..addListener(_route);
    _route();
  }

  void _route() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final security = context.read<AuthBloc>().state;
      if (service.hasPending &&
          security.onboardingComplete &&
          security.secretsAccessible &&
          !security.isLocked &&
          GoRouter.of(context).routeInformationProvider.value.uri.path !=
              RoutePaths.transfer) {
        context.goNamed(RouteNames.transfer);
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    service.removeListener(_route);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocListener<AuthBloc, AuthState>(
    listener: (_, _) => _route(),
    child: widget.child,
  );
}
