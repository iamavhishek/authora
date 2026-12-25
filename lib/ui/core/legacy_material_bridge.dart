// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Hosts widgets from packages that still import `package:flutter/material.dart`
/// (such as `reactive_forms`) inside a `material_ui` app.
///
/// Provides the legacy theme, localizations, and [legacy.Material] ancestor
/// those widgets require.
class LegacyMaterialBridge extends StatelessWidget {
  const LegacyMaterialBridge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    legacy.OutlineInputBorder border(Color color, [double width = 1]) =>
        legacy.OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.sm),
          borderSide: BorderSide(color: color, width: width),
        );
    // ignore: deprecated_member_use
    return MaterialUiCompatibilityBridge(
      child: legacy.Builder(
        builder: (context) => legacy.Theme(
          // Mirror the app's input style so reactive_forms fields match it.
          data: legacy.Theme.of(context).copyWith(
            inputDecorationTheme: legacy.InputDecorationTheme(
              filled: true,
              fillColor: scheme.surfaceContainerLow,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: Space.s2,
                vertical: 12,
              ),
              hintStyle: AppType.body.copyWith(color: scheme.onSurfaceVariant),
              errorStyle: AppType.caption.copyWith(color: scheme.error),
              errorMaxLines: 3,
              prefixIconColor: scheme.onSurfaceVariant,
              suffixIconColor: scheme.onSurfaceVariant,
              border: border(scheme.outline),
              enabledBorder: border(scheme.outline),
              focusedBorder: border(scheme.primary, 2),
              errorBorder: border(scheme.error),
              focusedErrorBorder: border(scheme.error, 2),
            ),
          ),
          child: legacy.Material(
            type: legacy.MaterialType.transparency,
            child: child,
          ),
        ),
      ),
    );
  }
}
