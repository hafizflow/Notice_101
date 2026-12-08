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
    _ref.read(noticeFilterProvider.notifier).keepVisible(notice.id);
    await _markRead(notice);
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
    await SemanticsService.sendAnnouncement(
      view,
      'feedback.rolledBackAnnouncement'.tr(
        args: [notice.title.resolve(languageCode)],
      ),
      direction,
    );
    _showFailure(
      messenger,
      'feedback.markReadFailed'.tr(),
      onRetry: () => _markRead(notice),
    );
  }

  Future<void> onMarkAllRead() async {
    final messenger = ScaffoldMessenger.of(_context);
    final outcome = await _controller.markAllRead();
    if (outcome is SaveRolledBack) {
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
