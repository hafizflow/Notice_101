// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the notice list and every change to its read flags.
///
/// Rules (see CLAUDE.md "State management rules"):
/// - Saves are optimistic: state changes first, then the repository is
///   called; a failure reverts only what that save changed.
/// - Double-tap guard: an id with a save in flight is ignored; mark-all has
///   its own flag.
/// - [refresh] keeps the current list on screen and overlays saves that are
///   still in flight onto the fresh data, so a refresh can't undo them.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Owns the notice list and every change to its read flags.
///
/// Rules (see CLAUDE.md "State management rules"):
/// - Saves are optimistic: state changes first, then the repository is
///   called; a failure reverts only what that save changed.
/// - Double-tap guard: an id with a save in flight is ignored; mark-all has
///   its own flag.
/// - [refresh] keeps the current list on screen and overlays saves that are
///   still in flight onto the fresh data, so a refresh can't undo them.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, List<Notice>> {
  /// Owns the notice list and every change to its read flags.
  ///
  /// Rules (see CLAUDE.md "State management rules"):
  /// - Saves are optimistic: state changes first, then the repository is
  ///   called; a failure reverts only what that save changed.
  /// - Double-tap guard: an id with a save in flight is ignored; mark-all has
  ///   its own flag.
  /// - [refresh] keeps the current list on screen and overlays saves that are
  ///   still in flight onto the fresh data, so a refresh can't undo them.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'20b481e9d9650260a786596cc71261df6b38981d';

/// Owns the notice list and every change to its read flags.
///
/// Rules (see CLAUDE.md "State management rules"):
/// - Saves are optimistic: state changes first, then the repository is
///   called; a failure reverts only what that save changed.
/// - Double-tap guard: an id with a save in flight is ignored; mark-all has
///   its own flag.
/// - [refresh] keeps the current list on screen and overlays saves that are
///   still in flight onto the fresh data, so a refresh can't undo them.

abstract class _$NoticesController extends $AsyncNotifier<List<Notice>> {
  FutureOr<List<Notice>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Notice>>, List<Notice>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Notice>>, List<Notice>>,
              AsyncValue<List<Notice>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether "Mark all read" is saving, so the app bar can disable it.

@ProviderFor(MarkAllInFlight)
final markAllInFlightProvider = MarkAllInFlightProvider._();

/// Whether "Mark all read" is saving, so the app bar can disable it.
final class MarkAllInFlightProvider
    extends $NotifierProvider<MarkAllInFlight, bool> {
  /// Whether "Mark all read" is saving, so the app bar can disable it.
  MarkAllInFlightProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'markAllInFlightProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$markAllInFlightHash();

  @$internal
  @override
  MarkAllInFlight create() => MarkAllInFlight();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$markAllInFlightHash() => r'278f2bfe3251b6490de7ce2d817d9126fba4b420';

/// Whether "Mark all read" is saving, so the app bar can disable it.

abstract class _$MarkAllInFlight extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
