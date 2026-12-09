import 'dart:async';
import 'dart:io';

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
///
/// connectivity_plus only says whether a network interface is up, and it can
/// wrongly report `none` (seen on the iOS simulator while the Mac is online,
/// and behind some VPNs). So a `none` is double-checked with a real DNS
/// lookup before we call the device offline. Airplane mode still fails the
/// lookup quickly, so the brief's "turn off internet" check keeps working.
@Riverpod(keepAlive: true)
Future<bool> Function() isOnline(Ref ref) {
  final connectivity = Connectivity();
  return () async {
    final results = await connectivity.checkConnectivity();
    if (results.any((r) => r != ConnectivityResult.none)) return true;
    return _canResolveHost();
  };
}

Future<bool> _canResolveHost() async {
  try {
    final addresses = await InternetAddress.lookup('example.com')
        .timeout(const Duration(seconds: 3));
    return addresses.isNotEmpty;
  } on Object {
    // SocketException (no route / DNS failure) or TimeoutException.
    return false;
  }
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
