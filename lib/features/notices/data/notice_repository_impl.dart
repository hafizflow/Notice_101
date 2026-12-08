import 'package:dio/dio.dart';

import 'package:notice_101/core/error/app_exception.dart';
import 'package:notice_101/core/storage/read_state_store.dart';
import 'package:notice_101/features/notices/data/notice_mapper.dart';
import 'package:notice_101/features/notices/data/notice_remote_data_source.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this._remote, this._store, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final NoticeRemoteDataSource _remote;
  final ReadStateStore _store;

  /// Fallback "server time" if the response's is unreadable (injectable
  /// for tests, wired to the app Clock).
  final DateTime Function() _now;

  /// Ids from the last fetch. `markAllRead()` takes no ids (the endpoint
  /// is global), but local storage needs to know which ids to remember.
  Set<String> _knownIds = const {};

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) => _guard(
    () async {
      final response = await _remote.getNotices(unreadOnly: unreadOnly);
      final serverTime =
          DateTime.tryParse(response.serverTime)?.toLocal() ?? _now();
      final overrides = _store.readOverrides();
      final notices = [
        for (final dto in response.notices)
          dto.toEntity(serverTime: serverTime, readOverride: overrides[dto.id]),
      ];
      if (!unreadOnly) _knownIds = {for (final n in notices) n.id};
      // A local "read" can hide an item the server still calls unread.
      return unreadOnly ? notices.where((n) => !n.isRead).toList() : notices;
    },
  );

  @override
  Future<void> markRead(String id) => _guard(() async {
    await _remote.markRead(id);
    // Persist only after the server said yes, so a failed save leaves no
    // trace that a restart could resurrect.
    await _store.setRead([id], isRead: true);
  });

  @override
  Future<void> markUnread(String id) => _guard(() async {
    await _remote.markUnread(id);
    // Stored as an explicit `false` so it beats a seed that says read.
    await _store.setRead([id], isRead: false);
  });

  @override
  Future<void> markAllRead() => _guard(() async {
    await _remote.markAllRead();
    await _store.setRead(_knownIds, isRead: true);
  });

  /// The one place errors are translated: whatever goes wrong below, callers
  /// only ever see a [NoticeFailure].
  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DioException catch (e) {
      throw switch (AppException.fromDio(e)) {
        NetworkException() => const NetworkFailure(),
        ServerException(:final statusCode) => ServerFailure(statusCode),
        UnknownException() => const UnknownFailure(),
      };
    } on NoticeFailure {
      rethrow;
    } catch (_) {
      // Malformed JSON (TypeError / FormatException) and the like.
      throw const UnknownFailure();
    }
  }
}
