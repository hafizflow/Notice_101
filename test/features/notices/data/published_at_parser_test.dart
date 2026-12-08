import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/published_at_parser.dart';

void main() {
  final server = DateTime(2026, 12, 9, 14, 30);

  test('time-only is that time on the server_time date', () {
    expect(parsePublishedAt('09:45:00', server), DateTime(2026, 12, 9, 9, 45));
    expect(parsePublishedAt('09:45', server), DateTime(2026, 12, 9, 9, 45));
  });

  test('time-only later than server_time is the previous day', () {
    expect(parsePublishedAt('19:00:00', server), DateTime(2026, 12, 8, 19));
  });

  test('previous day works across a month boundary', () {
    final first = DateTime(2026, 12, 1, 8);
    expect(parsePublishedAt('09:00:00', first), DateTime(2026, 11, 30, 9));
  });

  test('ISO-8601 is parsed as-is', () {
    expect(
      parsePublishedAt('2026-12-08T18:20:00+06:00', server),
      DateTime.utc(2026, 12, 8, 12, 20),
    );
    expect(
      parsePublishedAt('2026-12-07T10:00:00', server),
      DateTime(2026, 12, 7, 10),
    );
  });

  test('garbage and impossible times fall back to server_time', () {
    expect(parsePublishedAt('yesterday-ish', server), server);
    expect(parsePublishedAt('25:61:00', server), server);
  });
}
