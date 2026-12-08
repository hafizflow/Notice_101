import 'package:notice_101/features/notices/domain/notice_failure.dart';

/// Result of an optimistic save, so the UI can decide on feedback without
/// the controller knowing about snackbars.
sealed class SaveOutcome {
  const SaveOutcome();
}

/// The server confirmed the change.
final class SaveSucceeded extends SaveOutcome {
  const SaveSucceeded();
}

/// The save failed and the optimistic change was undone.
final class SaveRolledBack extends SaveOutcome {
  const SaveRolledBack(this.failure);
  final NoticeFailure failure;
}

/// Nothing was sent: already in that state, unknown id, or a save for the
/// same thing is already in flight (double-tap guard).
final class SaveIgnored extends SaveOutcome {
  const SaveIgnored();
}
