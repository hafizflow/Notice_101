import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/core/storage/shared_preferences_provider.dart';
import 'package:notice_101/features/notices/data/notice_data_providers.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        // Composition root: the only place that connects domain to data.
        noticeRepositoryProvider.overrideWith(
          (ref) => ref.watch(noticeRepositoryImplProvider),
        ),
      ],
      child: EasyLocalization(
        supportedLocales: AppLocales.supported,
        fallbackLocale: AppLocales.en,
        path: AppLocales.translationsPath,
        // Match the device locale by language only, so bn_BD / en_GB pick
        // bn.json / en.json instead of falling back to English.
        useOnlyLangCode: true,
        // EasyLocalization stores the picked language and restores it on start.
        child: const NoticeApp(),
      ),
    ),
  );
}
