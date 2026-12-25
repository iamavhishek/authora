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
  static const double md = 12;
  static const double lg = 16;
  static const double full = 9999;
}

abstract final class Sizes {
  static const double touchMin = 48;
  static const double controlSm = 32;
  static const double controlMd = 40;
  static const double controlLg = 48;
  static const double iconSm = 16;

  /// Icons inside rows, buttons and fields: quieter than the text they label.
  static const double iconMd = 20;
  static const double icon = 24;
  static const double iconLg = 32;

  /// One-line list row minimum. Two- and three-line rows grow with content.
  static const double rowMin = 56;
  static const double navBar = 64;

  /// Reading width for forms, settings and other single-column pages.
  static const double pageMax = 640;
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
// Typography: line heights on a 4-point grid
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
  static final TextStyle displayLg = _type(56, 64, FontWeight.w700, -0.02);
  static final TextStyle displayMd = _type(44, 52, FontWeight.w700, -0.02);
  static final TextStyle display = _type(32, 40, FontWeight.w700, -0.02);
  static final TextStyle h1 = _type(28, 36, FontWeight.w700, -0.01);
  static final TextStyle h2 = _type(24, 32, FontWeight.w600, -0.01);
  static final TextStyle h3 = _type(20, 28, FontWeight.w600, -0.01);
  static final TextStyle h4 = _type(16, 24, FontWeight.w600);
  static final TextStyle body = _type(16, 24, FontWeight.w400);
  static final TextStyle bodySm = _type(14, 20, FontWeight.w400);
  static final TextStyle label = _type(14, 20, FontWeight.w600);
  static final TextStyle caption = _type(12, 16, FontWeight.w400);
  static final TextStyle captionMedium = _type(12, 16, FontWeight.w500);

