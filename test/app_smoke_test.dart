import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/core/storage/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('boots in English and toggles to Bangla', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: EasyLocalization(
          supportedLocales: AppLocales.supported,
          fallbackLocale: AppLocales.en,
          startLocale: AppLocales.en,
          path: AppLocales.translationsPath,
          child: const NoticeApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Notices'), findsOneWidget);

    await tester.tap(find.text('বাং'));
    await tester.pumpAndSettle();
    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
  });
}
