import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'derived_providers.g.dart';

/// The list the screen shows: filtered, newest first.
@riverpod
List<Notice> visibleNotices(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value ?? const [];
  final filter = ref.watch(noticeFilterProvider);
  final visible = [
    for (final n in notices)
      if ((filter.category == null || n.category == filter.category) &&
          (filter.readFilter == ReadFilter.all ||
              !n.isRead ||
              filter.keptVisibleIds.contains(n.id)))
        n,
  ]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
  return visible;
}

/// Unread count for the badge. Counts every category: a badge that changes
/// with the category chip would be confusing (docs/PLAN.md A13).
@riverpod
int unreadCount(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value ?? const [];
  return notices.where((n) => !n.isRead).length;
}

/// Categories present in the loaded notices, in a fixed order, for the
/// category chips. The selected category always stays, even if a refresh
/// removed its last notice, so its chip is still there to deselect.
@riverpod
List<NoticeCategory> presentCategories(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value ?? const [];
  final selected = ref.watch(noticeFilterProvider).category;
  final present = {for (final n in notices) n.category, ?selected};
  return [
    for (final c in NoticeCategory.values)
      if (present.contains(c)) c,
  ];
}
