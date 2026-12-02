import 'package:authora/data/repositories/security_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Builds with whether the phone has a screen lock or enrolled biometrics.
///
/// The check runs once per widget and is cached. Until it completes (or if it
/// fails) [builder] receives `false`, so lock-only options stay hidden rather
/// than flashing in and out.
class DeviceLockBuilder extends StatefulWidget {
  const DeviceLockBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, bool hasDeviceLock) builder;

  @override
  State<DeviceLockBuilder> createState() => _DeviceLockBuilderState();
}

class _DeviceLockBuilderState extends State<DeviceLockBuilder> {
  Future<bool>? _future;

  @override
  Widget build(BuildContext context) {
    final future = _future ??= context
        .read<SecurityRepository>()
        .hasDeviceLock()
        .catchError((_) => false);
    return FutureBuilder<bool>(
      future: future,
      builder: (context, snapshot) =>
          widget.builder(context, snapshot.data == true),
    );
  }
}
