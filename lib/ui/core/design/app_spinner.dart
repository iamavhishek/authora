import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Busy indicator sized to replace an icon inside a button.
class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: Sizes.iconMd,
    child: CircularProgressIndicator(strokeWidth: 2),
  );
}
