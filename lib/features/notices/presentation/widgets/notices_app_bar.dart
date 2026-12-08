import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/debug/debug_sheet.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/core/widgets/language_toggle_button.dart';
import 'package:notice_101/features/notices/presentation/controllers/derived_providers.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/widgets/unread_badge.dart';

/// "Notices" + unread badge, then Mark all read, language and (debug only)
/// the debug sheet.
class NoticesAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const NoticesAppBar({required this.onMarkAllRead, super.key});

  final VoidCallback onMarkAllRead;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasNotices =
        ref.watch(noticesControllerProvider).value?.isNotEmpty ?? false;
    final unread = ref.watch(unreadCountProvider);
    final saving = ref.watch(markAllInFlightProvider);
    final spacing = context.spacing;

    return AppBar(
      title: Row(
        children: [
          Flexible(
            child: Semantics(
              header: true,
              child: Text(
                'notices.title'.tr(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          SizedBox(width: spacing.sm),
          const UnreadBadge(),
        ],
      ),
      actions: [
        // Like the wireframe, Mark all read only appears with a list.
        if (hasNotices)
          _MarkAllReadButton(
            onPressed: unread == 0 || saving ? null : onMarkAllRead,
          ),
        const LanguageToggleButton(),
        const DebugSheetButton(),
        SizedBox(width: spacing.xs),
      ],
    );
  }
}

/// The wireframe's text button. On a narrow phone with large text the
/// label would push the app bar past the screen edge, so it becomes an icon
/// button with the same label as tooltip and screen-reader text.
class _MarkAllReadButton extends StatelessWidget {
  const _MarkAllReadButton({required this.onPressed});

  final VoidCallback? onPressed;

  static const double _narrowWidth = 400;
  static const double _largeTextScale = 1.1;

  @override
  Widget build(BuildContext context) {
    final label = 'notices.markAllRead'.tr();
    final compact =
        MediaQuery.sizeOf(context).width < _narrowWidth &&
        MediaQuery.textScalerOf(context).scale(1) > _largeTextScale;
    if (compact) {
      return IconButton(
        tooltip: label,
        onPressed: onPressed,
        icon: const Icon(Icons.done_all_rounded),
      );
    }
    return TextButton(onPressed: onPressed, child: Text(label));
  }
}
