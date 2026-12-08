import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:notice_101/features/notices/domain/localized_text.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';

part 'notice.freezed.dart';

/// A notice as the app uses it. Pure Dart: no JSON, no Flutter.
@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required LocalizedText title,
    required LocalizedText body,
    required DateTime publishedAt,
    required bool isRead,

    /// Optional attachment link (shown as a chip, never fetched).
    String? link,
  }) = _Notice;
}
