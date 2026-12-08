import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// Wraps `DateTime.now()` so tests can freeze time.
class Clock {
  const Clock([this._fixed]);

  final DateTime? _fixed;

  DateTime now() => _fixed ?? DateTime.now();
}

@Riverpod(keepAlive: true)
Clock clock(Ref ref) => const Clock();
