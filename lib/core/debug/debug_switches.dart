import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_switches.freezed.dart';
part 'debug_switches.g.dart';

/// State of the debug switches (shown in the kDebugMode sheet).
@freezed
abstract class DebugSwitchesState with _$DebugSwitchesState {
  const factory DebugSwitchesState({
    /// The next GET fails once, then the switch turns itself off.
    @Default(false) bool failNextLoad,

    /// The next POST fails once, then the switch turns itself off.
    @Default(false) bool failNextSave,

    /// GET returns `notices: []` until turned off. Replaces the brief's
    /// "comment out the mock response" so the Empty state needs no code edit.
    @Default(false) bool forceEmpty,
  }) = _DebugSwitchesState;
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
