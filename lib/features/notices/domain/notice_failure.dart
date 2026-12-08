/// Every way a notice operation can fail, as seen by the presentation layer.
///
/// Repositories throw only these, so the UI maps a failure to a localized
/// message and never shows `toString()` of a raw exception.
sealed class NoticeFailure implements Exception {
  const NoticeFailure();
}

/// No connection (device offline, timeout, unreachable host).
final class NetworkFailure extends NoticeFailure {
  const NetworkFailure();

  @override
  String toString() => 'NetworkFailure()';
}

/// The server answered with an error status (4xx/5xx).
final class ServerFailure extends NoticeFailure {
  const ServerFailure([this.statusCode]);

  final int? statusCode;

  @override
  String toString() => 'ServerFailure($statusCode)';
}

/// Anything else, e.g. a response we couldn't parse.
final class UnknownFailure extends NoticeFailure {
  const UnknownFailure();

  @override
  String toString() => 'UnknownFailure()';
}
