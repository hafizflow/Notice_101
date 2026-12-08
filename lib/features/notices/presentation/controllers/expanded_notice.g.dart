// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expanded_notice.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The one notice that is open, or null.
///
/// One at a time (like the wireframe): the list stays scannable and the open
/// card is obvious. Allowing several would just make this a `Set<String>`;
/// I'd only do that if users asked to compare notices side by side.

@ProviderFor(ExpandedNoticeId)
final expandedNoticeIdProvider = ExpandedNoticeIdProvider._();

/// The one notice that is open, or null.
///
/// One at a time (like the wireframe): the list stays scannable and the open
/// card is obvious. Allowing several would just make this a `Set<String>`;
/// I'd only do that if users asked to compare notices side by side.
final class ExpandedNoticeIdProvider
    extends $NotifierProvider<ExpandedNoticeId, String?> {
  /// The one notice that is open, or null.
  ///
  /// One at a time (like the wireframe): the list stays scannable and the open
  /// card is obvious. Allowing several would just make this a `Set<String>`;
  /// I'd only do that if users asked to compare notices side by side.
  ExpandedNoticeIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expandedNoticeIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expandedNoticeIdHash();

  @$internal
  @override
  ExpandedNoticeId create() => ExpandedNoticeId();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$expandedNoticeIdHash() => r'dc721d22192f6d033a26f929dffa2c87de222538';

/// The one notice that is open, or null.
///
/// One at a time (like the wireframe): the list stays scannable and the open
/// card is obvious. Allowing several would just make this a `Set<String>`;
/// I'd only do that if users asked to compare notices side by side.

abstract class _$ExpandedNoticeId extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
