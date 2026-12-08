import 'package:notice_101/core/config/clock.dart';
import 'package:notice_101/core/network/network_providers.dart';
import 'package:notice_101/core/storage/read_state_store.dart';
import 'package:notice_101/features/notices/data/notice_remote_data_source.dart';
import 'package:notice_101/features/notices/data/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_data_providers.g.dart';

@Riverpod(keepAlive: true)
NoticeRemoteDataSource noticeRemoteDataSource(Ref ref) =>
    NoticeRemoteDataSource(ref.watch(dioProvider));

/// Typed as the abstract [NoticeRepository]; `main.dart` points the domain's
/// `noticeRepositoryProvider` here.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepositoryImpl(Ref ref) => NoticeRepositoryImpl(
  ref.watch(noticeRemoteDataSourceProvider),
  ref.watch(readStateStoreProvider),
  now: ref.watch(clockProvider).now,
);
