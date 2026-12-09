import 'package:authora/design_system/tokens.dart';

/// Compatibility aliases for the pre-8-point scale.
///
/// New code uses [Space], [Radii] and [Sizes] from
/// `package:authora/design_system/tokens.dart`. These aliases keep the old
/// call sites on the grid for one release cycle; remove them after the
/// screen-level migration.
abstract final class AppSpace {
  static const double xs = Space.s1;
  static const double sm = Space.s1;
  static const double md = Space.s2;
  static const double lg = Space.s2;
  static const double xl = Space.s3;
  static const double xxl = Space.s4;
}

/// Compatibility aliases for the pre-8-point radii.
abstract final class AppRadius {
  static const double control = Radii.sm;
  static const double card = Radii.md;
  static const double sheet = Radii.lg;
  static const double pill = Radii.full;
}