  /// The verification code: the largest text on Home because it is the reason
  /// the app is opened. Tabular figures keep every code the same width.
  static final TextStyle code = _type(28, 36, FontWeight.w600, 0.04).copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Every slot is set so no Material default leaks through.
final TextTheme appTextTheme = TextTheme(
  displayLarge: AppType.displayLg,
  displayMedium: AppType.displayMd,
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

/// Neutral text and surface roles used directly by components.
///
/// There is deliberately no success or warning color: state is carried by an
/// icon and wording, green means "primary action or on", and red means
/// "destructive, failed or about to expire".
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.textPrimary,
    required this.textSecondary,
    required this.bgSubtle,
    required this.border,
  });

  final Color textPrimary;
  final Color textSecondary;
  final Color bgSubtle;
  final Color border;

  static const AppColors light = AppColors(
    textPrimary: _lightInk,
    textSecondary: _lightMuted,
    bgSubtle: _lightSubtle,
    border: _lightLine,
  );

  static const AppColors dark = AppColors(
    textPrimary: _darkInk,
    textSecondary: _darkMuted,
    bgSubtle: _darkSubtle,
    border: _darkLine,
  );

  @override
  AppColors copyWith({
    Color? textPrimary,
    Color? textSecondary,
    Color? bgSubtle,
    Color? border,
  }) => AppColors(
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    bgSubtle: bgSubtle ?? this.bgSubtle,
    border: border ?? this.border,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      bgSubtle: Color.lerp(bgSubtle, other.bgSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}

// ---------------------------------------------------------------------------
// Theme
// ---------------------------------------------------------------------------

/// Primary: the one brand color. Dark mode uses a lighter step of the same
/// green so it keeps its contrast on dark surfaces.
const Color _lightPrimary = Color(0xFF0B7F5A);
const Color _darkPrimary = Color(0xFF4CC79A);

/// Secondary: slate, for selection that is not an action (chips, segments).
const Color _lightSecondary = Color(0xFF2F363D);
const Color _darkSecondary = Color(0xFFD5DADF);

const Color _lightCanvas = Color(0xFFF6F7F8);
const Color _darkCanvas = Color(0xFF0F1113);
const Color _lightPanel = Color(0xFFFFFFFF);
const Color _darkPanel = Color(0xFF181B1E);
const Color _lightSubtle = Color(0xFFECEEF1);
const Color _darkSubtle = Color(0xFF262A2F);
const Color _lightInk = Color(0xFF14171A);
const Color _darkInk = Color(0xFFECEEF0);
const Color _lightMuted = Color(0xFF5C636B);
const Color _darkMuted = Color(0xFF9BA1A8);
const Color _lightLine = Color(0xFFE3E6E9);
const Color _darkLine = Color(0xFF2A2E33);

/// Edges of inputs and switches: 3:1 against the panel, as controls need.
const Color _lightControlLine = Color(0xFF868E97);
const Color _darkControlLine = Color(0xFF6F767E);

/// Builds the one theme used by both [Brightness] values.
///
/// Components reference the semantic roles; they never hard-code a color.
ThemeData buildAppTheme(Brightness brightness) {
  final isLight = brightness == Brightness.light;
  final canvas = isLight ? _lightCanvas : _darkCanvas;
  final panel = isLight ? _lightPanel : _darkPanel;
  final subtle = isLight ? _lightSubtle : _darkSubtle;
  final ink = isLight ? _lightInk : _darkInk;
  final muted = isLight ? _lightMuted : _darkMuted;
  final line = isLight ? _lightLine : _darkLine;
  final controlLine = isLight ? _lightControlLine : _darkControlLine;
  final primary = isLight ? _lightPrimary : _darkPrimary;
  final onPrimary = isLight ? Colors.white : const Color(0xFF06281C);
  final secondary = isLight ? _lightSecondary : _darkSecondary;
  final onSecondary = isLight ? Colors.white : _darkCanvas;

  final scheme =
      ColorScheme.fromSeed(seedColor: primary, brightness: brightness).copyWith(
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: Color.alphaBlend(
          primary.withValues(alpha: .12),
          panel,
        ),
        onPrimaryContainer: ink,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: subtle,
        onSecondaryContainer: ink,
        tertiary: secondary,
        onTertiary: onSecondary,
        tertiaryContainer: subtle,
        onTertiaryContainer: ink,
        error: isLight ? const Color(0xFFBA2636) : const Color(0xFFFF7C85),
        onError: isLight ? Colors.white : _darkCanvas,
        errorContainer: isLight
            ? const Color(0xFFFCEBED)
            : const Color(0xFF3A2024),
        onErrorContainer: ink,
        surface: canvas,
        onSurface: ink,
        onSurfaceVariant: muted,
        surfaceContainerLowest: isLight ? Colors.white : _darkCanvas,
        surfaceContainerLow: panel,
        surfaceContainer: panel,
        surfaceContainerHigh: subtle,
        surfaceContainerHighest: subtle,
        outline: controlLine,
        outlineVariant: line,
        inverseSurface: ink,
        onInverseSurface: canvas,
        inversePrimary: isLight ? _darkPrimary : _lightPrimary,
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
    highlightColor: primary.withValues(alpha: .06),
    scaffoldBackgroundColor: scheme.surface,
    iconTheme: IconThemeData(size: Sizes.iconMd, color: muted),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size.square(Sizes.touchMin),
        iconSize: Sizes.iconMd,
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
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: panel,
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
        foregroundColor: primary,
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
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return muted.withValues(alpha: .6);
        }
        return states.contains(WidgetState.selected)
            ? onPrimary
            : scheme.outline;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return line.withValues(alpha: .5);
        }
        return states.contains(WidgetState.selected)
            ? primary
            : scheme.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? primary : scheme.outline,
      ),
      trackOutlineWidth: const WidgetStatePropertyAll(1.5),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.sm / 2),
      ),
      side: BorderSide(color: muted, width: 1.5),
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? primary
            : Colors.transparent,
      ),
      checkColor: WidgetStatePropertyAll(onPrimary),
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
      color: primary,
      linearTrackColor: line,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: Sizes.navBar,
      elevation: 0,
      backgroundColor: panel,
      surfaceTintColor: Colors.transparent,
      // Color and label weight mark the current tab; a filled pill would be a
      // second, louder signal for the same thing.
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: Sizes.icon,
          color: states.contains(WidgetState.selected) ? primary : muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppType.captionMedium.copyWith(
                color: primary,
                fontWeight: FontWeight.w600,
              )
            : AppType.captionMedium.copyWith(color: muted),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: panel,
      indicatorColor: Colors.transparent,
      selectedIconTheme: IconThemeData(size: Sizes.icon, color: primary),
      unselectedIconTheme: IconThemeData(size: Sizes.icon, color: muted),
      selectedLabelTextStyle: AppType.captionMedium.copyWith(
        color: primary,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: AppType.captionMedium.copyWith(color: muted),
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
      showDragHandle: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg)),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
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
