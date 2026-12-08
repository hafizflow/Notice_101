import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/core/widgets/language_toggle_button.dart';

/// Placeholder until Phase 4 builds the real screen.
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('notices.title'.tr()),
        actions: const [LanguageToggleButton()],
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(context.spacing.lg),
          child: Text(
            'states.emptyTitle'.tr(),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}
