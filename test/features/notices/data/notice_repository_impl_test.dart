import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/storage/read_state_store.dart';
import 'package:notice_101/features/notices/data/notice_dto.dart';
import 'package:notice_101/features/notices/data/notice_mapper.dart';
import 'package:notice_101/features/notices/data/notice_remote_data_source.dart';
import 'package:notice_101/features/notices/data/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/mock_backend.dart';

void main() {
  late TestSwitches switches;
  late SharedPreferences prefs;
  late ReadStateStore store;

  NoticeRepositoryImpl repoWith(HttpClientAdapter adapter) =>
      NoticeRepositoryImpl(
        NoticeRemoteDataSource(buildDio(adapter, switches)),
        store,
      );

  setUp(() async {
    switches = TestSwitches();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = ReadStateStore(prefs);
  });

  group('mapping', () {
    test('maps DTOs to entities', () async {
      final notices = await repoWith(buildAdapter(switches)).fetchNotices();
      expect(notices, hasLength(12));

      final n1 = notices.first;
      expect(n1.id, 'n_001');
      expect(n1.category, NoticeCategory.classes);
      expect(n1.title.en, 'Class rescheduled');
      expect(n1.title.resolve('bn'), 'ক্লাসের সময় পরিবর্তন');
      expect(n1.publishedAt, DateTime(2026, 12, 9, 9, 45));
      expect(n1.isRead, isFalse);
      expect(n1.link, isNull);

      final n6 = notices.firstWhere((n) => n.id == 'n_006');
      expect(n6.link, 'https://example.com/notice101/exam-routine.pdf');
      expect(n6.category, NoticeCategory.exams);
    });

    test('unknown category falls back to unknown', () {
      const dto = NoticeDto(
        id: 'x',
        category: 'sports',
        titleEn: 't',
        titleBn: 't',
        bodyEn: 'b',
        bodyBn: 'b',
        publishedAt: '10:00:00',
        isRead: false,
        link: '  ',
      );
      final notice = dto.toEntity(serverTime: DateTime(2026, 12, 9, 12));
      expect(notice.category, NoticeCategory.unknown);
      expect(notice.link, isNull, reason: 'blank link is no link');
    });
  });

  group('local read-state merge', () {
    test('a local read wins over a server unread', () async {
      await store.setRead(['n_001'], isRead: true);
      final notices = await repoWith(buildAdapter(switches)).fetchNotices();
      expect(notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
    });

    test('a local unread wins over a server read', () async {
      await store.setRead(['n_002'], isRead: false);
      final notices = await repoWith(buildAdapter(switches)).fetchNotices();
      expect(notices.firstWhere((n) => n.id == 'n_002').isRead, isFalse);
    });

    test('unreadOnly drops items read locally', () async {
      await store.setRead(['n_001'], isRead: true);
      final unread = await repoWith(buildAdapter(switches))
          .fetchNotices(unreadOnly: true);
      expect(unread.map((n) => n.id), isNot(contains('n_001')));
      expect(unread, hasLength(5));
    });
  });

  group('persistence', () {
    test('markRead persists, and survives a restart of the mock', () async {
      await repoWith(buildAdapter(switches)).markRead('n_003');
      expect(store.readOverrides(), {'n_003': true});

      // "Restart": a fresh mock (seed memory) but the same device storage.
      final restarted = await repoWith(buildAdapter(switches)).fetchNotices();
      expect(restarted.firstWhere((n) => n.id == 'n_003').isRead, isTrue);
    });

    test(
      'markUnread persists an explicit unread that beats the seed',
      () async {
        // n_002 is read in the seed.
        await repoWith(buildAdapter(switches)).markUnread('n_002');
        expect(store.readOverrides(), {'n_002': false});

        final restarted = await repoWith(buildAdapter(switches)).fetchNotices();
        expect(restarted.firstWhere((n) => n.id == 'n_002').isRead, isFalse);
      },
    );

    test('markAllRead persists every fetched id', () async {
      final repo = repoWith(buildAdapter(switches));
      await repo.fetchNotices();
      await repo.markAllRead();
      expect(store.readOverrides().length, 12);
      expect(store.readOverrides().values.every((v) => v), isTrue);
    });

    test('a failed save persists nothing', () async {
      switches.failNextSave = true;
      await expectLater(
        repoWith(buildAdapter(switches)).markRead('n_001'),
        throwsA(isA<ServerFailure>()),
      );
      expect(store.readOverrides(), isEmpty);
    });
  });

  group('failure mapping', () {
    test('offline → NetworkFailure', () async {
      switches.online = false;
      await expectLater(
        repoWith(buildAdapter(switches)).fetchNotices(),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('failed load → ServerFailure(503)', () async {
      switches.failNextLoad = true;
      await expectLater(
        repoWith(buildAdapter(switches)).fetchNotices(),
        throwsA(isA<ServerFailure>().having((f) => f.statusCode, 'code', 503)),
      );
    });

    test('unknown id → ServerFailure(404)', () async {
      await expectLater(
        repoWith(buildAdapter(switches)).markRead('missing'),
        throwsA(isA<ServerFailure>().having((f) => f.statusCode, 'code', 404)),
      );
    });

    test('malformed body → UnknownFailure', () async {
      await expectLater(
        repoWith(_BrokenAdapter()).fetchNotices(),
        throwsA(isA<UnknownFailure>()),
      );
    });
  });
}

/// Answers 200 with JSON of the wrong shape.
class _BrokenAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    '{"server_time": 42, "notices": "nope"}',
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
