import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// An in-process fake of the notices API, plugged into Dio as its
/// [HttpClientAdapter]. The app talks real HTTP semantics (paths, status
/// codes, JSON bodies) through the normal Dio stack, so swapping in a real
/// server means replacing only this adapter.
///
/// Contract (see README):
/// - `GET  /notices`               → 200 `{ server_time, notices }`
/// - `GET  /notices?filter=unread` → 200, same shape, only `is_read: false`
/// - `POST /notices/{id}/read`     → 200 `{ id, is_read: true }`, 404 if unknown
/// - `POST /notices/read-all`      → 200 `{ updated: <count> }`
/// - `POST /notices/{id}/unread`   → 200 `{ id, is_read: false }`, 404 if unknown
///   (contract EXTENSION for the swipe-to-unread bonus; not in the brief)
///
/// Read flags live in memory, so the next GET reflects a successful POST.
/// There are no random errors: [failNextLoad] / [failNextSave] are asked on
/// every request and say whether to fail this one.
class MockApiAdapter implements HttpClientAdapter {
  MockApiAdapter({
    required this.loadSeed,
    required this.now,
    required this.getDelay,
    required this.postDelay,
    required this.failNextLoad,
    required this.failNextSave,
    required this.forceEmpty,
  });

  /// Returns the seed JSON (`assets/mock/notices.json`).
  final Future<String> Function() loadSeed;
  final DateTime Function() now;
  final Duration getDelay;
  final Duration postDelay;

  /// Consumed once per request: true means "fail this one".
  final bool Function() failNextLoad;
  final bool Function() failNextSave;
  final bool Function() forceEmpty;

  /// The seed is loaded once. Caching the Future (not the list) means two
  /// requests arriving before the first load finishes share one copy, so
  /// neither can overwrite flags the other already changed.
  Future<List<Map<String, dynamic>>>? _notices;

  static final RegExp _markPath = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final notices = await _ensureSeed();
    final method = options.method.toUpperCase();
    final path = options.uri.path;

    await Future<void>.delayed(method == 'GET' ? getDelay : postDelay);

    if (method == 'GET' && path == '/notices') {
      if (failNextLoad()) return _error(503, 'service_unavailable');
      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      final items = forceEmpty()
          ? const <Map<String, dynamic>>[]
          : [
              for (final n in notices)
                if (!unreadOnly || n['is_read'] != true) n,
            ];
      return _json(200, {
        'server_time': now().toIso8601String(),
        'notices': items,
      });
    }

    if (method == 'POST' && path == '/notices/read-all') {
      if (failNextSave()) return _error(500, 'save_failed');
      var updated = 0;
      for (final n in notices) {
        if (n['is_read'] != true) {
          n['is_read'] = true;
          updated++;
        }
      }
      return _json(200, {'updated': updated});
    }

    final match = _markPath.firstMatch(path);
    if (method == 'POST' && match != null) {
      if (failNextSave()) return _error(500, 'save_failed');
      final id = match.group(1)!;
      final isRead = match.group(2) == 'read';
      final notice = notices.where((n) => n['id'] == id).firstOrNull;
      if (notice == null) return _error(404, 'notice_not_found');
      notice['is_read'] = isRead;
      return _json(200, {'id': id, 'is_read': isRead});
    }

    return _error(404, 'route_not_found');
  }

  @override
  void close({bool force = false}) {}

  Future<List<Map<String, dynamic>>> _ensureSeed() => _notices ??= _loadSeed();

  Future<List<Map<String, dynamic>>> _loadSeed() async {
    final json = jsonDecode(await loadSeed()) as Map<String, dynamic>;
    final shift = _seedShift(json['seed_reference_date'] as String?);
    final notices = [
      for (final raw in json['notices'] as List<dynamic>)
        _rebase(Map<String, dynamic>.of(raw as Map<String, dynamic>), shift),
    ];
    return notices;
  }

  /// Whole days between the seed's reference date and today. Full ISO dates
  /// are moved by this much so the demo always reads "Yesterday", "Mon", ...
  /// instead of drifting into the past. Time-only values need no shift: they
  /// are already relative to `server_time`.
  Duration _seedShift(String? referenceDate) {
    final ref = referenceDate == null ? null : DateTime.tryParse(referenceDate);
    if (ref == null) return Duration.zero;
    final today = now();
    final days = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(ref.year, ref.month, ref.day)).inDays;
    return Duration(days: days);
  }

  Map<String, dynamic> _rebase(Map<String, dynamic> notice, Duration shift) {
    final published = notice['published_at'];
    if (published is String && published.contains('T')) {
      final parsed = DateTime.tryParse(published);
      if (parsed != null) {
        notice['published_at'] = parsed.add(shift).toIso8601String();
      }
    }
    return notice;
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  ResponseBody _error(int status, String code) =>
      _json(status, {'error': code});
}
