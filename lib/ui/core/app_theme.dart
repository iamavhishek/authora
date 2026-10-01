import 'package:flutter/material.dart';

class AppTheme {
  static const accentColors = <String, Color>{
    'emerald': Color(0xFF0B8F64),
    'mint': Color(0xFF16A394),
    'cyan': Color(0xFF0891B2),
    'ocean': Color(0xFF1479E8),
    'indigo': Color(0xFF4F46E5),
    'violet': Color(0xFF7557D3),
    'purple': Color(0xFF9333EA),
    'magenta': Color(0xFFC026D3),
    'sunset': Color(0xFFE96832),
    'amber': Color(0xFFD97706),
    'rose': Color(0xFFD94B73),
    'crimson': Color(0xFFDC3F4D),
  };

  static Color accent(String name) =>
      accentColors[name] ?? accentColors['emerald']!;

  static ThemeData light(String accentName, {Color? deviceAccent}) =>
      _theme(Brightness.light, deviceAccent ?? accent(accentName));
  static ThemeData dark(String accentName, {Color? deviceAccent}) =>
      _theme(Brightness.dark, deviceAccent ?? accent(accentName));
  static ThemeData _theme(Brightness brightness, Color seed) {
    final generated = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    final scheme = generated.copyWith(
      surface: brightness == Brightness.light
          ? const Color(0xFFF7F8FA)
          : const Color(0xFF101214),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'ClarityCity',
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -.4,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: brightness == Brightness.light
            ? Colors.white
            : const Color(0xFF191C1F),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .55)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.light
            ? Colors.white
            : scheme.surfaceContainerHigh,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 2,
        highlightElevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        showDragHandle: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: .6),
      ),
    );
  }
}
