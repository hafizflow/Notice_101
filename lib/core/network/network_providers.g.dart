// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'network_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Kept alive: it holds the mock server's in-memory read flags.

@ProviderFor(mockApiAdapter)
final mockApiAdapterProvider = MockApiAdapterProvider._();

/// Kept alive: it holds the mock server's in-memory read flags.

final class MockApiAdapterProvider
    extends $FunctionalProvider<MockApiAdapter, MockApiAdapter, MockApiAdapter>
    with $Provider<MockApiAdapter> {
  /// Kept alive: it holds the mock server's in-memory read flags.
  MockApiAdapterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockApiAdapterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockApiAdapterHash();

  @$internal
  @override
  $ProviderElement<MockApiAdapter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MockApiAdapter create(Ref ref) {
    return mockApiAdapter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockApiAdapter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockApiAdapter>(value),
    );
  }
}

String _$mockApiAdapterHash() => r'253b5c1686eac7f2f19d9aebbc95d726e1ef5fe6';

/// "Am I online?" as a function, so tests can flip it.
///
/// connectivity_plus only says whether a network interface is up, and it can
/// wrongly report `none` (seen on the iOS simulator while the Mac is online,
/// and behind some VPNs). So a `none` is double-checked with a real DNS
/// lookup before we call the device offline. Airplane mode still fails the
/// lookup quickly, so the brief's "turn off internet" check keeps working.

@ProviderFor(isOnline)
final isOnlineProvider = IsOnlineProvider._();

/// "Am I online?" as a function, so tests can flip it.
///
/// connectivity_plus only says whether a network interface is up, and it can
/// wrongly report `none` (seen on the iOS simulator while the Mac is online,
/// and behind some VPNs). So a `none` is double-checked with a real DNS
/// lookup before we call the device offline. Airplane mode still fails the
/// lookup quickly, so the brief's "turn off internet" check keeps working.

final class IsOnlineProvider
    extends
        $FunctionalProvider<
          Future<bool> Function(),
          Future<bool> Function(),
          Future<bool> Function()
        >
    with $Provider<Future<bool> Function()> {
  /// "Am I online?" as a function, so tests can flip it.
  ///
  /// connectivity_plus only says whether a network interface is up, and it can
  /// wrongly report `none` (seen on the iOS simulator while the Mac is online,
  /// and behind some VPNs). So a `none` is double-checked with a real DNS
  /// lookup before we call the device offline. Airplane mode still fails the
  /// lookup quickly, so the brief's "turn off internet" check keeps working.
  IsOnlineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isOnlineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isOnlineHash();

  @$internal
  @override
  $ProviderElement<Future<bool> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<bool> Function() create(Ref ref) {
    return isOnline(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<bool> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<bool> Function()>(value),
    );
  }
}

String _$isOnlineHash() => r'8840c8424f64287c8d14513de022f662033e2fc2';

@ProviderFor(dio)
final dioProvider = DioProvider._();

final class DioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  DioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioHash() => r'4dc68007518251d9ab9b0667588f9444687e6e70';
