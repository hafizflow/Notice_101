import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_switches.g.dart';

/// State of the debug switches (shown in the kDebugMode sheet).
class DebugSwitchesState {
  const DebugSwitchesState({
    this.failNextLoad = false,
    this.failNextSave = false,
    this.forceEmpty = false,
  });

  /// The next GET fails once, then the switch turns itself off.
  final bool failNextLoad;

  /// The next POST fails once, then the switch turns itself off.
  final bool failNextSave;

  /// GET returns `notices: []` until turned off. Replaces the brief's
  /// "comment out the mock response" so the Empty state needs no code edit.
  final bool forceEmpty;

  DebugSwitchesState copyWith({
    bool? failNextLoad,
    bool? failNextSave,
    bool? forceEmpty,
  }) => DebugSwitchesState(
    failNextLoad: failNextLoad ?? this.failNextLoad,
    failNextSave: failNextSave ?? this.failNextSave,
    forceEmpty: forceEmpty ?? this.forceEmpty,
  );
}

/// The brief forbids random errors; failures happen only when asked for here.
@Riverpod(keepAlive: true)
class DebugSwitches extends _$DebugSwitches {
  @override
  DebugSwitchesState build() => const DebugSwitchesState();

  void setFailNextLoad(bool value) =>
      state = state.copyWith(failNextLoad: value);

  void setFailNextSave(bool value) =>
      state = state.copyWith(failNextSave: value);

  void setForceEmpty(bool value) => state = state.copyWith(forceEmpty: value);

  /// Returns true (and resets the switch) if the next load should fail.
  bool consumeFailNextLoad() {
    if (!state.failNextLoad) return false;
    state = state.copyWith(failNextLoad: false);
    return true;
  }

  /// Returns true (and resets the switch) if the next save should fail.
  bool consumeFailNextSave() {
    if (!state.failNextSave) return false;
    state = state.copyWith(failNextSave: false);
    return true;
  }
}
