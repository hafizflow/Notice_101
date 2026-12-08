// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'derived_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The list the screen shows: filtered, newest first.

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

/// The list the screen shows: filtered, newest first.

final class VisibleNoticesProvider
    extends $FunctionalProvider<List<Notice>, List<Notice>, List<Notice>>
    with $Provider<List<Notice>> {
  /// The list the screen shows: filtered, newest first.
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Notice> create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Notice>>(value),
    );
  }
}

String _$visibleNoticesHash() => r'3cefbc820e316c4ab9c7c0d90ef264dbe109200c';

/// Unread count for the badge. Counts every category: a badge that changes
/// with the category chip would be confusing (docs/PLAN.md A13).

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

/// Unread count for the badge. Counts every category: a badge that changes
/// with the category chip would be confusing (docs/PLAN.md A13).

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Unread count for the badge. Counts every category: a badge that changes
  /// with the category chip would be confusing (docs/PLAN.md A13).
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'bf6c6a97b1a4ce6aecc9eaeb83e0d609c7a83a1e';

/// Categories present in the loaded notices, in a fixed order, for the
/// category chips. The selected category always stays, even if a refresh
/// removed its last notice, so its chip is still there to deselect.

@ProviderFor(presentCategories)
final presentCategoriesProvider = PresentCategoriesProvider._();

/// Categories present in the loaded notices, in a fixed order, for the
/// category chips. The selected category always stays, even if a refresh
/// removed its last notice, so its chip is still there to deselect.

final class PresentCategoriesProvider
    extends
        $FunctionalProvider<
          List<NoticeCategory>,
          List<NoticeCategory>,
          List<NoticeCategory>
        >
    with $Provider<List<NoticeCategory>> {
  /// Categories present in the loaded notices, in a fixed order, for the
  /// category chips. The selected category always stays, even if a refresh
  /// removed its last notice, so its chip is still there to deselect.
  PresentCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'presentCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$presentCategoriesHash();

  @$internal
  @override
  $ProviderElement<List<NoticeCategory>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<NoticeCategory> create(Ref ref) {
    return presentCategories(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<NoticeCategory> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<NoticeCategory>>(value),
    );
  }
}

String _$presentCategoriesHash() => r'd5b56f487f24c9c920b996ffcb7a266316409476';
