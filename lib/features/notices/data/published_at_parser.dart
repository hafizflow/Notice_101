/// Parses a notice's `published_at`.
///
/// The brief's sample sends only a time (`"09:45:00"`), which can't be placed
/// on a calendar alone. The only anchor in the contract is the response's
/// `server_time`, so:
/// - `HH:mm` or `HH:mm:ss` → that time on [serverTime]'s date. If that lands
///   after [serverTime] (e.g. "19:00:00" when the server says 14:30) the
///   notice can't be from the future, so it is taken as the previous day.
/// - Anything else is parsed as ISO-8601.
/// - Unparseable input falls back to [serverTime] instead of failing the
///   whole list over one bad field.
DateTime parsePublishedAt(String raw, DateTime serverTime) {
  final value = raw.trim();
  final time = _timeOnly.firstMatch(value);
  if (time != null) {
    final h = int.parse(time.group(1)!);
    final m = int.parse(time.group(2)!);
    final s = int.parse(time.group(3) ?? '0');
    if (h > 23 || m > 59 || s > 59) return serverTime;
    final make = serverTime.isUtc ? DateTime.utc : DateTime.new;
    final candidate = make(
      serverTime.year,
      serverTime.month,
      serverTime.day,
      h,
      m,
      s,
    );
    return candidate.isAfter(serverTime)
        ? make(serverTime.year, serverTime.month, serverTime.day - 1, h, m, s)
        : candidate;
  }
  return DateTime.tryParse(value) ?? serverTime;
}

final RegExp _timeOnly = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?$');
