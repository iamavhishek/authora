import 'dart:async';

import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/data/services/app_pin_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AppPinDialog extends StatefulWidget {
  const AppPinDialog({super.key, this.creating = false, this.verify});
  final bool creating;
  final Future<PinVerification> Function(String pin)? verify;

  @override
  State<AppPinDialog> createState() => _AppPinDialogState();
}

class _AppPinDialogState extends State<AppPinDialog> {
  String _digits = '';
  String? _first;
  bool _busy = false;
  String? _error;
  int _retrySeconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _digits = '';
    _first = null;
    super.dispose();
  }

  void _digit(String digit) {
    if (_busy || _retrySeconds > 0 || _digits.length == 6) return;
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
      setState(() {
        _digits = '';
        _error = context.l10n.pinIncorrect;
        _retrySeconds = (result.retryAfter.inMilliseconds / 1000).ceil();
      });
      if (_retrySeconds > 0) {
        _timer?.cancel();
        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (!mounted) {
            timer.cancel();
            return;
          }
          setState(() => _retrySeconds--);
          if (_retrySeconds == 0) timer.cancel();
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _digits = '';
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
    final enabled = !_busy && _retrySeconds == 0;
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
                Icon(
                  LucideIcons.lockKeyhole,
                  color: colors.primary,
                  size: 24,
                ),
                const SizedBox(height: 8),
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
                const SizedBox(height: 12),
                Semantics(
                  label: l10n.pinDigitsEntered(_digits.length),
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        6,
                        (index) => Container(
                          key: ValueKey('pin-dot-$index'),
                          width: 14,
                          height: 14,
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index < _digits.length
                                ? colors.primary
                                : null,
                            border: Border.all(color: colors.outline),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_busy || _error != null || _retrySeconds > 0) ...[
                  Center(
                    child: _busy
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _retrySeconds > 0
                                ? l10n.pinRetryAfter(_retrySeconds)
                                : _error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colors.error),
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
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 8,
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
                const SizedBox(height: 8),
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
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    child: Text(digit, style: const TextStyle(fontSize: 24)),
  );
}
