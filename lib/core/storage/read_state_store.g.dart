// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_state_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(readStateStore)
final readStateStoreProvider = ReadStateStoreProvider._();

final class ReadStateStoreProvider
    extends $FunctionalProvider<ReadStateStore, ReadStateStore, ReadStateStore>
    with $Provider<ReadStateStore> {
  ReadStateStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readStateStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readStateStoreHash();

  @$internal
  @override
  $ProviderElement<ReadStateStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReadStateStore create(Ref ref) {
    return readStateStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadStateStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadStateStore>(value),
    );
  }
}

String _$readStateStoreHash() => r'a41e9726ea52d7aee13ef36a486da01384e06444';
