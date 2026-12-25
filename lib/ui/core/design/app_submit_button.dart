import 'package:authora/ui/core/design/app_spinner.dart';
import 'package:material_ui/material_ui.dart';

/// The main button of a form. While [busy] it keeps its size, shows a spinner
/// and cannot be pressed twice.
class AppSubmitButton extends StatelessWidget {
  const AppSubmitButton({
    super.key,
    this.buttonKey,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final Key? buttonKey;
  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => FilledButton(
    key: buttonKey,
    onPressed: busy ? null : onPressed,
    child: busy
        ? Semantics(label: label, child: const AppSpinner())
        : Text(label),
  );
}
