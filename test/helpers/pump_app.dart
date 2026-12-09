import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app.dart';
import 'package:notice_101/core/config/app_config.dart';
import 'package:notice_101/core/config/clock.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_notice_repository.dart';

/// "Now" for widget tests: Wednesday 9 Dec 2026, 14:30.
final DateTime testNow = DateTime(2026, 12, 9, 14, 30);

/// Call from setUpAll in widget test files.
Future<void> initWidgetTestEnvironment() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();
}

/// Pumps the real app (router, theme, l10n) with a fake repository and a
/// frozen clock. Animations are disabled (as with the OS "reduce motion"
/// setting) so the shimmer doesn't keep `pumpAndSettle` busy.
Future<void> pumpNoticeApp(
  WidgetTester tester,
  FakeNoticeRepository repo, {
  Locale locale = AppLocales.en,
  double textScale = 1,
  Size? screenSize,
  ThemeMode? themeMode,
  bool settle = true,
  AppConfig config = AppConfig.instant,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  if (themeMode == ThemeMode.dark) {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
  }
  if (screenSize != null) {
    tester.view
      ..physicalSize = screenSize
      ..devicePixelRatio = 1;
  }
  addTearDown(() {
    tester.platformDispatcher.clearAllTestValues();
    tester.view.reset();
  });

  // EasyLocalization loads its JSON with real async I/O, which fake-async
  // test time never advances; let it finish in real time first.
  await tester.runAsync(() async {
    await tester.pumpWidget(_app(repo, locale, config));
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
}

Widget _app(FakeNoticeRepository repo, Locale locale, AppConfig config) {
  // A root container (not a nested ProviderScope with overrides), like
  // main.dart, so the overrides are not "scoped" providers.
  final container = ProviderContainer(
    overrides: [
      noticeRepositoryProvider.overrideWithValue(repo),
      clockProvider.overrideWithValue(Clock(testNow)),
      appConfigProvider.overrideWithValue(config),
    ],
  );
  addTearDown(container.dispose);
  return UncontrolledProviderScope(
    container: container,
    child: EasyLocalization(
      supportedLocales: AppLocales.supported,
      fallbackLocale: AppLocales.en,
      startLocale: locale,
      saveLocale: false,
      path: AppLocales.translationsPath,
      child: const NoticeApp(),
    ),
  );
}
