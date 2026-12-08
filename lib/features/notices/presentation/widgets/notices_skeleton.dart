import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/core/widgets/skeleton.dart';

/// Loading state: placeholder rows shaped like the wireframe (square tile +
/// two lines), shimmering.
class NoticesSkeleton extends StatelessWidget {
  const NoticesSkeleton({super.key});

  static const int _rows = 6;
  static const double _titleWidth = 0.85;
  static const double _metaWidth = 0.45;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Semantics(
      label: 'states.loading'.tr(),
      liveRegion: true,
      child: ExcludeSemantics(
        child: Shimmer(
          child: ListView.separated(
            key: const Key('notices-skeleton'),
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(spacing.lg),
            itemCount: _rows,
            separatorBuilder: (_, _) => SizedBox(height: spacing.md),
            itemBuilder: (_, _) => Row(
              children: [
                SkeletonBox(
                  width: spacing.iconTile + spacing.md,
                  height: spacing.iconTile + spacing.md,
                  radius: spacing.radiusLg,
                ),
                SizedBox(width: spacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(
                        height: spacing.skeletonLine,
                        widthFactor: _titleWidth,
                      ),
                      SizedBox(height: spacing.sm),
                      SkeletonBox(
                        height: spacing.skeletonLine,
                        widthFactor: _metaWidth,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
