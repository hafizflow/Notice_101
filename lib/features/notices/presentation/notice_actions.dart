import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/presentation/controllers/expanded_notice.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_outcomes.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

/// What the screen does in response to taps. Kept out of `build` so widgets
/// only wire callbacks, and the feedback rules (which snackbar, when to
/// collapse) live in one place.
///
/// Built with the SCREEN's ref and context (not a list tile's): a tile can
/// be scrolled away or filtered out while its save is in flight, and using a
/// disposed widget's ref after the await would throw.
class NoticeActions {
  NoticeActions(this._ref, this._context);

  final WidgetRef _ref;
  final BuildContext _context;

  NoticesController get _controller =>
      _ref.read(noticesControllerProvider.notifier);

  /// Tap on a card: toggle it; opening an unread notice marks it read.
  Future<void> onNoticeTap(Notice notice) async {
    final opened = _ref
        .read(expandedNoticeIdProvider.notifier)
        .toggle(notice.id);
    if (!opened || notice.isRead) return;
    await _readOpened(notice);
  }

  /// The "read" half of a tap on an open card. Retry runs it again after a
  /// rollback, so keepVisible must be part of it: otherwise the Unread
  /// filter would drop the card as soon as the retry succeeds.
  Future<void> _readOpened(Notice notice) {
    _ref.read(noticeFilterProvider.notifier).keepVisible(notice.id);
    return _markRead(notice);
  }

  Future<void> _markRead(Notice notice) async {
    final messenger = ScaffoldMessenger.of(_context);
    final view = View.of(_context);
    final direction = Directionality.of(_context);
    final languageCode = _context.locale.languageCode;

    final outcome = await _controller.markRead(notice.id);
    if (outcome is! SaveRolledBack) return;

    // Undo the whole tap, like the wireframe: unread again AND closed.
    _ref.read(expandedNoticeIdProvider.notifier).collapse(notice.id);
    // Snackbar first: the announcement is a platform call and must never
    // be able to hold the visible feedback back.
    _showFailure(
      messenger,
      'feedback.markReadFailed'.tr(),
      onRetry: () {
        // The rollback closed the card; Retry redoes the whole tap.
        _ref.read(expandedNoticeIdProvider.notifier).open(notice.id);
        unawaited(_readOpened(notice));
      },
    );
    _announce(
      SemanticsService.sendAnnouncement(
        view,
        'feedback.rolledBackAnnouncement'.tr(
          args: [notice.title.resolve(languageCode)],
        ),
        direction,
      ),
    );
  }

  /// Screen-reader announcement; fire and forget, failures are ignored.
  void _announce(Future<void> announcement) =>
      unawaited(announcement.catchError((_) {}));

  /// Swipe (or the screen-reader action): flip read/unread, with Undo.
  Future<void> onToggleRead(Notice notice) =>
      _setRead(notice, isRead: !notice.isRead, offerUndo: true);

  Future<void> _setRead(
    Notice notice, {
    required bool isRead,
    required bool offerUndo,
  }) async {
    final messenger = ScaffoldMessenger.of(_context);
    final view = View.of(_context);
    final direction = Directionality.of(_context);
    final languageCode = _context.locale.languageCode;

    if (!isRead) {
      // An open card means "I'm reading it"; marking unread closes it.
      _ref.read(expandedNoticeIdProvider.notifier).collapse(notice.id);
    }
    final save = isRead
        ? _controller.markRead(notice.id)
        : _controller.markUnread(notice.id);

    // The controller applies an accepted change synchronously; if the flag
    // didn't move, the save was ignored (double swipe, mark-all in flight)
    // and claiming "Marked as read" would be a lie.
    final applied =
        _ref
            .read(noticesControllerProvider)
            .value
            ?.where((n) => n.id == notice.id)
            .firstOrNull
            ?.isRead ==
        isRead;
    if (offerUndo && applied) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              isRead
                  ? 'feedback.markedRead'.tr()
                  : 'feedback.markedUnread'.tr(),
            ),
            action: SnackBarAction(
              label: 'feedback.undo'.tr(),
              // Wait for the first save, or the in-flight guard would
              // ignore the undo.
              onPressed: () async {
                await save;
                await _setRead(notice, isRead: !isRead, offerUndo: false);
              },
            ),
          ),
        );
    }

    final outcome = await save;
    if (outcome is! SaveRolledBack) return;
    _showFailure(
      messenger,
      isRead
          ? 'feedback.markReadFailed'.tr()
          : 'feedback.markUnreadFailed'.tr(),
      onRetry: () => _setRead(notice, isRead: isRead, offerUndo: false),
    );
    _announce(
      SemanticsService.sendAnnouncement(
        view,
        isRead
            ? 'feedback.rolledBackAnnouncement'.tr(
                args: [notice.title.resolve(languageCode)],
              )
            : 'feedback.markUnreadFailed'.tr(),
        direction,
      ),
    );
  }

  Future<void> onMarkAllRead() async {
    final messenger = ScaffoldMessenger.of(_context);
    final outcome = await _controller.markAllRead();
    if (outcome is SaveRolledBack) {
      _collapseIfUnread();
      _showFailure(
        messenger,
        'feedback.markAllReadFailed'.tr(),
        onRetry: onMarkAllRead,
      );
    }
  }

  /// Pull to refresh. With data on screen a failure is a snackbar; without
  /// data the controller shows the Error state itself.
  Future<void> onRefresh() async {
    final messenger = ScaffoldMessenger.of(_context);
    final hadData = _ref.read(noticesControllerProvider).hasValue;
    final failure = await _controller.refresh();
    _ref.read(noticeFilterProvider.notifier).releaseKeptVisible();
    if (failure != null && hadData) {
      _showFailure(
        messenger,
        'feedback.refreshFailed'.tr(),
        onRetry: onRefresh,
      );
    }
  }

  Future<void> onRetryLoad() => _controller.retry();

  /// Keeps the rule "an open card is a read card" after a rollback.
  void _collapseIfUnread() {
    final openId = _ref.read(expandedNoticeIdProvider);
    if (openId == null) return;
    final open = _ref
        .read(noticesControllerProvider)
        .value
        ?.where((n) => n.id == openId)
        .firstOrNull;
    if (open != null && !open.isRead) {
      _ref.read(expandedNoticeIdProvider.notifier).collapse(openId);
    }
  }

  void _showFailure(
    ScaffoldMessengerState messenger,
    String message, {
    required VoidCallback onRetry,
  }) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: 'feedback.retry'.tr(),
            onPressed: onRetry,
          ),
        ),
      );
  }
}
