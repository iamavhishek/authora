import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Explains that the vault password is the only confirmation method when the
/// phone has no screen lock.
///
/// The note is only built when [show] is true; the device-lock check runs once
/// and is cached for the lifetime of this widget.
class DeviceLockNotice extends StatefulWidget {
  const DeviceLockNotice({super.key, required this.show});
  final bool show;

  @override
  State<DeviceLockNotice> createState() => _DeviceLockNoticeState();
}

class _DeviceLockNoticeState extends State<DeviceLockNotice> {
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
          key: const ValueKey('device-lock-notice'),
          padding: const EdgeInsets.fromLTRB(
            Space.s2,
            Space.s1,
            Space.s2,
            0,
          ),
          child: Text(
            context.l10n.deviceAuthPasswordNotice,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        );
      },
    );
  }
}
