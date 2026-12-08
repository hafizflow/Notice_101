import 'dart:convert';

import 'package:notice_101/core/storage/shared_preferences_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'read_state_store.g.dart';

/// Remembers read/unread choices on the device so they survive a restart
/// (the mock API's memory does not).
///
/// Stored as overrides `{id: isRead}` rather than a set of read ids: with the
/// swipe-to-unread bonus a notice the seed calls read can be marked unread,
/// and a plain "read ids" set could not remember that (docs/PLAN.md A7).
/// Merge rule: `isRead = override[id] ?? server.isRead`.
class ReadStateStore {
  ReadStateStore(this._prefs);

  static const String storageKey = 'notices.readOverrides.v1';

  final SharedPreferences _prefs;

  Map<String, bool> readOverrides() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const {};
      return {
        for (final MapEntry(:key, :value) in decoded.entries)
          if (value is bool) key: value,
      };
    } on FormatException {
      // Corrupt storage must not break the screen; start fresh.
      return const {};
    }
  }

  Future<void> setRead(Iterable<String> ids, {required bool isRead}) async {
    final next = {...readOverrides(), for (final id in ids) id: isRead};
    await _prefs.setString(storageKey, jsonEncode(next));
  }
}

@Riverpod(keepAlive: true)
ReadStateStore readStateStore(Ref ref) =>
    ReadStateStore(ref.watch(sharedPreferencesProvider));
