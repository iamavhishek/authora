import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Spacing, radius, sizes (8-point grid)
// ---------------------------------------------------------------------------

/// Spacing tokens. The number is the multiple of 8, so `s3` is 24.
abstract final class Space {
  static const double s0 = 0;
  static const double s1 = 8;
  static const double s2 = 16;
  static const double s3 = 24;
  static const double s4 = 32;
  static const double s5 = 40;
  static const double s6 = 48;
  static const double s8 = 64;
  static const double s10 = 80;
  static const double s12 = 96;
}

abstract final class Radii {
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double full = 9999;
}

abstract final class Sizes {
  static const double touchMin = 48;
  static const double controlSm = 32;
  static const double controlMd = 40;
  static const double controlLg = 48;
  static const double iconSm = 16;
  static const double icon = 24;
  static const double iconLg = 32;

  /// One-line list row minimum. Two- and three-line rows grow with content.
  static const double rowMin = 56;
}

abstract final class Breakpoints {
  static const double medium = 600; // compact < 600
  static const double expanded = 840;
}

abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 100);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  static const Cubic easeOut = Cubic(0.2, 0, 0, 1);
  static const Cubic easeIn = Cubic(0.4, 0, 1, 1);
}

// ---------------------------------------------------------------------------
// Typography: sizes and line heights on the 8-point grid
// ---------------------------------------------------------------------------

/// The app bundles Clarity City; every style carries it so no platform default
/// leaks into a widget that is rendered outside the app theme.
const String appFontFamily = 'ClarityCity';

