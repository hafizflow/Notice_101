import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/pump_app.dart';

/// Flutter's built-in accessibility guidelines, run on every state in both
/// themes: 48 dp tap targets, labelled tap targets, and text contrast.
void main() {
  setUpAll(initWidgetTestEnvironment);

  FakeNoticeRepository repo() => FakeNoticeRepository([
    testNotice(
      'a',
      category: NoticeCategory.exams,
      publishedAt: DateTime(2026, 12, 9, 12),
      link: 'https://example.com/a.pdf',
    ),
    testNotice('b', isRead: true, publishedAt: DateTime(2026, 12, 8, 9)),
  ]);

  Future<void> meetsAll(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    group(mode.name, () {
      testWidgets('list with an opened card', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpNoticeApp(tester, repo(), themeMode: mode);
        await meetsAll(tester);

        await tester.tap(find.text('Title a'));
        await tester.pumpAndSettle();
        await meetsAll(tester);
        handle.dispose();
      });

      testWidgets('error state', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpNoticeApp(
          tester,
          repo()..failNextFetch = const NetworkFailure(),
          themeMode: mode,
        );
        await meetsAll(tester);
        handle.dispose();
      });

      testWidgets('empty state', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpNoticeApp(tester, FakeNoticeRepository([]), themeMode: mode);
        await meetsAll(tester);
        handle.dispose();
      });
    });
  }
}
