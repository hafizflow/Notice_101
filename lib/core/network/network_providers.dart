import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:notice_101/core/config/app_config.dart';
import 'package:notice_101/core/config/clock.dart';
import 'package:notice_101/core/debug/debug_switches.dart';
import 'package:notice_101/core/network/connectivity_interceptor.dart';
import 'package:notice_101/core/network/mock_api_adapter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'network_providers.g.dart';

const String mockSeedAsset = 'assets/mock/notices.json';

/// Kept alive: it holds the mock server's in-memory read flags.
@Riverpod(keepAlive: true)
MockApiAdapter mockApiAdapter(Ref ref) {
  final config = ref.watch(appConfigProvider);
  final clock = ref.watch(clockProvider);
  final switches = ref.read(debugSwitchesProvider.notifier);
  return MockApiAdapter(
    loadSeed: () => rootBundle.loadString(mockSeedAsset),
    now: clock.now,
    getDelay: config.getDelay,
    postDelay: config.postDelay,
    failNextLoad: switches.consumeFailNextLoad,
    failNextSave: switches.consumeFailNextSave,
    forceEmpty: () => ref.read(debugSwitchesProvider).forceEmpty,
  );
}

/// "Am I online?" as a function, so tests can flip it.
@Riverpod(keepAlive: true)
Future<bool> Function() isOnline(Ref ref) {
  final connectivity = Connectivity();
  return () async {
    final results = await connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  };
}

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ref.watch(appConfigProvider).baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  dio.httpClientAdapter = ref.watch(mockApiAdapterProvider);
  dio.interceptors.add(
    ConnectivityInterceptor(isOnline: ref.watch(isOnlineProvider)),
  );
  ref.onDispose(dio.close);
  return dio;
}