/// Builds a style from design values: size and line height in lp, tracking in
/// em (converted to lp, as Flutter expects).
TextStyle _type(
  double size,
  double lineHeight,
  FontWeight weight, [
  double trackingEm = 0,
]) {
  return TextStyle(
    fontFamily: appFontFamily,
    fontSize: size,
    height: lineHeight / size,
    fontWeight: weight,
    letterSpacing: size * trackingEm,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

abstract final class AppType {
  static final TextStyle displayLg = _type(64, 72, FontWeight.w800, -0.02);
  static final TextStyle displayWeb = _type(48, 56, FontWeight.w700, -0.02);
  static final TextStyle display = _type(40, 48, FontWeight.w700, -0.02);
  static final TextStyle h1 = _type(32, 40, FontWeight.w700, -0.01);
  static final TextStyle h2 = _type(24, 32, FontWeight.w700, -0.01);
  static final TextStyle h3 = _type(24, 32, FontWeight.w600, -0.01);
  static final TextStyle h4 = _type(16, 24, FontWeight.w600);
  static final TextStyle body = _type(16, 24, FontWeight.w400);
  static final TextStyle bodySm = _type(14, 24, FontWeight.w400);
  static final TextStyle label = _type(14, 16, FontWeight.w500);
  static final TextStyle caption = _type(12, 16, FontWeight.w400);
  static final TextStyle captionMedium = _type(12, 16, FontWeight.w500);
}

/// Every slot is set so no off-grid Material default leaks through.
final TextTheme appTextTheme = TextTheme(
  displayLarge: AppType.displayLg,
  displayMedium: AppType.displayWeb,
  displaySmall: AppType.display,
  headlineLarge: AppType.h1,
  headlineMedium: AppType.h2,
  headlineSmall: AppType.h3,
  titleLarge: AppType.h3,
  titleMedium: AppType.h4,
  titleSmall: AppType.label,
  bodyLarge: AppType.body,
  bodyMedium: AppType.bodySm,
  bodySmall: AppType.caption,
  labelLarge: AppType.label,
  labelMedium: AppType.captionMedium,
  labelSmall: AppType.captionMedium,
);

// ---------------------------------------------------------------------------
// Semantic colors that ColorScheme doesn't cover
// ---------------------------------------------------------------------------

/// Authora's palette. The values are the product's brand colors, not the
/// neutral placeholders from the design-system document.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.textPrimary,
    required this.textSecondary,
    required this.bgSubtle,
    required this.border,
    required this.success,
    required this.warning,
  });

  final Color textPrimary;
  final Color textSecondary;
  final Color bgSubtle;
  final Color border;
  final Color success;
  final Color warning;

  static const AppColors light = AppColors(
    textPrimary: Color(0xFF171B20),
    textSecondary: Color(0xFF606A76),
    bgSubtle: Color(0xFFF4F6F8),
    border: Color(0xFFE2E6EB),
    success: Color(0xFF15803D),
    warning: Color(0xFFB45309),
  );

  static const AppColors dark = AppColors(
    textPrimary: Color(0xFFF2F4F6),
    textSecondary: Color(0xFFA0A7AF),
    bgSubtle: Color(0xFF11151B),
    border: Color(0xFF30363D),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
  );

  @override
  AppColors copyWith({
    Color? textPrimary,
    Color? textSecondary,
    Color? bgSubtle,
    Color? border,
    Color? success,
    Color? warning,
  }) {
    return AppColors(
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      bgSubtle: bgSubtle ?? this.bgSubtle,
      border: border ?? this.border,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      bgSubtle: Color.lerp(bgSubtle, other.bgSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

// ---------------------------------------------------------------------------
// Theme
// ---------------------------------------------------------------------------

/// Authora's default accent. The user can replace it from the accent palette.
const Color _brand = Color(0xFF0B8F64);

const Color _lightCanvas = Color(0xFFF4F6F8);
const Color _darkCanvas = Color(0xFF11151B);
const Color _lightPanel = Color(0xFFFFFFFF);
const Color _darkPanel = Color(0xFF1A2028);
const Color _lightInk = Color(0xFF171B20);
const Color _darkInk = Color(0xFFF2F4F6);
const Color _lightMuted = Color(0xFF606A76);
const Color _darkMuted = Color(0xFFA0A7AF);
const Color _lightLine = Color(0xFFE2E6EB);
const Color _darkLine = Color(0xFF30363D);

Color _onAccent(Color seed) =>
    ThemeData.estimateBrightnessForColor(seed) == Brightness.dark
    ? Colors.white
    : const Color(0xFF101214);

/// Builds the one theme used by both [Brightness] values.
///
/// The color scheme starts from the selected accent seed and then replaces the
/// neutral roles with Authora's own palette. Components reference the semantic
/// roles; they never hard-code a color.
ThemeData buildAppTheme(Brightness brightness, {Color seed = _brand}) {
  final isLight = brightness == Brightness.light;
  final canvas = isLight ? _lightCanvas : _darkCanvas;
  final panel = isLight ? _lightPanel : _darkPanel;
  final ink = isLight ? _lightInk : _darkInk;
  final muted = isLight ? _lightMuted : _darkMuted;
  final line = isLight ? _lightLine : _darkLine;
  final accentInk = _onAccent(seed);

  final scheme =
      ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
      ).copyWith(
        primary: seed,
        onPrimary: accentInk,
        primaryContainer: Color.alphaBlend(seed.withValues(alpha: .12), panel),
        onPrimaryContainer: ink,
        secondary: seed,
        onSecondary: accentInk,
        secondaryContainer: Color.alphaBlend(
          seed.withValues(alpha: .08),
          panel,
        ),
        onSecondaryContainer: ink,
        tertiary: seed,
        onTertiary: accentInk,
        error: isLight ? const Color(0xFFBA2636) : const Color(0xFFFF7C85),
        onError: isLight ? Colors.white : const Color(0xFF101214),
        errorContainer: isLight
            ? const Color(0xFFFFECEE)
            : const Color(0xFF392126),
        onErrorContainer: ink,
        surface: canvas,
        onSurface: ink,
        onSurfaceVariant: muted,
        surfaceContainerLowest: isLight
            ? Colors.white
            : const Color(0xFF0C0E10),
        surfaceContainerLow: panel,
        surfaceContainer: panel,
        surfaceContainerHigh: isLight
            ? const Color(0xFFF0F2F5)
            : const Color(0xFF22262B),
        surfaceContainerHighest: isLight
            ? const Color(0xFFE9EDF1)
            : const Color(0xFF2B3036),
        outline: muted,
        outlineVariant: line,
        inverseSurface: ink,
        onInverseSurface: canvas,
        inversePrimary: seed,
        surfaceTint: Colors.transparent,
      );
  final colors = isLight ? AppColors.light : AppColors.dark;
  final textTheme = appTextTheme.apply(
    bodyColor: colors.textPrimary,
    displayColor: colors.textPrimary,
  );

  final controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Radii.sm),
  );

  return ThemeData(
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(LucideIcons.arrowLeft),
      closeButtonIconBuilder: (_) => const Icon(LucideIcons.x),
      drawerButtonIconBuilder: (_) => const Icon(LucideIcons.menu),
      endDrawerButtonIconBuilder: (_) => const Icon(LucideIcons.menu),
    ),
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: appFontFamily,
    textTheme: textTheme,
    materialTapTargetSize: MaterialTapTargetSize.padded, // 48x48 hit areas
    visualDensity: VisualDensity.standard,
    extensions: [colors],
    splashFactory: InkRipple.splashFactory,
    highlightColor: seed.withValues(alpha: .06),
    scaffoldBackgroundColor: scheme.surface,
    iconTheme: IconThemeData(size: Sizes.icon, color: muted),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size.square(Sizes.touchMin),
      ),
    ),
    appBarTheme: AppBarThemeData(
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: textTheme.titleLarge,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: panel,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .55)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isLight ? Colors.white : scheme.surfaceContainerHigh,
      // 12 + 24 (body line height) + 12 = 48 total height.
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Space.s2,
        vertical: 12, // off-grid inner padding; total height stays on-grid
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.sm),
        borderSide: BorderSide(color: scheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.sm),
        borderSide: BorderSide(color: scheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.sm),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.sm),
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.sm),
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
      prefixIconColor: muted,
      suffixIconColor: muted,
      helperStyle: AppType.caption,
      errorStyle: AppType.caption,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        disabledBackgroundColor: line,
        disabledForegroundColor: muted,
        minimumSize: const Size(64, Sizes.controlLg),
        padding: const EdgeInsets.symmetric(horizontal: Space.s3),
        shape: controlShape,
        textStyle: AppType.label,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        minimumSize: const Size(64, Sizes.controlLg),
        padding: const EdgeInsets.symmetric(horizontal: Space.s3),
        shape: controlShape,
        textStyle: AppType.label,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(64, Sizes.controlLg),
        padding: const EdgeInsets.symmetric(horizontal: Space.s3),
        side: BorderSide(color: scheme.outline),
        shape: controlShape,
        textStyle: AppType.label,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: seed,
        minimumSize: const Size(48, Sizes.controlLg),
        padding: const EdgeInsets.symmetric(horizontal: Space.s2),
        shape: controlShape,
        textStyle: AppType.label,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      selectedIcon: const Icon(LucideIcons.check),
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size(Sizes.touchMin, Sizes.controlLg),
        ),
        shape: WidgetStatePropertyAll(controlShape),
        side: WidgetStatePropertyAll(BorderSide(color: scheme.outline)),
        textStyle: WidgetStatePropertyAll(AppType.label),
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
      thumbIcon: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Icon(LucideIcons.check, size: Sizes.iconSm, color: seed)
            : null,
      ),
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return muted.withValues(alpha: .6);
        }
        return states.contains(WidgetState.selected)
            ? accentInk
            : scheme.outline;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return line.withValues(alpha: .5);
        }
        return states.contains(WidgetState.selected)
            ? seed
            : scheme.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? seed : scheme.outline,
      ),
      trackOutlineWidth: const WidgetStatePropertyAll(2),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.sm),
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyLarge,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: panel,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      textStyle: textTheme.bodyMedium,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: muted,
      textColor: ink,
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.s2),
      minVerticalPadding: Space.s1,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: seed,
      linearTrackColor: line,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: seed,
      foregroundColor: accentInk,
      elevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: canvas),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: panel,
      surfaceTintColor: Colors.transparent,
      // Authora's one popup style has its own header and no drag handle.
      showDragHandle: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg)),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: .6),
      thickness: 1,
      space: 1,
    ),
  );
}

// ---------------------------------------------------------------------------
// Shortcuts
// ---------------------------------------------------------------------------

extension DesignSystemContext on BuildContext {
  TextTheme get text => Theme.of(this).textTheme;
  ColorScheme get scheme => Theme.of(this).colorScheme;

  /// Falls back to the palette that matches the current brightness so shared
  /// components also render in tests and previews that pump a bare MaterialApp.
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppColors.dark
          : AppColors.light);

  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
  bool get isCompact => MediaQuery.sizeOf(this).width < Breakpoints.medium;
}
