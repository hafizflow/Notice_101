import 'dart:io';

import 'package:dio/dio.dart';
import 'package:notice_101/core/network/connectivity_interceptor.dart';
import 'package:notice_101/core/network/mock_api_adapter.dart';

/// Reads the real seed from disk (no asset bundle needed in unit tests).
Future<String> loadSeedFromDisk() =>
    File('assets/mock/notices.json').readAsString();

/// Mutable switches the tests flip; mirrors DebugSwitches' one-shot rules.
class TestSwitches {
  bool failNextLoad = false;
  bool failNextSave = false;
  bool forceEmpty = false;
  bool online = true;

  bool consumeLoad() {
    final fail = failNextLoad;
    failNextLoad = false;
    return fail;
  }

  bool consumeSave() {
    final fail = failNextSave;
    failNextSave = false;
    return fail;
  }
}

MockApiAdapter buildAdapter(TestSwitches switches, {DateTime? now}) =>
    MockApiAdapter(
      loadSeed: loadSeedFromDisk,
      now: () => now ?? DateTime(2026, 12, 9, 14, 30),
      getDelay: Duration.zero,
      postDelay: Duration.zero,
      failNextLoad: switches.consumeLoad,
      failNextSave: switches.consumeSave,
      forceEmpty: () => switches.forceEmpty,
    );

Dio buildDio(HttpClientAdapter adapter, TestSwitches switches) {
  return Dio(BaseOptions(baseUrl: 'https://mock.test'))
    ..httpClientAdapter = adapter
    ..interceptors.add(
      ConnectivityInterceptor(isOnline: () async => switches.online),
    );
}
