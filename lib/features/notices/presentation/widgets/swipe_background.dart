import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/app_theme.dart';

/// What a card reveals while swiped: the action that will happen.
class SwipeBackground extends StatelessWidget {
  const SwipeBackground({
    required this.markAsRead,
    required this.alignment,
    super.key,
  });

  /// True: swiping marks read. False: swiping marks unread.
  final bool markAsRead;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(spacing.radiusLg),
      ),
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.xl),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                markAsRead
                    ? Icons.mark_email_read_outlined
                    : Icons.mark_email_unread_outlined,
                color: scheme.onPrimaryContainer,
              ),
              SizedBox(width: spacing.sm),
              Flexible(
                child: Text(
                  markAsRead ? 'card.markRead'.tr() : 'card.markUnread'.tr(),
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
