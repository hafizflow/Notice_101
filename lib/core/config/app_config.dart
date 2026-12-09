import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_config.g.dart';

/// Tunables for the mock backend. Tests override [appConfigProvider] with
/// [AppConfig.instant] so nothing waits.
class AppConfig {
  const AppConfig({
    this.baseUrl = 'https://mock.notice101.local',
    this.getDelay = const Duration(seconds: 5),
    this.postDelay = const Duration(milliseconds: 600),
    this.minRetryLoading = const Duration(milliseconds: 800),
    this.minOptimisticVisible = const Duration(milliseconds: 600),
  });

  /// Zero delays, for tests.
  static const AppConfig instant = AppConfig(
    getDelay: Duration.zero,
    postDelay: Duration.zero,
    minRetryLoading: Duration.zero,
    minOptimisticVisible: Duration.zero,
  );

  /// Never reached over the network: the mock adapter answers every request.
  final String baseUrl;

  /// GET delay. The brief's States section asks for 5 s so the skeleton is
  /// clearly visible (its Mock API section says "about half a second"; the
  /// more specific States requirement wins, see docs/PLAN.md A2).
  final Duration getDelay;

  /// POST delay. Short, so the optimistic update is the thing you notice.
  final Duration postDelay;

  /// Least time the skeleton stays up after tapping Retry. While offline the
  /// request fails in milliseconds, and without this the tap would look like
  /// it did nothing. It is not added on top of a slow load: the two overlap.
  final Duration minRetryLoading;

  /// Least time an optimistic change stays on screen before a failed save
  /// rolls it back. Offline, the request fails in milliseconds, so without
  /// this the card and the unread count would flash open/closed and the
  /// failure would be hard to follow.
  final Duration minOptimisticVisible;
}

@Riverpod(keepAlive: true)
AppConfig appConfig(Ref ref) => const AppConfig();
