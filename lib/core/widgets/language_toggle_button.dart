import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/l10n/app_locales.dart';

/// App bar action that flips between English and Bangla.
///
/// The label names the language you switch TO ("বাং" while in English,
/// "EN" while in Bangla), which is the usual pattern for a two-language app.
class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    // "বাং" / "EN" read aloud is meaningless, so screen readers get the
    // full action ("Switch to English") instead.
    final action = 'language.tooltip'.tr();
    return Tooltip(
      message: action,
      excludeFromSemantics: true,
      child: TextButton(
        onPressed: () => context.setLocale(context.locale.toggled),
        child: Text('language.toggle'.tr(), semanticsLabel: action),
      ),
    );
  }
}
