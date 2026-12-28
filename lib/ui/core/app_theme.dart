import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Authora's two themes. The palette is fixed: one brand color, one slate
/// secondary and neutrals, defined in `lib/design_system/tokens.dart`.
abstract final class AppTheme {
  static final ThemeData _light = buildAppTheme(Brightness.light);
  static final ThemeData _dark = buildAppTheme(Brightness.dark);

  static ThemeData light() => _light;
  static ThemeData dark() => _dark;
}
