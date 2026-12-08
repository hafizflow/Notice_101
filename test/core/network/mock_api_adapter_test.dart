import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/mock_backend.dart';

void main() {
  late TestSwitches switches;
  late Dio dio;

  setUp(() {
    switches = TestSwitches();
    dio = buildDio(buildAdapter(switches), switches);
  });

  Future<List<Map<String, dynamic>>> getNotices({bool unread = false}) async {
    final r = await dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unread ? {'filter': 'unread'} : null,
    );
    expect(r.statusCode, 200);
    expect(r.data!['server_time'], isA<String>());
    return (r.data!['notices'] as List<dynamic>).cast<Map<String, dynamic>>();
  }

  test('GET /notices returns the 12 seed notices', () async {
    final notices = await getNotices();
    expect(notices, hasLength(12));
    expect(notices.first['id'], 'n_001');
  });

  test('GET /notices?filter=unread returns only unread', () async {
    final unread = await getNotices(unread: true);
    expect(unread, hasLength(6));
    expect(unread.every((n) => n['is_read'] == false), isTrue);
  });

  test('POST /notices/{id}/read is reflected by the next GET', () async {
    final r = await dio.post<Map<String, dynamic>>('/notices/n_001/read');
    expect(r.data, {'id': 'n_001', 'is_read': true});
    final n1 = (await getNotices()).firstWhere((n) => n['id'] == 'n_001');
    expect(n1['is_read'], isTrue);
    expect(await getNotices(unread: true), hasLength(5));
  });

  test('POST /notices/read-all reports the count and marks all', () async {
    final r = await dio.post<Map<String, dynamic>>('/notices/read-all');
    expect(r.data, {'updated': 6});
    expect(await getNotices(unread: true), isEmpty);
    final again = await dio.post<Map<String, dynamic>>('/notices/read-all');
    expect(again.data, {'updated': 0});
  });

  test(
    'POST /notices/{id}/unread (contract extension) flips it back',
    () async {
      final r = await dio.post<Map<String, dynamic>>('/notices/n_002/unread');
      expect(r.data, {'id': 'n_002', 'is_read': false});
      expect(await getNotices(unread: true), hasLength(7));
    },
  );

  test('unknown id is a 404', () async {
    await expectLater(
      dio.post<void>('/notices/nope/read'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          404,
        ),
      ),
    );
  });

  test('concurrent first requests share one seed (no lost flags)', () async {
    final results = await Future.wait([
      dio.get<Map<String, dynamic>>('/notices'),
      dio.post<Map<String, dynamic>>('/notices/n_001/read'),
    ]);
    expect(results.last.statusCode, 200);
    expect(await getNotices(unread: true), hasLength(5));
  });

  test('unknown route is a 404', () async {
    await expectLater(dio.get<void>('/nothing'), throwsA(isA<DioException>()));
  });

  test('failNextLoad fails exactly one GET', () async {
    switches.failNextLoad = true;
    await expectLater(
      getNotices(),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          503,
        ),
      ),
    );
    expect(await getNotices(), hasLength(12));
  });

  test('failNextSave fails one POST and does not change state', () async {
    switches.failNextSave = true;
    await expectLater(
      dio.post<void>('/notices/n_001/read'),
      throwsA(isA<DioException>()),
    );
    expect(await getNotices(unread: true), hasLength(6));
    await dio.post<void>('/notices/n_001/read');
    expect(await getNotices(unread: true), hasLength(5));
  });

  test('forceEmpty returns an empty list until turned off', () async {
    switches.forceEmpty = true;
    expect(await getNotices(), isEmpty);
    expect(await getNotices(), isEmpty);
    switches.forceEmpty = false;
    expect(await getNotices(), hasLength(12));
  });

  test('offline requests fail with a connection error', () async {
    switches.online = false;
    await expectLater(
      getNotices(),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );
  });

  test('ISO dates are shifted so the seed stays fresh', () async {
    // Three days after the seed reference date (2026-12-09).
    final later = buildDio(
      buildAdapter(switches, now: DateTime(2026, 12, 12, 10)),
      switches,
    );
    final r = await later.get<Map<String, dynamic>>('/notices');
    final n7 = (r.data!['notices'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .firstWhere((n) => n['id'] == 'n_007');
    final published = DateTime.parse(n7['published_at'] as String);
    expect(published, DateTime.parse('2026-12-11T18:20:00+06:00'));
    // Time-only values are left untouched.
    final n1 = (r.data!['notices'] as List<dynamic>).first as Map;
    expect(n1['published_at'], '09:45:00');
  });
}
