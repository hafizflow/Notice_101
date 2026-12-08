import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences_provider.g.dart';

/// The app-wide [SharedPreferences] instance.
///
/// Getting it is async, but every consumer wants it synchronously, so
/// `main()` awaits it once before `runApp` and overrides this provider with
/// the value. Tests override it the same way.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) => throw UnimplementedError(
  'sharedPreferencesProvider must be overridden in main() or in tests',
);
