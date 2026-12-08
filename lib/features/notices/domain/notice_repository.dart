import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_repository.g.dart';

/// The contract the presentation layer talks to.
///
/// Every method throws a `NoticeFailure` (and nothing else) on error.
abstract interface class NoticeRepository {
  /// All notices (or only unread ones), with the local read state merged in.
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  /// Marks one notice read on the server, then remembers it locally.
  Future<void> markRead(String id);

  /// Marks every notice read on the server, then remembers it locally.
  Future<void> markAllRead();

  /// Marks one notice unread (swipe bonus; uses the `/unread` extension).
  Future<void> markUnread(String id);
}

/// Declared here, typed as the abstract [NoticeRepository], so presentation
/// never imports the data layer. `main.dart` (the composition root) overrides
/// it with the real implementation; tests override it with a fake.
///
/// riverpod_annotation is pure Dart, so domain stays free of Flutter.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) => throw UnimplementedError(
  'noticeRepositoryProvider must be overridden at the composition root',
);
