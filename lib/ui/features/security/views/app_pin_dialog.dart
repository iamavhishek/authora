import 'dart:async';

import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/data/services/app_pin_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AppPinDialog extends StatefulWidget {
  const AppPinDialog({
    super.key,
    this.creating = false,
    this.verify,
    this.lockRemaining,
  });
  final bool creating;
  final Future<PinVerification> Function(String pin)? verify;
  final Future<Duration> Function()? lockRemaining;

  @override
  State<AppPinDialog> createState() => _AppPinDialogState();
}

class _AppPinDialogState extends State<AppPinDialog> {
  String _digits = '';
  String? _first;
  bool _busy = false;
  bool _loadingLock = false;
  String? _error;
  int _retrySeconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (!widget.creating && widget.lockRemaining != null) {
      _loadingLock = true;
      _loadLockState();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _digits = '';
    _first = null;
    super.dispose();
  }

  Future<void> _loadLockState() async {
    Duration remaining;
    try {
      remaining = await widget.lockRemaining!();
    } catch (_) {
      remaining = Duration.zero;
    }
    if (!mounted) return;
    setState(() {
      _loadingLock = false;
      _retrySeconds = _secondsRemaining(remaining);
    });
    if (_retrySeconds > 0) _startCountdown();
  }

  static int _secondsRemaining(Duration duration) {
    final seconds = (duration.inMilliseconds / 1000).ceil();
    return seconds > 0 ? seconds : 0;
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_retrySeconds > 0) _retrySeconds--;
        if (_retrySeconds == 0) {
          // The lock is over: drop any stale "incorrect PIN" message.
          _error = null;
          timer.cancel();
        }
      });
    });
  }

  String _retryLabel(int seconds) {
    final l10n = context.l10n;
    if (seconds < 60) return l10n.pinRetryAfter(seconds);
    return l10n.pinRetryAfterMinutes(seconds ~/ 60, seconds % 60);
  }

  void _digit(String digit) {
    if (_busy || _loadingLock || _retrySeconds > 0 || _digits.length == 6) {
      return;
    }
    setState(() {
      _digits += digit;
      _error = null;
    });
    if (_digits.length == 6) _submit();
  }

  Future<void> _submit() async {
    final pin = _digits;
    if (widget.creating) {
      if (_first == null) {
        setState(() {
          _first = pin;
          _digits = '';
        });
      } else if (_first == pin) {
        Navigator.of(context).pop(pin);
      } else {
        setState(() {
          _digits = '';
          _error = context.l10n.pinMismatch;
        });
      }
      return;
    }
    setState(() => _busy = true);
    try {
      final result = await widget.verify!(pin);
      if (!mounted) return;
      if (result.verified) {
        Navigator.of(context).pop('verified');
        return;
      }
      if (result.interrupted) {
        setState(() {
          _digits = '';
          _retrySeconds = 0;
          _error = context.l10n.pinUnavailable;
        });
        return;
      }
      final retrySeconds = _secondsRemaining(result.retryAfter);
      setState(() {
        _digits = '';
        _retrySeconds = retrySeconds;
        // A lockout shows only the countdown, never "Incorrect PIN".
        _error = retrySeconds > 0 ? null : context.l10n.pinIncorrect;
      });
      if (retrySeconds > 0) _startCountdown();
    } catch (_) {
      if (mounted) {
        setState(() {
          _digits = '';
          _retrySeconds = 0;
          _error = context.l10n.pinUnavailable;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final enabled = !_busy && !_loadingLock && _retrySeconds == 0;
    return PopScope(
      canPop: !_busy,
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.primary.withValues(alpha: .14),
                  ),
                  child: Icon(
                    LucideIcons.lockKeyhole,
                    color: colors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.creating
                      ? (_first == null
                            ? l10n.pinCreateTitle
                            : l10n.pinConfirmTitle)
                      : l10n.pinEnterTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.creating ? l10n.pinSetupHint : l10n.pinUnlockHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                Semantics(
                  label: l10n.pinDigitsEntered(_digits.length),
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        6,
                        (index) => AnimatedContainer(
                          key: ValueKey('pin-dot-$index'),
                          duration: const Duration(milliseconds: 120),
                          width: 16,
                          height: 16,
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index < _digits.length
                                ? colors.primary
                                : null,
                            border: Border.all(
                              color: index < _digits.length
                                  ? colors.primary
                                  : colors.outline,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (_busy || _error != null || _retrySeconds > 0) ...[
                  Center(
                    child: _busy
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: colors.errorContainer.withValues(
                                alpha: .5,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _retrySeconds > 0
                                  ? _retryLabel(_retrySeconds)
                                  : _error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: colors.error),
                            ),
                          ),
                  ),
                  const SizedBox(height: 8),
                ],
                GridView(
                  key: const ValueKey('app-pin-keypad'),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisExtent: 52,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 12,
                  ),
                  children: [
                    for (final digit in [
                      '1',
                      '2',
                      '3',
                      '4',
                      '5',
                      '6',
                      '7',
                      '8',
                      '9',
                    ])
                      _key(digit, enabled),
                    const SizedBox.shrink(),
                    _key('0', enabled),
                    IconButton(
                      key: const ValueKey('pin-backspace'),
                      iconSize: 24,
                      tooltip: l10n.pinDeleteDigit,
                      onPressed: enabled && _digits.isNotEmpty
                          ? () => setState(
                              () => _digits = _digits.substring(
                                0,
                                _digits.length - 1,
                              ),
                            )
                          : null,
                      icon: const Icon(LucideIcons.delete),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                TextButton(
                  key: const ValueKey('pin-cancel'),
                  onPressed: _busy ? null : () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _key(String digit, bool enabled) => TextButton(
    key: ValueKey('pin-digit-$digit'),
    onPressed: enabled ? () => _digit(digit) : null,
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: const StadiumBorder(),
    ),
    child: Text(
      digit,
      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w500),
    ),
  );
}
