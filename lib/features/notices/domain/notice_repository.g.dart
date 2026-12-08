// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Declared here, typed as the abstract [NoticeRepository], so presentation
/// never imports the data layer. `main.dart` (the composition root) overrides
/// it with the real implementation; tests override it with a fake.
///
/// riverpod_annotation is pure Dart, so domain stays free of Flutter.

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

/// Declared here, typed as the abstract [NoticeRepository], so presentation
/// never imports the data layer. `main.dart` (the composition root) overrides
/// it with the real implementation; tests override it with a fake.
///
/// riverpod_annotation is pure Dart, so domain stays free of Flutter.

final class NoticeRepositoryProvider
    extends
        $FunctionalProvider<
          NoticeRepository,
          NoticeRepository,
          NoticeRepository
        >
    with $Provider<NoticeRepository> {
  /// Declared here, typed as the abstract [NoticeRepository], so presentation
  /// never imports the data layer. `main.dart` (the composition root) overrides
  /// it with the real implementation; tests override it with a fake.
  ///
  /// riverpod_annotation is pure Dart, so domain stays free of Flutter.
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeRepository create(Ref ref) {
    return noticeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeRepository>(value),
    );
  }
}

String _$noticeRepositoryHash() => r'9081e01c6d0792bc608193c87114899a7c0c533b';
