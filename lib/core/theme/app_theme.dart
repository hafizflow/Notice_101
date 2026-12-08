import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/app_colors.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/core/theme/palette.dart';

/// Light and dark [ThemeData] built from the brief's palette.
///
/// The scheme starts from `ColorScheme.fromSeed` (so every Material slot has a
/// sensible tone) and then pins the brand colours the brief asks for.
///
/// Contrast (WCAG AA, checked in Phase 6): text-bearing fills use
/// [Palette.primaryDeep] in light mode because white on the brand cyan is
/// only 3.7:1. The brand cyan stays the seed and the icon colour
/// (`AppColors.brandIcon`, 3.3:1 on the tint, enough for non-text).
abstract final class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: Palette.primary).copyWith(
      primary: Palette.primaryDeep,
      onPrimary: Palette.white,
      primaryContainer: Palette.tint,
      onPrimaryContainer: Palette.ink,
      surface: Palette.white,
      onSurface: Palette.ink,
      onSurfaceVariant: Palette.inkMuted,
      outline: Palette.inkMuted,
      outlineVariant: Palette.outline,
      error: Palette.error,
      onError: Palette.white,
      inverseSurface: Palette.ink,
      onInverseSurface: Palette.white,
    );
    return _build(scheme, AppColors.light);
  }

  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: Palette.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: Palette.darkPrimary,
          onPrimary: Palette.darkOnPrimary,
          primaryContainer: Palette.darkTint,
          onPrimaryContainer: Palette.darkText,
          surface: Palette.darkSurface,
          surfaceContainerLow: Palette.darkSurfaceHigh,
          onSurface: Palette.darkText,
          onSurfaceVariant: Palette.darkTextMuted,
          outline: Palette.darkTextMuted,
          outlineVariant: Palette.darkOutline,
          error: Palette.darkError,
          onError: Palette.darkOnPrimary,
          // Snackbars stay dark in dark mode so the orange action keeps contrast.
          inverseSurface: Palette.darkOutline,
          onInverseSurface: Palette.darkText,
        );
    return _build(scheme, AppColors.dark);
  }

  static ThemeData _build(ColorScheme scheme, AppColors colors) {
    const spacing = AppSpacing.regular;
    final base = ThemeData(colorScheme: scheme);
    // ThemeData.textTheme carries colours but no sizes: Theme.of merges the
    // size "geometry" in later. Component styles set here (app bar title,
    // chips, buttons) replace that whole style, so give them the geometry
    // now or they silently fall back to 14 px.
    final text = base.typography.englishLike.merge(base.textTheme);

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      extensions: <ThemeExtension<dynamic>>[spacing, colors],
      textTheme: base.textTheme.copyWith(
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: scheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radiusLg),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: scheme.outline)),
        side: BorderSide(color: scheme.outline),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        showCheckmark: false,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
        padding: EdgeInsets.symmetric(horizontal: spacing.xs),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          minimumSize: Size(spacing.minTapTarget * 2, spacing.minTapTarget),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.unreadAccent,
          minimumSize: Size(spacing.minTapTarget, spacing.minTapTarget),
          textStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: colors.snackbarAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radiusMd),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    );
  }
}

/// Short access to the theme extensions: `context.spacing.md`,
/// `context.appColors.unreadAccent`.
extension AppThemeX on BuildContext {
  AppSpacing get spacing =>
      Theme.of(this).extension<AppSpacing>() ?? AppSpacing.regular;

  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppColors.dark
          : AppColors.light);
}
