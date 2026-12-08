import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/presentation/widgets/category_visuals.dart';
import 'package:notice_101/features/notices/presentation/widgets/new_pill.dart';

/// One notice. Tap to expand in place (AnimatedSize, no detail route).
///
/// Unread: bold title, "• New" pill, and a screen-reader label that starts
/// with "Unread notice". Read: the whole header fades back.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.meta,
    required this.languageCode,
    required this.expanded,
    required this.onTap,
    required this.onToggleRead,
    this.footer,
    super.key,
  });

  final Notice notice;

  /// "2 h ago · Exams", already localized.
  final String meta;
  final String languageCode;
  final bool expanded;
  final VoidCallback onTap;

  /// Exposed to screen readers as a custom action, since swiping is not
  /// discoverable without sight.
  final VoidCallback onToggleRead;

  /// Extra content under the body when expanded (e.g. attachment chip).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final title = notice.title.resolve(languageCode);
    final unread = !notice.isRead;

    // MergeSemantics: one screen-reader node per card, carrying the label
    // below AND the InkWell's tap action (otherwise the tap lands on a
    // separate, unlabelled node).
    return MergeSemantics(
      child: Semantics(
        button: true,
        expanded: expanded,
        label: unread
            ? 'card.unreadLabel'.tr(namedArgs: {'title': title, 'meta': meta})
            : 'card.readLabel'.tr(namedArgs: {'title': title, 'meta': meta}),
        hint: expanded ? 'card.collapseHint'.tr() : 'card.expandHint'.tr(),
        customSemanticsActions: {
          CustomSemanticsAction(
            label: unread ? 'card.markRead'.tr() : 'card.markUnread'.tr(),
          ): onToggleRead,
        },
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExcludeSemantics(
                    child: _Header(
                      notice: notice,
                      title: title,
                      meta: meta,
                      unread: unread,
                      // The open card stays at full strength while you read it
                      // (wireframe "Notice opened"); it fades once closed.
                      emphasized: unread || expanded,
                    ),
                  ),
                  AnimatedSize(
                    duration: kThemeAnimationDuration,
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: expanded
                        ? _Body(
                            text: notice.body.resolve(languageCode),
                            footer: footer,
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.notice,
    required this.title,
    required this.meta,
    required this.unread,
    required this.emphasized,
  });

  final Notice notice;
  final String title;
  final String meta;
  final bool unread;

  /// Full-strength text: unread, or read but open.
  final bool emphasized;

  static const double _readOpacity = 0.55;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final text = Theme.of(context).textTheme;
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Only the decorative tile fades by opacity; the text fades by
        // colour and weight so it still meets 4.5:1 contrast.
        AnimatedOpacity(
          opacity: emphasized ? 1 : _readOpacity,
          duration: kThemeAnimationDuration,
          child: CategoryIconTile(category: notice.category),
        ),
        SizedBox(width: spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: text.titleMedium?.copyWith(
                  fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
                  color: emphasized ? scheme.onSurface : colors.readText,
                ),
              ),
              SizedBox(height: spacing.xxs),
              Text(
                meta,
                style: text.bodyMedium?.copyWith(
                  color: emphasized ? colors.mutedText : colors.readText,
                ),
              ),
            ],
          ),
        ),
        if (unread) ...[SizedBox(width: spacing.sm), const NewPill()],
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.text, this.footer});

  final String text;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Padding(
      padding: EdgeInsets.only(top: spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1),
          SizedBox(height: spacing.md),
          Text(text, style: Theme.of(context).textTheme.bodyLarge),
          if (footer case final footer?) ...[
            SizedBox(height: spacing.md),
            footer,
          ],
        ],
      ),
    );
  }
}
