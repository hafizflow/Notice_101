import 'package:dio/dio.dart';

import 'package:notice_101/features/notices/data/notice_dto.dart';

/// Thin HTTP wrapper: paths and JSON in, DTOs out. Lets DioException through;
/// the repository maps it.
class NoticeRemoteDataSource {
  const NoticeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<NoticesResponseDto> getNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? const {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(response.data!);
  }

  Future<void> markRead(String id) async {
    await _dio.post<Map<String, dynamic>>(
      '/notices/${Uri.encodeComponent(id)}/read',
    );
  }

  /// Contract extension (swipe-to-unread bonus), see README.
  Future<void> markUnread(String id) async {
    await _dio.post<Map<String, dynamic>>(
      '/notices/${Uri.encodeComponent(id)}/unread',
    );
  }

  /// Returns how many notices the server changed.
  Future<int> markAllRead() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return (response.data?['updated'] as num?)?.toInt() ?? 0;
  }
}
