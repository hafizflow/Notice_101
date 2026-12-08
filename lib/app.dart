import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/router/app_router.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/core/theme/theme_mode_controller.dart';

class NoticeApp extends ConsumerWidget {
  const NoticeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (_) => 'app.title'.tr(),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeControllerProvider),
      // easy_localization owns the locale; MaterialApp just follows it.
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      // Not `context.localizationDelegates`: easy_localization 3.0.8 still
      // returns the deprecated flutter/material delegates, which don't satisfy
      // material_ui widgets. Use its own delegate + material_ui's set.
      localizationsDelegates: [
        EasyLocalization.of(context)!.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
