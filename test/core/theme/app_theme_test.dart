import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_colors.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/core/theme/palette.dart';

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    test('$name theme registers AppSpacing and AppColors', () {
      expect(theme.extension<AppSpacing>(), isNotNull);
      expect(theme.extension<AppColors>(), isNotNull);
    });
  }

  test('light theme uses the brief palette', () {
    final scheme = AppTheme.light.colorScheme;
    expect(scheme.primary, Palette.primaryDeep, reason: 'AA contrast');
    expect(AppColors.light.brandIcon, Palette.primary);
    expect(scheme.onSurface, Palette.ink);
    expect(scheme.error, Palette.error);
    expect(scheme.primaryContainer, Palette.tint);
  });

  test('dark theme is dark', () {
    expect(AppTheme.dark.brightness, Brightness.dark);
  });
}
