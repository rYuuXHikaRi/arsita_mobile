import 'dart:convert';

import 'package:arsita_mobile/data/repositories/schedule/demo_schedule_repository.dart';
import 'package:arsita_mobile/data/repositories/schedule/remote_schedule_repository.dart';
import 'package:arsita_mobile/data/services/api/api_client.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../../testing/fixtures/api_fixtures.dart';

RemoteScheduleRepository _repo(
  Future<http.Response> Function(http.Request) handler,
) => RemoteScheduleRepository(
  apiClient: ApiClient(
    baseUri: Uri.parse('https://api.example.test'),
    client: MockClient(handler),
  ),
);

T _ok<T>(Result<T> result) => (result as Ok<T>).value;
ApiException _err<T>(Result<T> result) =>
    (result as Error<T>).error as ApiException;

void main() {
  group('RemoteScheduleRepository', () {
    test(
      'requests the full calendar month range on GET /v1/schedule',
      () async {
        late http.Request seen;
        final repo = _repo((request) async {
          seen = request;
          return http.Response(
            jsonEncode({
              'days': [
                {
                  'date': '2026-12-01',
                  'source': 'individu',
                  'shifts': [
                    {
                      'shift': 1,
                      'start': '2026-12-01T07:30:00',
                      'end': '2026-12-01T14:30:00',
                    },
                  ],
                },
                {
                  'date': '2026-12-04',
                  'source': 'divisi',
                  'shifts': [
                    {
                      'shift': null,
                      'start': '2026-12-04T07:30:00',
                      'end': '2026-12-04T16:30:00',
                    },
                  ],
                },
              ],
            }),
            200,
          );
        });

        final days = _ok(await repo.month(year: 2026, month: 12));
        expect(seen.method, 'GET');
        expect(seen.url.path, '/v1/schedule');
        expect(seen.url.queryParameters, {
          'from': '2026-12-01',
          'to': '2026-12-31',
        });

        expect(days, hasLength(2));
        expect(days[0].date, '2026-12-01');
        expect(days[0].source, 'individu');
        expect(days[0].shifts.single.shift, 1);
        expect(WibTime.formatTime(days[0].shifts.single.start), '07:30');
        expect(WibTime.formatTime(days[0].shifts.single.end), '14:30');

        expect(days[1].date, '2026-12-04');
        expect(days[1].shifts.single.shift, isNull);
        expect(() => days.add(days.first), throwsUnsupportedError);
      },
    );

    test('uses real last day for February, leap February, and April', () async {
      final seenTo = <String>[];
      final repo = _repo((request) async {
        seenTo.add(request.url.queryParameters['to']!);
        return http.Response(jsonEncode({'days': const []}), 200);
      });

      await repo.month(year: 2026, month: 2);
      await repo.month(year: 2028, month: 2);
      await repo.month(year: 2026, month: 4);

      expect(seenTo, ['2026-02-28', '2028-02-29', '2026-04-30']);
    });

    test('maps API error responses to ApiException', () async {
      final repo = _repo(
        (_) async => http.Response(
          jsonEncode(
            ApiFixtures.errorBody(code: 'UNAVAILABLE', message: 'Sibuk'),
          ),
          503,
        ),
      );

      final error = _err(await repo.month(year: 2026, month: 12));
      expect(error.code, ApiErrorCode.unavailable);
      expect(error.httpStatus, 503);
    });

    test(
      'malformed JSON returns unreadableResponse instead of crashing',
      () async {
        final repo = _repo(
          (_) async => http.Response(jsonEncode({'days': 'not-a-list'}), 200),
        );

        final error = _err(await repo.month(year: 2026, month: 12));
        expect(error.code, ApiErrorCode.unreadableResponse);
      },
    );
  });

  group('DemoScheduleRepository', () {
    test(
      'generates weekdays, null-shift Fridays, and empty weekends',
      () async {
        const repo = DemoScheduleRepository();
        final days = _ok(await repo.month(year: 2026, month: 12));

        expect(days, hasLength(31));
        // 2026-12-01 is Tuesday -> Shift 1 07:30-14:30
        final tuesday = days.firstWhere((d) => d.date == '2026-12-01');
        expect(tuesday.shifts.single.shift, 1);
        expect(WibTime.formatTime(tuesday.shifts.single.start), '07:30');
        expect(WibTime.formatTime(tuesday.shifts.single.end), '14:30');

        // 2026-12-04 is Friday -> null shift 07:30-16:30
        final friday = days.firstWhere((d) => d.date == '2026-12-04');
        expect(friday.shifts.single.shift, isNull);
        expect(WibTime.formatTime(friday.shifts.single.start), '07:30');
        expect(WibTime.formatTime(friday.shifts.single.end), '16:30');

        // 2026-12-05 is Saturday and 2026-12-06 is Sunday -> empty shifts
        final saturday = days.firstWhere((d) => d.date == '2026-12-05');
        final sunday = days.firstWhere((d) => d.date == '2026-12-06');
        expect(saturday.shifts, isEmpty);
        expect(sunday.shifts, isEmpty);
      },
    );
  });
}
