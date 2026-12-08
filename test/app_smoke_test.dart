import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_notice_repository.dart';
import 'helpers/pump_app.dart';

void main() {
  setUpAll(initWidgetTestEnvironment);

  testWidgets('boots in English and the app bar toggle switches to Bangla', (
    tester,
  ) async {
    await pumpNoticeApp(tester, FakeNoticeRepository([testNotice('a')]));
    expect(find.text('Notices'), findsOneWidget);

    await tester.tap(find.text('বাং'));
    await tester.pumpAndSettle();
    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
    expect(find.text('শিরোনাম a'), findsOneWidget);
  });
}
