import 'package:material_ui/material_ui.dart';

/// The two locales the app ships with. English is the fallback.
abstract final class AppLocales {
  static const Locale en = Locale('en');
  static const Locale bn = Locale('bn');
  static const List<Locale> supported = [en, bn];
  static const String translationsPath = 'assets/translations';
}

extension LocaleX on Locale {
  bool get isBangla => languageCode == AppLocales.bn.languageCode;

  /// The locale the app bar toggle switches to.
  Locale get toggled => isBangla ? AppLocales.en : AppLocales.bn;
}
