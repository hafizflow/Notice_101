import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/config/clock.dart';
import 'package:notice_101/core/l10n/relative_time.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/core/widgets/state_view.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/presentation/controllers/derived_providers.dart';
import 'package:notice_101/features/notices/presentation/controllers/expanded_notice.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/notice_actions.dart';
import 'package:notice_101/features/notices/presentation/widgets/attachment_chip.dart';
import 'package:notice_101/features/notices/presentation/widgets/category_visuals.dart';
import 'package:notice_101/features/notices/presentation/widgets/filter_chips_row.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_app_bar.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_skeleton.dart';
import 'package:notice_101/features/notices/presentation/widgets/swipe_background.dart';

/// The one screen: app bar, filter chips and the notice list with its
/// Loading / Empty / Caught-up / Error states.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = NoticeActions(ref, context);
    final hasNotices =
        ref.watch(noticesControllerProvider).value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: NoticesAppBar(onMarkAllRead: actions.onMarkAllRead),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasNotices) const FilterChipsRow(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: actions.onRefresh,
                child: _NoticesBody(actions: actions),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticesBody extends ConsumerWidget {
  const _NoticesBody({required this.actions});

  final NoticeActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noticesControllerProvider);
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    // Data first: during a refresh (or a failed refresh) the list stays.
    if (state.value case final notices?) {
      if (notices.isEmpty) {
        return StateView(
          icon: Icons.campaign_outlined,
          title: 'states.emptyTitle'.tr(),
          message: 'states.emptyMessage'.tr(),
        );
      }
      return _NoticeList(actions: actions);
    }
    // Loading wins over error: Riverpod keeps the previous error on the state
    // while a retry runs, and checking hasError first left the Error view up
    // for the whole load instead of showing the skeleton.
    if (state.isLoading) return const NoticesSkeleton();
    if (state.hasError) {
      return StateView(
        icon: Icons.warning_amber_rounded,
        iconColor: scheme.onSurfaceVariant,
        iconBackground: appColors.errorTint,
        title: 'states.errorTitle'.tr(),
        message: 'states.errorMessage'.tr(),
        action: FilledButton(
          onPressed: actions.onRetryLoad,
          child: Text('states.retry'.tr()),
        ),
      );
    }
    return const NoticesSkeleton();
  }
}

class _NoticeList extends ConsumerWidget {
  const _NoticeList({required this.actions});

  final NoticeActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = ref.watch(visibleNoticesProvider);
    final filter = ref.watch(noticeFilterProvider);
    final spacing = context.spacing;

    if (visible.isEmpty) {
      return filter.readFilter == ReadFilter.unread
          ? StateView(
              icon: Icons.done_all_rounded,
              title: 'states.caughtUpTitle'.tr(),
              message: 'states.caughtUpMessage'.tr(),
            )
          : StateView(
              icon: Icons.filter_alt_off_outlined,
              title: 'states.filteredEmptyTitle'.tr(),
              message: 'states.filteredEmptyMessage'.tr(),
            );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        spacing.lg,
        spacing.sm,
        spacing.lg,
        spacing.xl,
      ),
      itemCount: visible.length,
      separatorBuilder: (_, _) => SizedBox(height: spacing.md),
      itemBuilder: (context, index) =>
          _NoticeTile(notice: visible[index], actions: actions),
    );
  }
}

/// Connects one card to state: expanded flag, meta text and tap handler.
class _NoticeTile extends ConsumerWidget {
  const _NoticeTile({required this.notice, required this.actions});

  final Notice notice;
  final NoticeActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expanded = ref.watch(
      expandedNoticeIdProvider.select((id) => id == notice.id),
    );
    final language = context.locale.languageCode;
    final time = formatRelativeTime(
      notice.publishedAt,
      now: ref.watch(clockProvider).now(),
      languageCode: language,
    );
    final markAsRead = !notice.isRead;
    return Dismissible(
      key: ValueKey('swipe-${notice.id}'),
      // Swiping flips read/unread; the card itself never leaves the list
      // (returning false snaps it back), the filter decides visibility.
      confirmDismiss: (_) async {
        unawaited(actions.onToggleRead(notice));
        return false;
      },
      background: SwipeBackground(
        markAsRead: markAsRead,
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: SwipeBackground(
        markAsRead: markAsRead,
        alignment: AlignmentDirectional.centerEnd,
      ),
      child: NoticeCard(
        notice: notice,
        meta: 'card.meta'.tr(
          namedArgs: {'time': time, 'category': notice.category.label},
        ),
        languageCode: language,
        expanded: expanded,
        onTap: () => actions.onNoticeTap(notice),
        onToggleRead: () => actions.onToggleRead(notice),
        footer: switch (notice.link) {
          final link? => AttachmentChip(link: link),
          null => null,
        },
      ),
    );
  }
}
