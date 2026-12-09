import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'expanded_notice.g.dart';

/// The one notice that is open, or null.
///
/// One at a time (like the wireframe): the list stays scannable and the open
/// card is obvious. Allowing several would just make this a `Set<String>`;
/// I'd only do that if users asked to compare notices side by side.
@Riverpod(keepAlive: true)
class ExpandedNoticeId extends _$ExpandedNoticeId {
  @override
  String? build() => null;

  /// Opens [id], or closes it if it is already open. Returns true if open.
  bool toggle(String id) {
    state = state == id ? null : id;
    return state == id;
  }

  /// Opens [id] (closing any other), used when Retry redoes a tap.
  void open(String id) => state = id;

  /// Closes [id] if it is the open one (used by rollback).
  void collapse(String id) {
    if (state == id) state = null;
  }
}
