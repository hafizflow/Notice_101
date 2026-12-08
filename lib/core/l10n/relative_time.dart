import 'package:easy_localization/easy_localization.dart';

import 'package:notice_101/core/l10n/bangla_digits.dart';

/// How far back a timestamp is, as a value the UI can format.
///
/// Classification is pure (easy to unit-test); [formatRelativeTime] turns it
/// into localized text.
sealed class RelativeTime {
  const RelativeTime();

  /// Buckets [time] relative to [now] (both compared in local time):
  /// - under 1 minute (or in the future, e.g. clock skew) → [JustNow]
  /// - under 1 hour → [MinutesAgo]
  /// - same calendar day → [HoursAgo]
  /// - previous calendar day → [Yesterday]
  /// - within the last 6 days → [Weekday] ("Mon")
  /// - older → [CalendarDate] ("12 Nov")
  factory RelativeTime.of(DateTime time, DateTime now) {
    final t = time.toLocal();
    final n = now.toLocal();
    final diff = n.difference(t);
    if (diff.inMinutes < 1) return const JustNow();
    if (diff.inHours < 1) return MinutesAgo(diff.inMinutes);

    final dayDiff = _dateOnly(n).difference(_dateOnly(t)).inDays;
    if (dayDiff == 0) return HoursAgo(diff.inHours);
    if (dayDiff == 1) return const Yesterday();
    if (dayDiff < 7) return Weekday(t);
    return CalendarDate(t);
  }

  // UTC midnights so a DST change can't turn one day into 23 hours.
  static DateTime _dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);
}

final class JustNow extends RelativeTime {
  const JustNow();
}

final class MinutesAgo extends RelativeTime {
  const MinutesAgo(this.minutes);
  final int minutes;
}

final class HoursAgo extends RelativeTime {
  const HoursAgo(this.hours);
  final int hours;
}

final class Yesterday extends RelativeTime {
  const Yesterday();
}

final class Weekday extends RelativeTime {
  const Weekday(this.date);
  final DateTime date;
}

final class CalendarDate extends RelativeTime {
  const CalendarDate(this.date);
  final DateTime date;
}

/// "2 h ago", "Yesterday", "Mon", "12 Nov", in English or Bangla.
String formatRelativeTime(
  DateTime time, {
  required DateTime now,
  required String languageCode,
}) {
  final text = switch (RelativeTime.of(time, now)) {
    JustNow() => 'time.justNow'.tr(),
    MinutesAgo(:final minutes) => 'time.minutesAgo'.tr(args: ['$minutes']),
    HoursAgo(:final hours) => 'time.hoursAgo'.tr(args: ['$hours']),
    Yesterday() => 'time.yesterday'.tr(),
    Weekday(:final date) => DateFormat.E(languageCode).format(date),
    CalendarDate(:final date) => DateFormat.MMMd(languageCode).format(date),
  };
  return localizeDigits(text, languageCode);
}
