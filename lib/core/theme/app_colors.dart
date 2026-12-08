import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/palette.dart';

/// Semantic colours that `ColorScheme` has no slot for.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.unreadAccent,
    required this.readText,
    required this.mutedText,
    required this.iconTile,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.errorTint,
    required this.snackbarAction,
    required this.brandIcon,
  });

  /// "New" pill text and the unread dot.
  final Color unreadAccent;

  /// Faded title/meta text of a read notice.
  final Color readText;

  /// Secondary text (meta line, empty-state message).
  final Color mutedText;

  /// Background of the category icon tile and the empty-state circle.
  final Color iconTile;

  final Color skeletonBase;
  final Color skeletonHighlight;

  /// Background of the error-state circle.
  final Color errorTint;

  /// Action label on the (always dark) snackbar, e.g. RETRY.
  final Color snackbarAction;

  /// Brand cyan for icons (category tiles, empty state).
  final Color brandIcon;

  static const AppColors light = AppColors(
    unreadAccent: Palette.primaryDeep,
    readText: Palette.inkFaded,
    mutedText: Palette.inkMuted,
    iconTile: Palette.tint,
    skeletonBase: Palette.skeletonBase,
    skeletonHighlight: Palette.skeletonHighlight,
    errorTint: Palette.errorTint,
    snackbarAction: Palette.snackbarAction,
    brandIcon: Palette.primary,
  );

  static const AppColors dark = AppColors(
    unreadAccent: Palette.darkPrimary,
    readText: Palette.darkTextFaded,
    mutedText: Palette.darkTextMuted,
    iconTile: Palette.darkTint,
    skeletonBase: Palette.darkSkeletonBase,
    skeletonHighlight: Palette.darkSkeletonHighlight,
    errorTint: Palette.darkErrorTint,
    snackbarAction: Palette.snackbarAction,
    brandIcon: Palette.darkPrimary,
  );

  @override
  AppColors copyWith({
    Color? unreadAccent,
    Color? readText,
    Color? mutedText,
    Color? iconTile,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? errorTint,
    Color? snackbarAction,
    Color? brandIcon,
  }) {
    return AppColors(
      unreadAccent: unreadAccent ?? this.unreadAccent,
      readText: readText ?? this.readText,
      mutedText: mutedText ?? this.mutedText,
      iconTile: iconTile ?? this.iconTile,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      errorTint: errorTint ?? this.errorTint,
      snackbarAction: snackbarAction ?? this.snackbarAction,
      brandIcon: brandIcon ?? this.brandIcon,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      unreadAccent: Color.lerp(unreadAccent, other.unreadAccent, t)!,
      readText: Color.lerp(readText, other.readText, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      iconTile: Color.lerp(iconTile, other.iconTile, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t)!,
      brandIcon: Color.lerp(brandIcon, other.brandIcon, t)!,
    );
  }
}
