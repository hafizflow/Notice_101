import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/debug/debug_switches.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/core/theme/theme_mode_controller.dart';

/// App bar action that opens the debug sheet. Renders nothing outside
/// debug builds, so release builds have no way to inject failures.
class DebugSheetButton extends StatelessWidget {
  const DebugSheetButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    return IconButton(
      tooltip: 'debug.tooltip'.tr(),
      icon: const Icon(Icons.bug_report_outlined),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => const DebugSheet(),
      ),
    );
  }
}

class DebugSheet extends ConsumerWidget {
  const DebugSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final switches = ref.watch(debugSwitchesProvider);
    final notifier = ref.read(debugSwitchesProvider.notifier);
    final themeMode = ref.watch(themeModeControllerProvider);
    final spacing = context.spacing;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.lg),
              child: Text(
                'debug.title'.tr(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            SwitchListTile(
              title: Text('debug.failNextLoad'.tr()),
              subtitle: Text('debug.failNextLoadHint'.tr()),
              value: switches.failNextLoad,
              onChanged: notifier.setFailNextLoad,
            ),
            SwitchListTile(
              title: Text('debug.failNextSave'.tr()),
              subtitle: Text('debug.failNextSaveHint'.tr()),
              value: switches.failNextSave,
              onChanged: notifier.setFailNextSave,
            ),
            SwitchListTile(
              title: Text('debug.forceEmpty'.tr()),
              subtitle: Text('debug.forceEmptyHint'.tr()),
              value: switches.forceEmpty,
              onChanged: notifier.setForceEmpty,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.lg,
                spacing.md,
                spacing.lg,
                spacing.sm,
              ),
              child: Text('debug.theme'.tr()),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.lg),
              child: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text('debug.themeSystem'.tr()),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text('debug.themeLight'.tr()),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text('debug.themeDark'.tr()),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (s) => ref
                    .read(themeModeControllerProvider.notifier)
                    .set(s.single),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
