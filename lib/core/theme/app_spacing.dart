import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Spacing, radii and sizes. Widgets read these through
/// `context.spacing` instead of using magic numbers.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xxs = 2,
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.xxl = 32,
    this.radiusSm = 8,
    this.radiusMd = 12,
    this.radiusLg = 16,
    this.iconTile = 48,
    this.stateIcon = 116,
    this.minTapTarget = 48,
    this.unreadDot = 8,
    this.skeletonLine = 14,
    this.iconGlyph = 24,
    this.stateIconGlyph = 48,
    this.badgeMinSize = 24,
  });

  final double xxs;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;

  final double radiusSm;
  final double radiusMd;
  final double radiusLg;

  /// Size of the square category icon tile on a card.
  final double iconTile;

  /// Diameter of the circle on the empty / error views.
  final double stateIcon;

  /// Material guideline minimum touch target.
  final double minTapTarget;

  final double unreadDot;
  final double skeletonLine;

  /// Icon size inside the category tile.
  final double iconGlyph;

  /// Icon size inside the empty / error circle.
  final double stateIconGlyph;

  /// Minimum width/height of the unread count badge.
  final double badgeMinSize;

  static const AppSpacing regular = AppSpacing();

  /// Only one spacing set exists, so there is nothing to override.
  @override
  AppSpacing copyWith() => this;

  @override
  AppSpacing lerp(covariant ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) return this;
    double l(double a, double b) => lerpDouble(a, b, t)!;
    return AppSpacing(
      xxs: l(xxs, other.xxs),
      xs: l(xs, other.xs),
      sm: l(sm, other.sm),
      md: l(md, other.md),
      lg: l(lg, other.lg),
      xl: l(xl, other.xl),
      xxl: l(xxl, other.xxl),
      radiusSm: l(radiusSm, other.radiusSm),
      radiusMd: l(radiusMd, other.radiusMd),
      radiusLg: l(radiusLg, other.radiusLg),
      iconTile: l(iconTile, other.iconTile),
      stateIcon: l(stateIcon, other.stateIcon),
      minTapTarget: l(minTapTarget, other.minTapTarget),
      unreadDot: l(unreadDot, other.unreadDot),
      skeletonLine: l(skeletonLine, other.skeletonLine),
      iconGlyph: l(iconGlyph, other.iconGlyph),
      stateIconGlyph: l(stateIconGlyph, other.stateIconGlyph),
      badgeMinSize: l(badgeMinSize, other.badgeMinSize),
    );
  }
}
