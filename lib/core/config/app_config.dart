import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_config.g.dart';

/// Tunables for the mock backend. Tests override [appConfigProvider] with
/// [AppConfig.instant] so nothing waits.
class AppConfig {
  const AppConfig({
    this.baseUrl = 'https://mock.notice101.local',
    this.getDelay = const Duration(seconds: 5),
    this.postDelay = const Duration(milliseconds: 600),
  });

  /// Zero delays, for tests.
  static const AppConfig instant = AppConfig(
    getDelay: Duration.zero,
    postDelay: Duration.zero,
  );

  /// Never reached over the network: the mock adapter answers every request.
  final String baseUrl;

  /// GET delay. The brief's States section asks for 5 s so the skeleton is
  /// clearly visible (its Mock API section says "about half a second"; the
  /// more specific States requirement wins, see docs/PLAN.md A2).
  final Duration getDelay;

  /// POST delay. Short, so the optimistic update is the thing you notice.
  final Duration postDelay;
}

@Riverpod(keepAlive: true)
AppConfig appConfig(Ref ref) => const AppConfig();
