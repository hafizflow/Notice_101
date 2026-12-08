import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/app_theme.dart';

/// "• New" marker for unread notices. The dot + word mean unread is visible
/// without relying on colour (brief: "Unread is obvious without colour alone").
class NewPill extends StatelessWidget {
  const NewPill({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.appColors;
    return ExcludeSemantics(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.sm,
          vertical: spacing.xxs,
        ),
        decoration: BoxDecoration(
          color: colors.iconTile,
          borderRadius: BorderRadius.circular(spacing.radiusLg),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: spacing.unreadDot,
              height: spacing.unreadDot,
              decoration: BoxDecoration(
                color: colors.unreadAccent,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: spacing.xs),
            Text(
              'card.new'.tr(),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: colors.unreadAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
