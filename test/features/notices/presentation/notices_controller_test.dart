import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/config/app_config.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/controllers/derived_providers.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_outcomes.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

import '../../../helpers/fake_notice_repository.dart';

void main() {
  late FakeNoticeRepository repo;
  late ProviderContainer container;

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  List<Notice> notices() => container.read(noticesControllerProvider).value!;
  bool isRead(String id) => notices().firstWhere((n) => n.id == id).isRead;
  int unread() => container.read(unreadCountProvider);

  setUp(() async {
    repo = FakeNoticeRepository([
      testNotice('a'),
      testNotice('b'),
      testNotice('c', isRead: true),
    ]);
    container = ProviderContainer.test(
      overrides: [
        noticeRepositoryProvider.overrideWithValue(repo),
        appConfigProvider.overrideWithValue(AppConfig.instant),
      ],
    );
    await container.read(noticesControllerProvider.future);
  });

  test('loads notices through the repository', () {
    expect(notices().map((n) => n.id), ['a', 'b', 'c']);
    expect(unread(), 2);
  });

  group('markRead', () {
    test(
      'is optimistic: read and badge drop before the server answers',
      () async {
        repo.saveGate = Completer<void>();
        final pending = controller().markRead('a');

        expect(isRead('a'), isTrue);
        expect(unread(), 1);

        repo.saveGate!.complete();
        expect(await pending, isA<SaveSucceeded>());
        expect(isRead('a'), isTrue);
      },
    );

    test(
      'rolls back on failure: unread again and the badge goes back up',
      () async {
        repo.failNextSave = const ServerFailure(500);
        final outcome = await controller().markRead('a');

        expect(
          outcome,
          isA<SaveRolledBack>().having(
            (o) => o.failure,
            'failure',
            isA<ServerFailure>(),
          ),
        );
        expect(isRead('a'), isFalse);
        expect(unread(), 2);
      },
    );

    test('rollback reverts only that item', () async {
      repo.saveGate = Completer<void>();
      repo.failNextSave = const NetworkFailure();
      final failing = controller().markRead('a');
      // 'b' is opened while 'a' is still saving.
      final other = controller().markRead('b');

      repo.saveGate!.complete();
      expect(await failing, isA<SaveRolledBack>());
      expect(await other, isA<SaveSucceeded>());
      expect(isRead('a'), isFalse);
      expect(isRead('b'), isTrue);
    });

    test('double tap sends one request', () async {
      repo.saveGate = Completer<void>();
      final first = controller().markRead('a');
      final second = controller().markRead('a');
      repo.saveGate!.complete();

      expect(await second, isA<SaveIgnored>());
      expect(await first, isA<SaveSucceeded>());
      expect(repo.markReadCalls, ['a']);
    });

    test('an already-read or unknown notice is ignored', () async {
      expect(await controller().markRead('c'), isA<SaveIgnored>());
      expect(await controller().markRead('zzz'), isA<SaveIgnored>());
      expect(repo.markReadCalls, isEmpty);
    });
  });

  group('markUnread (swipe bonus)', () {
    test('is optimistic and rolls back on failure', () async {
      repo.saveGate = Completer<void>();
      repo.failNextSave = const ServerFailure(500);
      final pending = controller().markUnread('c');

      expect(isRead('c'), isFalse);
      expect(unread(), 3);

      repo.saveGate!.complete();
      expect(await pending, isA<SaveRolledBack>());
      expect(isRead('c'), isTrue);
      expect(unread(), 2);
    });

    test('double swipe sends one request', () async {
      repo.saveGate = Completer<void>();
      final first = controller().markUnread('c');
      expect(await controller().markUnread('c'), isA<SaveIgnored>());
      repo.saveGate!.complete();
      expect(await first, isA<SaveSucceeded>());
      expect(repo.markUnreadCalls, ['c']);
    });
  });

  group('markAllRead', () {
    test('is optimistic and disables itself while in flight', () async {
      repo.saveGate = Completer<void>();
      final pending = controller().markAllRead();

      expect(unread(), 0);
      expect(container.read(markAllInFlightProvider), isTrue);
      expect(await controller().markAllRead(), isA<SaveIgnored>());

      repo.saveGate!.complete();
      expect(await pending, isA<SaveSucceeded>());
      expect(container.read(markAllInFlightProvider), isFalse);
      expect(repo.markAllCalls, 1);
    });

    test('rollback restores the exact previous flags', () async {
      final before = {for (final n in notices()) n.id: n.isRead};
      repo.failNextSave = const ServerFailure(500);

      final outcome = await controller().markAllRead();

      expect(outcome, isA<SaveRolledBack>());
      expect({for (final n in notices()) n.id: n.isRead}, before);
      expect(unread(), 2);
      expect(container.read(markAllInFlightProvider), isFalse);
    });

    test('with nothing unread it is ignored', () async {
      await controller().markAllRead();
      expect(await controller().markAllRead(), isA<SaveIgnored>());
      expect(repo.markAllCalls, 1);
    });

    test(
      'a single save failing after mark-all succeeded does not roll back',
      () async {
        final singleGate = Completer<void>();
        repo.saveGate = singleGate;
        repo.failNextSave = null;
        final single = controller().markRead('a');

        // Let mark-all through on its own gate first.
        repo.saveGate = null;
        final all = controller().markAllRead();
        expect(await all, isA<SaveSucceeded>());

        repo.failNextSave = const ServerFailure(500);
        singleGate.complete();
        expect(await single, isA<SaveSucceeded>());
        expect(isRead('a'), isTrue);
      },
    );
  });

  group('refresh', () {
    test('keeps the list while loading and returns null on success', () async {
      repo.fetchGate = Completer<void>();
      repo.serverNotices = [...repo.serverNotices, testNotice('d')];
      final pending = controller().refresh();

      expect(container.read(noticesControllerProvider).value, hasLength(3));

      repo.fetchGate!.complete();
      expect(await pending, isNull);
      expect(notices(), hasLength(4));
    });

    test('a failure keeps the data and is returned for a snackbar', () async {
      repo.failNextFetch = const NetworkFailure();
      final failure = await controller().refresh();

      expect(failure, isA<NetworkFailure>());
      expect(container.read(noticesControllerProvider).hasError, isFalse);
      expect(notices(), hasLength(3));
    });

    test('from an empty list, a failure shows the Error state', () async {
      repo.serverNotices = [];
      await controller().refresh();
      expect(notices(), isEmpty);

      repo.failNextFetch = const NetworkFailure();
      expect(await controller().refresh(), isA<NetworkFailure>());
      expect(container.read(noticesControllerProvider).hasError, isTrue);
    });

    test('overlays a save that is still in flight', () async {
      repo.saveGate = Completer<void>();
      final save = controller().markRead('a');

      // The server hasn't applied the save yet, so it still says unread.
      expect(await controller().refresh(), isNull);
      expect(isRead('a'), isTrue, reason: 'pending read must survive refresh');

      repo.saveGate!.complete();
      expect(await save, isA<SaveSucceeded>());
      expect(isRead('a'), isTrue);
    });

    test('a stale refresh response is dropped', () async {
      final slow = Completer<void>();
      repo.fetchGate = slow;
      final first = controller().refresh();

      repo.fetchGate = null;
      repo.serverNotices = [testNotice('new')];
      await controller().refresh();
      expect(notices().map((n) => n.id), ['new']);

      repo.serverNotices = [testNotice('old')];
      slow.complete();
      await first;
      expect(notices().map((n) => n.id), ['new']);
    });
  });

  group('load errors', () {
    test('initial failure is an AsyncError with a typed failure, and retry recovers', () async {
      final failing = FakeNoticeRepository([testNotice('a')])
        ..failNextFetch = const NetworkFailure();
      final c = ProviderContainer.test(
        overrides: [
          noticeRepositoryProvider.overrideWithValue(failing),
          appConfigProvider.overrideWithValue(AppConfig.instant),
        ],
      );
      await expectLater(
        c.read(noticesControllerProvider.future),
        throwsA(isA<NetworkFailure>()),
      );
      expect(c.read(noticesControllerProvider).error, isA<NetworkFailure>());
      expect(failing.fetchCalls, 1, reason: 'no automatic retry');

      await c.read(noticesControllerProvider.notifier).retry();
      expect(c.read(noticesControllerProvider).value, hasLength(1));
    });
  });
}
