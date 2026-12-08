// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_preferences_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app-wide [SharedPreferences] instance.
///
/// Getting it is async, but every consumer wants it synchronously, so
/// `main()` awaits it once before `runApp` and overrides this provider with
/// the value. Tests override it the same way.

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// The app-wide [SharedPreferences] instance.
///
/// Getting it is async, but every consumer wants it synchronously, so
/// `main()` awaits it once before `runApp` and overrides this provider with
/// the value. Tests override it the same way.

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences,
          SharedPreferences,
          SharedPreferences
        >
    with $Provider<SharedPreferences> {
  /// The app-wide [SharedPreferences] instance.
  ///
  /// Getting it is async, but every consumer wants it synchronously, so
  /// `main()` awaits it once before `runApp` and overrides this provider with
  /// the value. Tests override it the same way.
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'e6b13f1694f649355fd14fd7d5977f305fd8f858';
