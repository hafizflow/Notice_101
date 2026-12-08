import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/storage/read_state_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('starts empty, then remembers read and unread overrides', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ReadStateStore(await SharedPreferences.getInstance());
    expect(store.readOverrides(), isEmpty);

    await store.setRead(['a', 'b'], isRead: true);
    await store.setRead(['b'], isRead: false);
    expect(store.readOverrides(), {'a': true, 'b': false});
  });

  test('survives a new instance (app restart)', () async {
    SharedPreferences.setMockInitialValues({});
    await ReadStateStore(await SharedPreferences.getInstance())
        .setRead(['n_001'], isRead: true);
    final reopened = ReadStateStore(await SharedPreferences.getInstance());
    expect(reopened.readOverrides(), {'n_001': true});
  });

  test('corrupt storage is ignored instead of crashing', () async {
    SharedPreferences.setMockInitialValues({
      ReadStateStore.storageKey: '{not json',
    });
    final store = ReadStateStore(await SharedPreferences.getInstance());
    expect(store.readOverrides(), isEmpty);
  });
}
