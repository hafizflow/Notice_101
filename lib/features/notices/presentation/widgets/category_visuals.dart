import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';

extension NoticeCategoryVisuals on NoticeCategory {
  String get label => 'categories.$name'.tr();

  /// Matches the wireframe: megaphone for exams, camera for classes,
  /// document for general.
  IconData get icon => switch (this) {
    NoticeCategory.exams => Icons.campaign_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.description_outlined,
    NoticeCategory.payments => Icons.payments_outlined,
    NoticeCategory.unknown => Icons.notifications_none_outlined,
  };
}

/// The rounded tile with the category icon at the start of a card.
class CategoryIconTile extends StatelessWidget {
  const CategoryIconTile({required this.category, super.key});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return ExcludeSemantics(
      child: Container(
        width: spacing.iconTile,
        height: spacing.iconTile,
        decoration: BoxDecoration(
          color: context.appColors.iconTile,
          borderRadius: BorderRadius.circular(spacing.radiusMd),
        ),
        child: Icon(
          category.icon,
          size: spacing.iconGlyph,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
