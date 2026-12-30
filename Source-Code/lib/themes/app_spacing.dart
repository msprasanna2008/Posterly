import 'package:material_ui/material_ui.dart';

/// Consistent spacing scale, radii and minimum touch target size.
class AppSpacing {
  const AppSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const double radiusSmall = 12;
  static const double radius = 16;
  static const double radiusLarge = 24;
  static const double radiusPill = 999;

  /// Accessibility guideline for minimum interactive target size.
  static const double minTouchTarget = 48;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: lg,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
}
