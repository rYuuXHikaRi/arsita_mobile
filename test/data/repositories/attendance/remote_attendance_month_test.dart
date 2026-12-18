import 'dart:convert';

import 'package:arsita_mobile/data/repositories/attendance/remote_attendance_repository.dart';
import 'package:arsita_mobile/data/services/api/api_client.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/attendance.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../../testing/fixtures/api_fixtures.dart';

Map<String, dynamic> _page(int page, {required bool hasMore, int count = 2}) =>
    {
      'records': [
        for (var i = 0; i < count; i++)
          {
            'id': page * 1000 + i,
            'scanned_at': '2026-12-14T08:0$i:00',
            'status': i.isEven ? 'masuk' : 'pulang',
            'type': 'qr',
            'auto_closed': false,
          },
      ],
      'page': page,
      'per_page': 100,
      'has_more': hasMore,
    };

RemoteAttendanceRepository _repo(
  Future<http.Response> Function(http.Request) handler,
) => RemoteAttendanceRepository(
  apiClient: ApiClient(
    baseUri: Uri.parse('https://api.example.test'),
    client: MockClient(handler),
  ),
);

void main() {
  group('monthHistory()', () {
    test('asks for the whole month with per_page 100', () async {
      late http.Request seen;
      final repo = _repo((request) async {
        seen = request;
        return http.Response(jsonEncode(_page(1, hasMore: false)), 200);
      });

      await repo.monthHistory(year: 2026, month: 12);
      expect(seen.url.path, '/v1/attendance/history');
      expect(seen.url.queryParameters, {
        'from': '2026-12-01',
        'to': '2026-12-31',
        'page': '1',
        'per_page': '100',
      });
    });

    test('uses the real last day of short and leap months', () async {
      final seen = <String>[];
      final repo = _repo((request) async {
        seen.add(request.url.queryParameters['to']!);
        return http.Response(jsonEncode(_page(1, hasMore: false)), 200);
      });
      await repo.monthHistory(year: 2026, month: 2);
      await repo.monthHistory(year: 2028, month: 2);
      await repo.monthHistory(year: 2026, month: 4);
      expect(seen, ['2026-02-28', '2028-02-29', '2026-04-30']);
    });

    test('follows has_more and joins the pages in order', () async {
      final pages = <String>[];
      final repo = _repo((request) async {
        final page = int.parse(request.url.queryParameters['page']!);
        pages.add('$page');
        return http.Response(jsonEncode(_page(page, hasMore: page < 3)), 200);
      });

      final result = await repo.monthHistory(year: 2026, month: 12);
      final records = (result as Ok<List<AttendanceHistoryRecord>>).value;
      expect(pages, ['1', '2', '3']);
      expect(records.map((r) => r.id), [1000, 1001, 2000, 2001, 3000, 3001]);
    });

    test('one page without has_more makes one request', () async {
      var calls = 0;
      final repo = _repo((_) async {
        calls++;
        return http.Response(jsonEncode(ApiFixtures.attendanceHistory), 200);
      });
      final result = await repo.monthHistory(year: 2026, month: 12);
      expect(calls, 1);
      expect((result as Ok<List<AttendanceHistoryRecord>>).value, hasLength(1));
    });

    test('an empty month is an empty list', () async {
      final repo = _repo(
        (_) async =>
            http.Response(jsonEncode(_page(1, hasMore: false, count: 0)), 200),
      );
      final result = await repo.monthHistory(year: 2026, month: 12);
      expect((result as Ok<List<AttendanceHistoryRecord>>).value, isEmpty);
    });

    test('an error on a later page fails the whole call', () async {
      final repo = _repo((request) async {
        final page = int.parse(request.url.queryParameters['page']!);
        if (page == 1) {
          return http.Response(jsonEncode(_page(1, hasMore: true)), 200);
        }
        return http.Response(
          jsonEncode(
            ApiFixtures.errorBody(code: 'UNAVAILABLE', message: 'Sibuk'),
          ),
          503,
        );
      });
      final result = await repo.monthHistory(year: 2026, month: 12);
      final error =
          (result as Error<List<AttendanceHistoryRecord>>).error
              as ApiException;
      expect(error.code, ApiErrorCode.unavailable);
    });

    test(
      'a server that never stops sending has_more ends in an error',
      () async {
        var calls = 0;
        final repo = _repo((request) async {
          calls++;
          return http.Response(jsonEncode(_page(calls, hasMore: true)), 200);
        });
        final result = await repo.monthHistory(year: 2026, month: 12);
        expect(calls, 20);
        expect(result, isA<Error<List<AttendanceHistoryRecord>>>());
      },
    );
  });

  group('summary()', () {
    test('sends from and to and maps the days', () async {
      late http.Request seen;
      final repo = _repo((request) async {
        seen = request;
        return http.Response(jsonEncode(ApiFixtures.attendanceSummary), 200);
      });

      final result = await repo.summary(from: '2026-12-01', to: '2026-12-31');
      expect(seen.url.path, '/v1/attendance/summary');
      expect(seen.url.queryParameters, {
        'from': '2026-12-01',
        'to': '2026-12-31',
      });
      final summary = (result as Ok<AttendanceSummary>).value;
      expect(summary.daysPresent, 1);
      expect(summary.days.single.date, '2026-12-14');
      expect(summary.days.single.firstIn.isUtc, isTrue);
      expect(summary.days.single.scheduledEnd, isNotNull);
    });

    test('a day without a schedule has a null scheduledEnd', () async {
      final body = {
        'days': [
          {
            'date': '2026-12-14',
            'first_in': '2026-12-14T08:02:11',
            'scheduled_end': null,
          },
        ],
        'days_present': 1,
      };
      final repo = _repo((_) async => http.Response(jsonEncode(body), 200));
      final result = await repo.summary(from: '2026-12-14', to: '2026-12-14');
      expect(
        (result as Ok<AttendanceSummary>).value.days.single.scheduledEnd,
        isNull,
      );
    });

    test('returns the API error', () async {
      final repo = _repo(
        (_) async => http.Response(
          jsonEncode(
            ApiFixtures.errorBody(code: 'INVALID_INPUT', message: 'Salah'),
          ),
          400,
        ),
      );
      final result = await repo.summary(from: 'x', to: 'y');
      expect(
        ((result as Error<AttendanceSummary>).error as ApiException).code,
        ApiErrorCode.invalidInput,
      );
    });
  });

  group('monthlyRecap()', () {
    test('asks for the month and reads late minutes per date', () async {
      late http.Request seen;
      final repo = _repo((request) async {
        seen = request;
        return http.Response(
          jsonEncode({
            'month': '2026-12',
            'days': [
              {'date': '2026-12-01', 'late': true, 'late_minutes': 10},
              {'date': '2026-12-02', 'late': false, 'late_minutes': 0},
              // Not counted: minutes present but `late` false.
              {'date': '2026-12-03', 'late': false, 'late_minutes': 7},
            ],
          }),
          200,
        );
      });

      final result = await repo.monthlyRecap(year: 2026, month: 12);

      expect(seen.url.path, '/v1/attendance/monthly');
      expect(seen.url.queryParameters, {'month': '2026-12'});
      expect((result as Ok<MonthlyRecap>).value.lateMinutesByDate, {
        '2026-12-01': 10,
        '2026-12-02': 0,
        '2026-12-03': 0,
      });
    });

    test('returns the error when the route is not there', () async {
      final repo = _repo(
        (_) async => http.Response(
          jsonEncode(
            ApiFixtures.errorBody(code: 'NOT_FOUND', message: 'Tidak ada'),
          ),
          404,
        ),
      );

      final result = await repo.monthlyRecap(year: 2026, month: 12);
      expect(result, isA<Error<MonthlyRecap>>());
    });
  });
}
