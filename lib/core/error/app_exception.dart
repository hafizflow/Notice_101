import 'package:dio/dio.dart';

/// Transport-level errors, independent of any feature.
///
/// [AppException.fromDio] is the single place that understands
/// [DioException]; features map an [AppException] to their own typed failure.
sealed class AppException implements Exception {
  const AppException();

  factory AppException.fromDio(DioException e) => switch (e.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => const NetworkException(),
    DioExceptionType.badResponse => ServerException(e.response?.statusCode),
    DioExceptionType.badCertificate ||
    DioExceptionType.cancel ||
    DioExceptionType.unknown => const UnknownException(),
  };
}

final class NetworkException extends AppException {
  const NetworkException();
}

final class ServerException extends AppException {
  const ServerException(this.statusCode);

  final int? statusCode;
}

final class UnknownException extends AppException {
  const UnknownException();
}
