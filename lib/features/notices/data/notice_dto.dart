import 'package:json_annotation/json_annotation.dart';

part 'notice_dto.g.dart';

/// Wire format of one notice (snake_case JSON).
@JsonSerializable(fieldRename: FieldRename.snake)
class NoticeDto {
  const NoticeDto({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
    this.link,
  });

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  final String id;
  final String category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;

  /// `HH:mm:ss` (a time on the `server_time` date) or full ISO-8601.
  final String publishedAt;
  final bool isRead;
  final String? link;

  Map<String, dynamic> toJson() => _$NoticeDtoToJson(this);
}

/// `GET /notices` response.
@JsonSerializable(fieldRename: FieldRename.snake)
class NoticesResponseDto {
  const NoticesResponseDto({required this.serverTime, required this.notices});

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);

  final String serverTime;
  final List<NoticeDto> notices;

  Map<String, dynamic> toJson() => _$NoticesResponseDtoToJson(this);
}
