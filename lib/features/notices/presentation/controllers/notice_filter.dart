import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_filter.freezed.dart';
part 'notice_filter.g.dart';

enum ReadFilter { all, unread }

/// Freezed for value equality: assigning an equal state doesn't notify
/// listeners, and tests can compare states directly.
@freezed
abstract class NoticeFilterState with _$NoticeFilterState {
  const factory NoticeFilterState({
    @Default(ReadFilter.all) ReadFilter readFilter,

    /// Null means every category.
    NoticeCategory? category,

    /// Notices read while the Unread filter is on. They stay in the list
    /// until the filter changes or the list refreshes, so a card doesn't
    /// vanish under your finger while you read it (docs/PLAN.md A10).
    @Default(<String>{}) Set<String> keptVisibleIds,
  }) = _NoticeFilterState;
}

@Riverpod(keepAlive: true)
class NoticeFilter extends _$NoticeFilter {
  @override
  NoticeFilterState build() => const NoticeFilterState();

  void setReadFilter(ReadFilter filter) {
    if (filter == state.readFilter) return;
    state = NoticeFilterState(readFilter: filter, category: state.category);
  }

  /// Selecting the active category again clears it (chips act as toggles).
  void toggleCategory(NoticeCategory category) {
    state = NoticeFilterState(
      readFilter: state.readFilter,
      category: state.category == category ? null : category,
    );
  }

  /// Called when a notice is opened, so the Unread view keeps showing it.
  void keepVisible(String id) {
    if (state.readFilter != ReadFilter.unread) return;
    state = state.copyWith(keptVisibleIds: {...state.keptVisibleIds, id});
  }

  /// Called after a refresh: the list is rebuilt from scratch.
  void releaseKeptVisible() {
    if (state.keptVisibleIds.isEmpty) return;
    state = state.copyWith(keptVisibleIds: const {});
  }
}
