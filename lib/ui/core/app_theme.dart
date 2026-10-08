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
    'forest': Color(0xFF38734A),
    'olive': Color(0xFF707B32),
    'lime': Color(0xFF70A52B),
    'turquoise': Color(0xFF008A87),
    'sky': Color(0xFF2588C5),
    'navy': Color(0xFF35558B),
    'lavender': Color(0xFF8770B3),
    'coral': Color(0xFFD65B50),
    'copper': Color(0xFFA86B43),
    'slate': Color(0xFF64748B),
  };

  static Color accent(String name) =>
      accentColors[name] ?? accentColors['emerald']!;

  static ThemeData light(String accentName, {Color? deviceAccent}) =>
      _theme(Brightness.light, deviceAccent ?? accent(accentName));
  static ThemeData dark(String accentName, {Color? deviceAccent}) =>
      _theme(Brightness.dark, deviceAccent ?? accent(accentName));
  static ThemeData _theme(Brightness brightness, Color seed) {
    final dark = brightness == Brightness.dark;
    final canvas = dark ? const Color(0xFF0C1412) : const Color(0xFFF2F5F4);
    final panel = dark ? const Color(0xFF191C1F) : Colors.white;
    final ink = dark ? const Color(0xFFF2F4F6) : const Color(0xFF171B20);
    final muted = dark ? const Color(0xFFA0A7AF) : const Color(0xFF606A76);
    final line = dark ? const Color(0xFF30363D) : const Color(0xFFE2E6EB);
    final accentInk =
        ThemeData.estimateBrightnessForColor(seed) == Brightness.dark
        ? Colors.white
        : const Color(0xFF101214);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: seed,
      onPrimary: accentInk,
      primaryContainer: Color.alphaBlend(seed.withValues(alpha: .12), panel),
      onPrimaryContainer: ink,
      secondary: seed,
      onSecondary: accentInk,
      secondaryContainer: Color.alphaBlend(seed.withValues(alpha: .08), panel),
      onSecondaryContainer: ink,
      tertiary: seed,
      onTertiary: accentInk,
      error: dark ? const Color(0xFFFF7C85) : const Color(0xFFBA2636),
      onError: dark ? const Color(0xFF101214) : Colors.white,
      errorContainer: dark ? const Color(0xFF392126) : const Color(0xFFFFECEE),
      onErrorContainer: ink,
      surface: canvas,
      onSurface: ink,
      onSurfaceVariant: muted,
      surfaceContainerLowest: dark ? const Color(0xFF0C0E10) : Colors.white,
      surfaceContainerLow: panel,
      surfaceContainer: panel,
      surfaceContainerHigh: dark
          ? const Color(0xFF22262B)
          : const Color(0xFFF0F2F5),
      surfaceContainerHighest: dark
          ? const Color(0xFF2B3036)
          : const Color(0xFFE9EDF1),
      outline: muted,
      outlineVariant: line,
      inverseSurface: ink,
      onInverseSurface: canvas,
      inversePrimary: seed,
      surfaceTint: Colors.transparent,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    final typography = const TextTheme(
      displayLarge: TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.6,
      ),
      displayMedium: TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.2,
      ),
      displaySmall: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -.8,
      ),
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -.8,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -.6,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -.5,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -.3,
      ),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(fontSize: 16, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, height: 1.45),
      bodySmall: TextStyle(fontSize: 12, height: 1.4),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    ).apply(fontFamily: 'ClarityCity', bodyColor: ink, displayColor: ink);
    return ThemeData(
      useMaterial3: false,
      fontFamily: 'ClarityCity',
      textTheme: typography,
      colorScheme: scheme,
      splashFactory: NoSplash.splashFactory,
      highlightColor: seed.withValues(alpha: .06),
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
          borderRadius: BorderRadius.circular(24),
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
          backgroundColor: seed,
          foregroundColor: accentInk,
          disabledBackgroundColor: line,
          disabledForegroundColor: muted,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: seed,
          foregroundColor: accentInk,
          minimumSize: const Size(48, 48),
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: line),
          shape: shape,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: seed,
          minimumSize: const Size(48, 48),
          shape: shape,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
          shape: WidgetStatePropertyAll(shape),
          side: WidgetStatePropertyAll(BorderSide(color: line)),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: 'ClarityCity',
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primaryContainer
                : panel,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? ink : muted,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.disabled) ? muted : Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? seed : line,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        side: BorderSide(color: muted, width: 1.5),
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? seed : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(accentInk),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: typography.titleLarge,
        contentTextStyle: typography.bodyMedium,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: panel,
        surfaceTintColor: Colors.transparent,
        shape: shape,
        textStyle: typography.bodyMedium,
      ),
      listTileTheme: ListTileThemeData(iconColor: muted, textColor: ink),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: seed,
        linearTrackColor: line,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: seed,
        foregroundColor: accentInk,
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: typography.bodyMedium?.copyWith(color: canvas),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: panel,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: .6),
      ),
    );
  }
}
