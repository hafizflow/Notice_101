import 'package:notice_101/features/notices/data/notice_dto.dart';
import 'package:notice_101/features/notices/data/published_at_parser.dart';
import 'package:notice_101/features/notices/domain/localized_text.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_category.dart';

/// DTO → entity. Lives in data so domain never sees JSON shapes.
extension NoticeDtoMapper on NoticeDto {
  Notice toEntity({required DateTime serverTime, bool? readOverride}) {
    final trimmedLink = link?.trim();
    return Notice(
      id: id,
      category: categoryFromWire(category),
      title: LocalizedText(en: titleEn, bn: titleBn),
      body: LocalizedText(en: bodyEn, bn: bodyBn),
      publishedAt: parsePublishedAt(publishedAt, serverTime),
      // Local choice wins; otherwise trust the server.
      isRead: readOverride ?? isRead,
      link: (trimmedLink == null || trimmedLink.isEmpty) ? null : trimmedLink,
    );
  }
}

NoticeCategory categoryFromWire(String value) => switch (value.toLowerCase()) {
  'classes' => NoticeCategory.classes,
  'exams' => NoticeCategory.exams,
  'general' => NoticeCategory.general,
  'payments' => NoticeCategory.payments,
  _ => NoticeCategory.unknown,
};
