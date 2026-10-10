import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:auth_app/core/router/app_router.dart';
import 'package:auth_app/core/router/route_paths.dart';
import 'package:auth_app/data/services/opened_transfer_service.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';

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
      final security = context.read<SecurityQueryBloc>().state;
      if (service.hasPending &&
          security.onboardingComplete &&
          security.secretsAccessible &&
          !security.isLocked &&
          appRouter.routeInformationProvider.value.uri.path !=
              RoutePaths.transfer) {
        appRouter.go(RoutePaths.transfer);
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
  Widget build(BuildContext context) =>
      BlocListener<SecurityQueryBloc, SecurityQueryState>(
        listener: (_, _) => _route(),
        child: widget.child,
      );
}
