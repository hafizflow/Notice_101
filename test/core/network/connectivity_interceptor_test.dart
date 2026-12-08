import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/error/app_exception.dart';
import 'package:notice_101/core/network/connectivity_interceptor.dart';

class _CountingAdapter implements HttpClientAdapter {
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    return ResponseBody.fromString('{}', 200);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('offline: rejected before the adapter, as a NetworkException', () async {
    var online = false;
    final adapter = _CountingAdapter();
    final dio = Dio()
      ..httpClientAdapter = adapter
      ..interceptors.add(ConnectivityInterceptor(isOnline: () async => online));

    try {
      await dio.get<void>('https://x.test/notices');
      fail('expected a DioException');
    } on DioException catch (e) {
      expect(e.type, DioExceptionType.connectionError);
      expect(AppException.fromDio(e), isA<NetworkException>());
    }
    expect(adapter.calls, 0);

    online = true;
    await dio.get<void>('https://x.test/notices');
    expect(adapter.calls, 1, reason: 'Retry works after reconnecting');
  });
}
