import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/controllers/derived_providers.dart';
import 'package:notice_101/features/notices/presentation/controllers/expanded_notice.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

import '../../../helpers/fake_notice_repository.dart';

void main() {
  late FakeNoticeRepository repo;
  late ProviderContainer container;

  List<String> visible() =>
      container.read(visibleNoticesProvider).map((n) => n.id).toList();
  NoticeFilter filter() => container.read(noticeFilterProvider.notifier);
  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);

  setUp(() async {
    repo = FakeNoticeRepository([
      testNotice(
        'exam',
        category: NoticeCategory.exams,
        publishedAt: DateTime(2026, 12, 9, 8),
      ),
      testNotice(
        'class',
        category: NoticeCategory.classes,
        publishedAt: DateTime(2026, 12, 9, 12),
      ),
      testNotice(
        'old',
        isRead: true,
        category: NoticeCategory.exams,
        publishedAt: DateTime(2026, 11, 30),
      ),
    ]);
    container = ProviderContainer.test(
      overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
    );
    await container.read(noticesControllerProvider.future);
  });

  test('All shows everything, newest first', () {
    expect(visible(), ['class', 'exam', 'old']);
  });

  test('Unread hides read notices', () {
    filter().setReadFilter(ReadFilter.unread);
    expect(visible(), ['class', 'exam']);
  });

  test('category chips filter and toggle off', () {
    filter().toggleCategory(NoticeCategory.exams);
    expect(visible(), ['exam', 'old']);
    filter().toggleCategory(NoticeCategory.exams);
    expect(visible(), hasLength(3));
  });

  test('category and Unread combine', () {
    filter()
      ..setReadFilter(ReadFilter.unread)
      ..toggleCategory(NoticeCategory.exams);
    expect(visible(), ['exam']);
  });

  test(
    'in Unread, a notice opened and read stays until the filter changes',
    () async {
      filter()
        ..setReadFilter(ReadFilter.unread)
        ..keepVisible('exam');
      await controller().markRead('exam');

      expect(visible(), ['class', 'exam']);
      expect(container.read(unreadCountProvider), 1);

      filter().setReadFilter(ReadFilter.all);
      filter().setReadFilter(ReadFilter.unread);
      expect(visible(), ['class']);
    },
  );

  test('in Unread, mark all read empties the list ("all caught up")', () async {
    filter().setReadFilter(ReadFilter.unread);
    await controller().markAllRead();
    expect(visible(), isEmpty);
  });

  test('a rolled-back read reappears in Unread', () async {
    filter().setReadFilter(ReadFilter.unread);
    repo.failNextSave = const ServerFailure(500);
    await controller().markRead('exam');
    expect(visible(), ['class', 'exam']);
  });

  test('releaseKeptVisible drops kept notices', () async {
    filter()
      ..setReadFilter(ReadFilter.unread)
      ..keepVisible('exam');
    await controller().markRead('exam');
    filter().releaseKeptVisible();
    expect(visible(), ['class']);
  });

  test('keepVisible does nothing under All', () {
    filter().keepVisible('exam');
    expect(container.read(noticeFilterProvider).keptVisibleIds, isEmpty);
  });

  test('only one notice is expanded at a time', () {
    final expanded = container.read(expandedNoticeIdProvider.notifier);
    expect(expanded.toggle('a'), isTrue);
    expect(expanded.toggle('b'), isTrue);
    expect(container.read(expandedNoticeIdProvider), 'b');
    expect(expanded.toggle('b'), isFalse);
    expect(container.read(expandedNoticeIdProvider), isNull);

    expanded
      ..toggle('a')
      ..collapse('b');
    expect(container.read(expandedNoticeIdProvider), 'a');
    expanded.collapse('a');
    expect(container.read(expandedNoticeIdProvider), isNull);
  });
}
