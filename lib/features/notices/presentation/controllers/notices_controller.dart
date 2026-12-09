import 'package:notice_101/core/config/app_config.dart';
import 'package:notice_101/core/config/no_retry.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_outcomes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_controller.g.dart';

/// Owns the notice list and every change to its read flags.
///
/// Rules (see CLAUDE.md "State management rules"):
/// - Saves are optimistic: state changes first, then the repository is
///   called; a failure reverts only what that save changed.
/// - Double-tap guard: an id with a save in flight is ignored; mark-all has
///   its own flag.
/// - [refresh] keeps the current list on screen and overlays saves that are
///   still in flight onto the fresh data, so a refresh can't undo them.
@Riverpod(keepAlive: true, retry: noRetry)
class NoticesController extends _$NoticesController {
  /// Ids with a single save in flight.
  final Set<String> _inFlight = {};

  /// Optimistic flags not yet confirmed: id → isRead the user asked for.
  final Map<String, bool> _pending = {};

  bool _markAllInFlight = false;

  /// Bumped when a mark-all succeeds. A single save that started earlier and
  /// fails afterwards must not roll back: the server already has it read.
  int _markAllSuccesses = 0;

  /// Bumped by every fetch; a response from an older fetch is dropped.
  int _fetchGeneration = 0;

  NoticeRepository get _repository => ref.read(noticeRepositoryProvider);

  @override
  Future<List<Notice>> build() {
    _fetchGeneration++;
    return ref.watch(noticeRepositoryProvider).fetchNotices();
  }

  /// Retry from the Error state: shows the skeleton again, then the result.
  /// The skeleton stays at least `minRetryLoading`, so a request that fails
  /// instantly (offline) still gives visible feedback for the tap.
  Future<void> retry() async {
    state = const AsyncLoading();
    final generation = ++_fetchGeneration;
    final minimum = Future<void>.delayed(
      ref.read(appConfigProvider).minRetryLoading,
    );
    final result = await AsyncValue.guard(_repository.fetchNotices);
    await minimum;
    if (!ref.mounted || generation != _fetchGeneration) return;
    state = result.whenData(_overlayPending);
  }

  /// Pull to refresh. With notices on screen the list stays put while
  /// loading and a failure is returned (for a snackbar) instead of replacing
  /// the list with the Error state. With nothing to keep (no data, or an
  /// empty list) it behaves like [retry], so a failure shows the Error view.
  ///
  /// Returns the failure, or null on success.
  Future<NoticeFailure?> refresh() async {
    if (state.value?.isEmpty ?? true) {
      await retry();
      final error = state.error;
      return error is NoticeFailure ? error : null;
    }
    final generation = ++_fetchGeneration;
    try {
      final fresh = await _repository.fetchNotices();
      if (!ref.mounted || generation != _fetchGeneration) return null;
      state = AsyncData(_overlayPending(fresh));
      return null;
    } on NoticeFailure catch (failure) {
      return failure;
    }
  }

  /// Opens-and-reads: optimistic mark-as-read with rollback.
  Future<SaveOutcome> markRead(String id) => _saveOne(id, isRead: true);

  /// Swipe bonus: optimistic mark-as-unread with the same rules.
  Future<SaveOutcome> markUnread(String id) => _saveOne(id, isRead: false);

  /// Optimistic "mark all read". On failure every notice goes back to the
  /// exact flag it had before (a snapshot), except ones whose own save
  /// finished meanwhile.
  Future<SaveOutcome> markAllRead() async {
    final current = state.value;
    if (current == null || _markAllInFlight) return const SaveIgnored();

    final changed = {
      for (final n in current)
        if (!n.isRead && !_inFlight.contains(n.id)) n.id,
    };
    if (changed.isEmpty) return const SaveIgnored();

    // Snapshot of the flags this save is about to flip.
    final snapshot = {for (final id in changed) id: false};
    _setMarkAllInFlight(true);
    for (final id in changed) {
      _pending[id] = true;
    }
    _apply({for (final id in changed) id: true});
    final startedAt = DateTime.now();

    try {
      await _repository.markAllRead();
      _markAllSuccesses++;
      if (!ref.mounted) return const SaveSucceeded();
      // The server marked everything, including anything that was unread
      // for other reasons (e.g. a single save that failed meanwhile).
      _apply({for (final n in state.value ?? const <Notice>[]) n.id: true});
      return const SaveSucceeded();
    } on NoticeFailure catch (failure) {
      await _keepOptimisticVisible(startedAt);
      if (ref.mounted) _apply(snapshot);
      return SaveRolledBack(failure);
    } finally {
      changed.forEach(_pending.remove);
      if (ref.mounted) _setMarkAllInFlight(false);
    }
  }

  Future<SaveOutcome> _saveOne(String id, {required bool isRead}) async {
    final notice = state.value?.where((n) => n.id == id).firstOrNull;
    if (notice == null ||
        notice.isRead == isRead ||
        _inFlight.contains(id) ||
        _markAllInFlight) {
      return const SaveIgnored();
    }

    _inFlight.add(id);
    _pending[id] = isRead;
    _apply({id: isRead});
    final markAllSuccessesAtStart = _markAllSuccesses;
    final startedAt = DateTime.now();

    try {
      await (isRead ? _repository.markRead(id) : _repository.markUnread(id));
      return const SaveSucceeded();
    } on NoticeFailure catch (failure) {
      if (isRead && _markAllSuccesses != markAllSuccessesAtStart) {
        // A mark-all landed meanwhile, so the notice IS read on the server.
        return const SaveSucceeded();
      }
      await _keepOptimisticVisible(startedAt);
      // Revert ONLY this item; anything else that changed meanwhile stays.
      if (ref.mounted) _apply({id: !isRead});
      return SaveRolledBack(failure);
    } finally {
      _inFlight.remove(id);
      _pending.remove(id);
    }
  }

  /// Holds a rollback until the optimistic state has been visible for
  /// `minOptimisticVisible`. The in-flight guards stay set meanwhile, so
  /// extra taps are ignored instead of racing the rollback.
  Future<void> _keepOptimisticVisible(DateTime startedAt) async {
    final minimum = ref.read(appConfigProvider).minOptimisticVisible;
    final left = minimum - DateTime.now().difference(startedAt);
    if (left > Duration.zero) await Future<void>.delayed(left);
  }

  /// Sets read flags on the current list (no-op without data).
  void _apply(Map<String, bool> flags) {
    final current = state.value;
    if (current == null || flags.isEmpty) return;
    state = AsyncData([
      for (final n in current)
        if (flags[n.id] case final isRead? when isRead != n.isRead)
          n.copyWith(isRead: isRead)
        else
          n,
    ]);
  }

  List<Notice> _overlayPending(List<Notice> fresh) => [
    for (final n in fresh)
      if (_pending[n.id] case final isRead?) n.copyWith(isRead: isRead) else n,
  ];

  void _setMarkAllInFlight(bool value) {
    _markAllInFlight = value;
    ref.read(markAllInFlightProvider.notifier).set(value: value);
  }
}

/// Whether "Mark all read" is saving, so the app bar can disable it.
@Riverpod(keepAlive: true)
class MarkAllInFlight extends _$MarkAllInFlight {
  @override
  bool build() => false;

  void set({required bool value}) => state = value;
}
