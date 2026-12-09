import 'package:authora/core/branding/accent_palette.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Authora's theme facade.
///
/// The tokens and [buildAppTheme] live in `lib/design_system/tokens.dart`.
/// This class keeps the accent-picker API used by the app shell and previews.
class AppTheme {
  static final accentColors = AccentPalette.colors.map(
    (name, color) => MapEntry(name, Color(color)),
  );

  static Color accent(String name) =>
      accentColors[name] ?? accentColors['emerald']!;

  static ThemeData light(String accentName, {Color? deviceAccent}) =>
      buildAppTheme(
        Brightness.light,
        seed: deviceAccent ?? accent(accentName),
      );

  static ThemeData dark(String accentName, {Color? deviceAccent}) =>
      buildAppTheme(
        Brightness.dark,
        seed: deviceAccent ?? accent(accentName),
      );
}
