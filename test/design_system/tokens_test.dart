import 'package:authora/design_system/tokens.dart';
import 'package:authora/ui/core/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('spacing tokens are multiples of 8', () {
    const spacing = <double>[
      Space.s0,
      Space.s1,
      Space.s2,
      Space.s3,
      Space.s4,
      Space.s5,
      Space.s6,
      Space.s8,
      Space.s10,
      Space.s12,
    ];
    for (final value in spacing) {
      expect(value % 8, 0, reason: '$value');
    }
  });

  test('component sizes are multiples of 8', () {
    const sizes = <double>[
      Sizes.touchMin,
      Sizes.controlSm,
      Sizes.controlMd,
      Sizes.controlLg,
      Sizes.iconSm,
      Sizes.icon,
      Sizes.iconLg,
      Sizes.rowMin,
    ];
    for (final value in sizes) {
      expect(value % 8, 0, reason: '$value');
    }
  });

  test('type scale uses few sizes and 4-pt line heights', () {
    const allowedSizes = <double>[12, 14, 16, 20, 24, 28, 32, 44, 56];
    final slots = <String, TextStyle?>{
      'displayLarge': appTextTheme.displayLarge,
      'displayMedium': appTextTheme.displayMedium,
      'displaySmall': appTextTheme.displaySmall,
      'headlineLarge': appTextTheme.headlineLarge,
      'headlineMedium': appTextTheme.headlineMedium,
      'headlineSmall': appTextTheme.headlineSmall,
      'titleLarge': appTextTheme.titleLarge,
      'titleMedium': appTextTheme.titleMedium,
      'titleSmall': appTextTheme.titleSmall,
      'bodyLarge': appTextTheme.bodyLarge,
      'bodyMedium': appTextTheme.bodyMedium,
      'bodySmall': appTextTheme.bodySmall,
      'labelLarge': appTextTheme.labelLarge,
      'labelMedium': appTextTheme.labelMedium,
      'labelSmall': appTextTheme.labelSmall,
    };

    for (final entry in slots.entries) {
      final style = entry.value;
      expect(style, isNotNull, reason: entry.key);
      expect(
        allowedSizes,
        contains(style!.fontSize),
        reason: '${entry.key} font size',
      );
      expect(style.fontFamily, appFontFamily, reason: entry.key);
      final lineHeight = style.fontSize! * style.height!;
      expect(
        lineHeight,
        closeTo(lineHeight.roundToDouble(), .001),
        reason: '${entry.key} line height',
      );
      expect(
        lineHeight.round() % 4,
        0,
        reason: '${entry.key} line height',
      );
    }
  });

  test('both themes fill every slot and expose the semantic colors', () {
    for (final brightness in Brightness.values) {
      final theme = buildAppTheme(brightness);
      final slots = <TextStyle?>[
        theme.textTheme.displayLarge,
        theme.textTheme.displayMedium,
        theme.textTheme.displaySmall,
        theme.textTheme.headlineLarge,
        theme.textTheme.headlineMedium,
        theme.textTheme.headlineSmall,
        theme.textTheme.titleLarge,
        theme.textTheme.titleMedium,
        theme.textTheme.titleSmall,
        theme.textTheme.bodyLarge,
        theme.textTheme.bodyMedium,
        theme.textTheme.bodySmall,
        theme.textTheme.labelLarge,
        theme.textTheme.labelMedium,
        theme.textTheme.labelSmall,
      ];
      expect(slots.every((style) => style != null), isTrue);
      expect(theme.extension<AppColors>(), isNotNull);
      expect(theme.textTheme.bodyLarge?.fontSize, 16);
      expect(theme.textTheme.bodyLarge?.height, closeTo(1.5, .001));
      expect(theme.iconTheme.size, Sizes.iconMd);
      expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
    }
  });

  test('one brand colour, readable on every surface it is used on', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + .05;
      final y = b.computeLuminance() + .05;
      return x > y ? x / y : y / x;
    }

    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final scheme = theme.colorScheme;
      final colors = theme.extension<AppColors>()!;
      for (final surface in [
        theme.scaffoldBackgroundColor,
        scheme.surfaceContainerLow,
      ]) {
        for (final color in [
          scheme.primary,
          scheme.error,
          colors.textPrimary,
          colors.textSecondary,
        ]) {
          expect(contrast(color, surface), greaterThanOrEqualTo(4.5));
        }
      }
      expect(
        contrast(scheme.onPrimary, scheme.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(scheme.onSecondary, scheme.secondary),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  test('buttons meet the 48 minimum height', () {
    final theme = buildAppTheme(Brightness.light);
    expect(
      theme.filledButtonTheme.style?.minimumSize?.resolve({}),
      const Size(64, Sizes.controlLg),
    );
    expect(
      theme.outlinedButtonTheme.style?.minimumSize?.resolve({}),
      const Size(64, Sizes.controlLg),
    );
    expect(
      theme.textButtonTheme.style?.minimumSize?.resolve({}),
      const Size(48, Sizes.controlLg),
    );
  });
}
