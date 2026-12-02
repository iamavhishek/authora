import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Explains that the phone's screen lock disappeared while app lock is on, so
/// the vault password is the only way in until a lock or app PIN is restored.
///
/// The note is only built when [show] is true; the device-lock check runs once
/// per lock-screen appearance and is cached for the lifetime of this widget.
class DeviceLockRemovedNotice extends StatefulWidget {
  const DeviceLockRemovedNotice({super.key, required this.show});
  final bool show;

  @override
  State<DeviceLockRemovedNotice> createState() =>
      _DeviceLockRemovedNoticeState();
}

class _DeviceLockRemovedNoticeState extends State<DeviceLockRemovedNotice> {
  Future<bool>? _deviceLock;

  @override
  Widget build(BuildContext context) {
    if (!widget.show) return const SizedBox.shrink();
    final future = _deviceLock ??= context
        .read<SecurityRepository>()
        .hasDeviceLock();
    return FutureBuilder<bool>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.data != false) return const SizedBox.shrink();
        return Padding(
          key: const ValueKey('device-lock-removed-notice'),
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
          child: Text(
            context.l10n.deviceLockRemovedNotice,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        );
      },
    );
  }
}
