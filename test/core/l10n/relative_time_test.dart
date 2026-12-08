import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/l10n/relative_time.dart';

void main() {
  // Wednesday 9 Dec 2026, 14:30 local time.
  final now = DateTime(2026, 12, 9, 14, 30);

  RelativeTime of(DateTime t) => RelativeTime.of(t, now);

  test('under a minute, or in the future, is just now', () {
    expect(of(now.subtract(const Duration(seconds: 30))), isA<JustNow>());
    expect(of(now.add(const Duration(minutes: 5))), isA<JustNow>());
  });

  test('under an hour is minutes ago', () {
    final r = of(now.subtract(const Duration(minutes: 42)));
    expect(r, isA<MinutesAgo>().having((m) => m.minutes, 'minutes', 42));
  });

  test('earlier the same day is hours ago', () {
    final r = of(DateTime(2026, 12, 9, 9, 45));
    expect(r, isA<HoursAgo>().having((h) => h.hours, 'hours', 4));
  });

  test('previous calendar day is yesterday, even if under 24 h', () {
    expect(of(DateTime(2026, 12, 8, 23, 50)), isA<Yesterday>());
    expect(of(DateTime(2026, 12, 8, 6)), isA<Yesterday>());
  });

  test('2 to 6 days back is a weekday', () {
    expect(of(DateTime(2026, 12, 7, 10)), isA<Weekday>()); // Monday
    expect(of(DateTime(2026, 12, 3, 10)), isA<Weekday>());
  });

  test('a week or more back is a calendar date', () {
    expect(of(DateTime(2026, 12, 2, 10)), isA<CalendarDate>());
  });
}
