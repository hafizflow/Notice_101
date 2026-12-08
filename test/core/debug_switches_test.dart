import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/debug_switches.dart';

void main() {
  late ProviderContainer container;
  DebugSwitches switches() => container.read(debugSwitchesProvider.notifier);

  setUp(() => container = ProviderContainer.test());

  test('fail next load / save are one-shot', () {
    switches()
      ..setFailNextLoad(true)
      ..setFailNextSave(true);

    expect(switches().consumeFailNextLoad(), isTrue);
    expect(switches().consumeFailNextLoad(), isFalse);
    expect(switches().consumeFailNextSave(), isTrue);
    expect(switches().consumeFailNextSave(), isFalse);
    expect(container.read(debugSwitchesProvider), const DebugSwitchesState());
  });

  test('force empty stays on until turned off', () {
    switches().setForceEmpty(true);
    switches().consumeFailNextLoad();
    expect(container.read(debugSwitchesProvider).forceEmpty, isTrue);
    switches().setForceEmpty(false);
    expect(container.read(debugSwitchesProvider).forceEmpty, isFalse);
  });
}
