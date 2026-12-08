import 'dart:async';

import 'package:notice_101/features/notices/domain/localized_text.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';

Notice testNotice(
  String id, {
  bool isRead = false,
  NoticeCategory category = NoticeCategory.general,
  DateTime? publishedAt,
  String? link,
}) => Notice(
  id: id,
  category: category,
  title: LocalizedText(en: 'Title $id', bn: 'শিরোনাম $id'),
  body: LocalizedText(en: 'Body of $id', bn: 'বিস্তারিত $id'),
  publishedAt: publishedAt ?? DateTime(2026, 12, 9, 9),
  isRead: isRead,
  link: link,
);

/// In-memory repository with knobs for failures and timing.
///
/// Set a `*Gate` completer to hold a call open (to test what happens while a
/// save or fetch is in flight); failures are one-shot like the debug switches.
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(List<Notice> notices) : serverNotices = [...notices];

  /// What the "server" returns on the next fetch.
  List<Notice> serverNotices;

  NoticeFailure? failNextFetch;
  NoticeFailure? failNextSave;
  Completer<void>? fetchGate;
  Completer<void>? saveGate;

  int fetchCalls = 0;
  final List<String> markReadCalls = [];
  final List<String> markUnreadCalls = [];
  int markAllCalls = 0;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    fetchCalls++;
    await fetchGate?.future;
    final failure = failNextFetch;
    failNextFetch = null;
    if (failure != null) throw failure;
    return [
      for (final n in serverNotices)
        if (!unreadOnly || !n.isRead) n,
    ];
  }

  @override
  Future<void> markRead(String id) async {
    markReadCalls.add(id);
    await _save(() => _setServer({id}, isRead: true));
  }

  @override
  Future<void> markUnread(String id) async {
    markUnreadCalls.add(id);
    await _save(() => _setServer({id}, isRead: false));
  }

  @override
  Future<void> markAllRead() async {
    markAllCalls++;
    await _save(
      () => _setServer({for (final n in serverNotices) n.id}, isRead: true),
    );
  }

  Future<void> _save(void Function() apply) async {
    await saveGate?.future;
    final failure = failNextSave;
    failNextSave = null;
    if (failure != null) throw failure;
    apply();
  }

  void _setServer(Set<String> ids, {required bool isRead}) {
    serverNotices = [
      for (final n in serverNotices)
        ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
    ];
  }
}
