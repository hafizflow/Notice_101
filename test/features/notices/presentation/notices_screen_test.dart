import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/config/app_config.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  setUpAll(initWidgetTestEnvironment);

  FakeNoticeRepository sampleRepo() => FakeNoticeRepository([
    testNotice(
      'a',
      category: NoticeCategory.exams,
      publishedAt: DateTime(2026, 12, 9, 12, 30),
    ),
    testNotice(
      'b',
      category: NoticeCategory.classes,
      publishedAt: DateTime(2026, 12, 8, 18),
    ),
    testNotice('c', isRead: true, publishedAt: DateTime(2026, 12, 7, 10)),
  ]);

  testWidgets('Loading shows the skeleton until data arrives', (tester) async {
    final repo = sampleRepo()..fetchGate = Completer<void>();
    await pumpNoticeApp(tester, repo, settle: false);

    expect(find.byKey(const Key('notices-skeleton')), findsOneWidget);
    expect(find.text('Notices'), findsOneWidget);
    expect(find.text('Mark all read'), findsNothing);

    repo.fetchGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('notices-skeleton')), findsNothing);
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('cards show time · category and unread markers', (tester) async {
    await pumpNoticeApp(tester, sampleRepo());

    expect(find.text('2 h ago · Exams'), findsOneWidget);
    expect(find.text('Yesterday · Classes'), findsOneWidget);
    expect(find.text('Mon · General'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));
    expect(find.text('Unread 2'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('^Unread notice. Title a')),
      findsOneWidget,
    );
  });

  testWidgets('Empty shows "No notices yet"', (tester) async {
    await pumpNoticeApp(tester, FakeNoticeRepository([]));

    expect(find.text('No notices yet'), findsOneWidget);
    expect(
      find.text('New notices from your school show up here'),
      findsOneWidget,
    );
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('Unread filter with nothing unread shows "all caught up"', (
    tester,
  ) async {
    await pumpNoticeApp(
      tester,
      FakeNoticeRepository([testNotice('x', isRead: true)]),
    );
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();

    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('Error shows Retry, and Retry loads the list', (tester) async {
    final repo = sampleRepo()..failNextFetch = const NetworkFailure();
    await pumpNoticeApp(tester, repo);

    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
    expect(repo.fetchCalls, 2);
  });

  testWidgets('Retry from the Error state shows the skeleton while loading', (
    tester,
  ) async {
    final repo = sampleRepo()..failNextFetch = const NetworkFailure();
    await pumpNoticeApp(tester, repo);
    expect(find.text("Couldn't load notices"), findsOneWidget);

    repo.fetchGate = Completer<void>();
    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byKey(const Key('notices-skeleton')), findsOneWidget);
    expect(find.text("Couldn't load notices"), findsNothing);

    repo.fetchGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('Retry that fails instantly still shows the skeleton briefly', (
    tester,
  ) async {
    // Offline: the request fails at once. The tap must still look alive.
    const config = AppConfig(); // default minRetryLoading: 800 ms
    final repo = sampleRepo()..failNextFetch = const NetworkFailure();
    await pumpNoticeApp(tester, repo, config: config);
    expect(find.text("Couldn't load notices"), findsOneWidget);

    repo.failNextFetch = const NetworkFailure();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('notices-skeleton')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('notices-skeleton')), findsNothing);
    expect(find.text("Couldn't load notices"), findsOneWidget);
  });

  testWidgets('tap expands in place and marks read; tap again collapses', (
    tester,
  ) async {
    final repo = sampleRepo();
    await pumpNoticeApp(tester, repo);
    expect(find.text('2'), findsOneWidget); // badge

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(find.text('Body of a'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('1'), findsOneWidget); // badge counted down
    expect(repo.markReadCalls, ['a']);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(find.text('Body of a'), findsNothing);
    expect(repo.markReadCalls, ['a'], reason: 'collapsing sends nothing');
  });

  testWidgets('failed save rolls back with a Retry snackbar', (tester) async {
    final repo = sampleRepo()..failNextSave = const ServerFailure(500);
    await pumpNoticeApp(tester, repo);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2), reason: 'unread again');
    expect(find.text('Body of a'), findsNothing, reason: 'collapsed again');
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsOneWidget);
    expect(repo.markReadCalls, ['a', 'a']);
    expect(find.text('Body of a'), findsOneWidget, reason: 'retry reopens it');
  });

  testWidgets('Retry under the Unread filter keeps the card on screen', (
    tester,
  ) async {
    final repo = sampleRepo()..failNextSave = const ServerFailure(500);
    await pumpNoticeApp(tester, repo);

    await tester.tap(find.text('Unread 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();

    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('Body of a'), findsOneWidget);
  });

  testWidgets('mark all read failure has its own message', (tester) async {
    final repo = sampleRepo()..failNextSave = const ServerFailure(500);
    await pumpNoticeApp(tester, repo);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark all notices as read"), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));
  });

  testWidgets('mark all read succeeds and disables itself', (tester) async {
    await pumpNoticeApp(tester, sampleRepo());

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.text('New'), findsNothing);
    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Mark all read'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a failed pull-to-refresh keeps the list and shows a snackbar', (
    tester,
  ) async {
    final repo = sampleRepo();
    await pumpNoticeApp(tester, repo);
    repo.failNextFetch = const NetworkFailure();

    await tester.fling(find.text('Title a'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Title a'), findsOneWidget);
    expect(
      find.text("Couldn't refresh. Showing your saved notices."),
      findsOneWidget,
    );
  });

  testWidgets('swipe marks read, and Undo marks it unread again', (
    tester,
  ) async {
    final repo = sampleRepo();
    await pumpNoticeApp(tester, repo);

    await tester.drag(find.text('Title a'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Marked as read'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('Title a'), findsOneWidget, reason: 'card stays');

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsNWidgets(2));
    expect(repo.markReadCalls, ['a']);
    expect(repo.markUnreadCalls, ['a']);
  });

  testWidgets('an ignored swipe shows no "Marked as read" snackbar', (
    tester,
  ) async {
    final repo = sampleRepo()..saveGate = Completer<void>();
    await pumpNoticeApp(tester, repo);

    await tester.tap(find.text('Mark all read'));
    await tester.pump();
    // Mark-all is in flight, so this swipe is ignored by the controller.
    await tester.drag(find.text('Title c'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Marked as unread'), findsNothing);
    expect(repo.markUnreadCalls, isEmpty);

    repo.saveGate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('mark-all rollback closes an open card that is unread again', (
    tester,
  ) async {
    final repo = sampleRepo()
      ..saveGate = Completer<void>()
      ..failNextSave = const ServerFailure(500);
    await pumpNoticeApp(tester, repo);

    await tester.tap(find.text('Mark all read'));
    await tester.pump();
    // While mark-all is in flight 'a' already looks read; open it.
    await tester.tap(find.text('Title a'));
    await tester.pump();
    expect(find.text('Body of a'), findsOneWidget);

    repo.saveGate!.complete();
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark all notices as read"), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));
    expect(find.text('Body of a'), findsNothing, reason: 'open => read');
  });

  testWidgets('a selected category stays selectable after it empties', (
    tester,
  ) async {
    final repo = sampleRepo();
    await pumpNoticeApp(tester, repo);
    await tester.tap(find.text('Exams'));
    await tester.pumpAndSettle();

    repo.serverNotices = [
      for (final n in repo.serverNotices)
        if (n.category != NoticeCategory.exams) n,
    ];
    await tester.fling(find.text('Title a'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Nothing here'), findsOneWidget);
    await tester.tap(find.text('Exams'));
    await tester.pumpAndSettle();
    expect(find.text('Title b'), findsOneWidget);
  });

  testWidgets('swipe on a read notice marks it unread', (tester) async {
    final repo = sampleRepo();
    await pumpNoticeApp(tester, repo);

    await tester.drag(find.text('Title c'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Marked as unread'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(3));
  });

  testWidgets('failed swipe-to-unread rolls back with its own message', (
    tester,
  ) async {
    final repo = sampleRepo()..failNextSave = const ServerFailure(500);
    await pumpNoticeApp(tester, repo);

    await tester.drag(find.text('Title c'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't mark as unread"), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));
  });

  testWidgets('attachment chip shows when an open notice has a link', (
    tester,
  ) async {
    await pumpNoticeApp(
      tester,
      FakeNoticeRepository([
        testNotice('l', link: 'https://example.com/files/routine.pdf'),
        testNotice('n'),
      ]),
    );
    expect(find.text('routine.pdf'), findsNothing);

    await tester.tap(find.text('Title l'));
    await tester.pumpAndSettle();
    expect(find.text('routine.pdf'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Attachment: routine.pdf')),
      findsOneWidget,
    );

    await tester.tap(find.text('Title l'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title n'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.attach_file_rounded), findsNothing);
  });

  testWidgets('category chip filters the list', (tester) async {
    await pumpNoticeApp(tester, sampleRepo());

    await tester.tap(find.text('Exams'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('Title b'), findsNothing);
  });

  testWidgets('Bangla: strings, digits and notice text', (tester) async {
    await pumpNoticeApp(tester, sampleRepo(), locale: AppLocales.bn);

    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('না-পড়া ২'), findsOneWidget);
    expect(find.text('২ ঘণ্টা আগে · পরীক্ষা'), findsOneWidget);
    expect(find.text('শিরোনাম a'), findsOneWidget);
  });

  for (final locale in AppLocales.supported) {
    testWidgets(
      'no overflow at 1.3x text on a small phone (${locale.languageCode})',
      (tester) async {
        await pumpNoticeApp(
          tester,
          sampleRepo(),
          locale: locale,
          textScale: 1.3,
          screenSize: const Size(360, 640),
        );
        await tester.tap(find.byType(Card).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('dark mode renders the list', (tester) async {
    await pumpNoticeApp(tester, sampleRepo(), themeMode: ThemeMode.dark);
    final context = tester.element(find.text('Title a'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
