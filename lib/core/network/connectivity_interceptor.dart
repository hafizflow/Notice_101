import 'package:dio/dio.dart';

/// Fails requests fast with a connection error while the device is offline.
///
/// The API is mocked in-process, so without this "turn off the internet"
/// (the brief's way to see the Error state) would change nothing. Note that
/// connectivity_plus reports whether a network interface is up, not whether
/// the internet is actually reachable.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor({required this.isOnline});

  final Future<bool> Function() isOnline;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (await isOnline()) {
      handler.next(options);
    } else {
      handler.reject(
        DioException.connectionError(
          requestOptions: options,
          reason: 'Device is offline',
        ),
      );
    }
  }
}
