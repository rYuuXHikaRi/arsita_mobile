import 'dart:convert';

import 'package:arsita_mobile/data/repositories/leave/remote_leave_repository.dart';
import 'package:arsita_mobile/data/services/api/api_client.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/leave.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../../testing/fixtures/api_fixtures.dart';

RemoteLeaveRepository _repo(
  Future<http.Response> Function(http.Request) handler,
) => RemoteLeaveRepository(
  apiClient: ApiClient(
    baseUri: Uri.parse('https://api.example.test'),
    client: MockClient(handler),
  ),
);

T _ok<T>(Result<T> result) => (result as Ok<T>).value;
ApiException _err<T>(Result<T> result) =>
    (result as Error<T>).error as ApiException;

void main() {
  group('RemoteLeaveRepository', () {
    test('types() reads GET /v1/leave/types', () async {
      late http.Request seen;
      final repo = _repo((request) async {
        seen = request;
        return http.Response(jsonEncode(ApiFixtures.leaveTypes), 200);
      });

      final types = _ok(await repo.types());
      expect(seen.method, 'GET');
      expect(seen.url.path, '/v1/leave/types');
      expect(types, ['Tahunan', 'Sakit', 'Izin']);
    });

    test('list() maps every contract field', () async {
      late http.Request seen;
      final repo = _repo((request) async {
        seen = request;
        return http.Response(jsonEncode(ApiFixtures.leaveList), 200);
      });

      final list = _ok(await repo.list());
      expect(seen.url.path, '/v1/leave');
      final item = list.single;
      expect(item.id, 10);
      expect(item.type, 'Izin');
      expect(item.startDate, '2026-12-19');
      expect(item.endDate, '2026-12-20');
      expect(item.reason, 'Urusan keluarga');
      expect(item.status, LeaveStatus.menunggu);
      expect(item.statusText, 'Menunggu');
      expect(item.rejectionReason, isNull);
      expect(item.createdAt.isUtc, isTrue);
      expect(item.canCancel, isTrue);
    });

    test('an unknown status maps to unknown but keeps the text', () async {
      final body = {
        'requests': [
          {
            ...(ApiFixtures.leaveList['requests'] as List).single as Map,
            'status': 'Diproses',
          },
        ],
      };
      final repo = _repo((_) async => http.Response(jsonEncode(body), 200));
      final item = _ok(await repo.list()).single;
      expect(item.status, LeaveStatus.unknown);
      expect(item.statusText, 'Diproses');
      expect(item.canCancel, isFalse);
    });

    test('list() is read-only', () async {
      final repo = _repo(
        (_) async => http.Response(jsonEncode(ApiFixtures.leaveList), 200),
      );
      final list = _ok(await repo.list());
      expect(() => list.add(list.first), throwsUnsupportedError);
    });

    test('submit() posts exactly the four contract fields', () async {
      late http.Request seen;
      final repo = _repo((request) async {
        seen = request;
        return http.Response(jsonEncode(ApiFixtures.leaveSubmit), 200);
      });

      final result = _ok(
        await repo.submit(
          const LeaveSubmission(
            type: 'Izin',
            startDate: '2026-12-19',
            endDate: '2026-12-20',
            reason: 'Urusan keluarga',
          ),
        ),
      );
      expect(seen.method, 'POST');
      expect(seen.url.path, '/v1/leave');
      expect(jsonDecode(seen.body), {
        'type': 'Izin',
        'start_date': '2026-12-19',
        'end_date': '2026-12-20',
        'reason': 'Urusan keluarga',
      });
      expect(result.id, 11);
      expect(result.status, LeaveStatus.menunggu);
    });

    test('submit() returns LEAVE_OVERLAP as an ApiException', () async {
      final repo = _repo(
        (_) async => http.Response(
          jsonEncode(
            ApiFixtures.errorBody(code: 'LEAVE_OVERLAP', message: 'Bentrok'),
          ),
          409,
        ),
      );
      final error = _err(
        await repo.submit(
          const LeaveSubmission(
            type: 'Izin',
            startDate: '2026-12-19',
            endDate: '2026-12-20',
            reason: 'x',
          ),
        ),
      );
      expect(error.code, ApiErrorCode.leaveOverlap);
      expect(error.httpStatus, 409);
    });

    test('cancel() posts to /v1/leave/{id}/cancel without a body', () async {
      late http.Request seen;
      final repo = _repo((request) async {
        seen = request;
        return http.Response(jsonEncode(ApiFixtures.statusOk), 200);
      });

      final result = await repo.cancel(10);
      expect(result, isA<Ok<void>>());
      expect(seen.method, 'POST');
      expect(seen.url.path, '/v1/leave/10/cancel');
      expect(seen.body, isEmpty);
    });

    test('cancel() returns LEAVE_NOT_PENDING', () async {
      final repo = _repo(
        (_) async => http.Response(
          jsonEncode(
            ApiFixtures.errorBody(
              code: 'LEAVE_NOT_PENDING',
              message: 'Sudah diproses',
            ),
          ),
          404,
        ),
      );
      expect(_err(await repo.cancel(10)).code, ApiErrorCode.leaveNotPending);
    });

    test('an empty cancel body is reported as unreadable', () async {
      final repo = _repo((_) async => http.Response('', 200));
      expect(_err(await repo.cancel(10)).code, ApiErrorCode.unreadableResponse);
    });

    test('a malformed list is unreadable, not a crash', () async {
      final repo = _repo(
        (_) async => http.Response(jsonEncode({'requests': 'oops'}), 200),
      );
      expect(_err(await repo.list()).code, ApiErrorCode.unreadableResponse);
    });
  });

  group('LeaveStatus.fromApi', () {
    test('maps the four contract values, any case', () {
      expect(LeaveStatus.fromApi('Menunggu'), LeaveStatus.menunggu);
      expect(LeaveStatus.fromApi('DISETUJUI'), LeaveStatus.disetujui);
      expect(LeaveStatus.fromApi(' ditolak '), LeaveStatus.ditolak);
      expect(LeaveStatus.fromApi('Dibatalkan'), LeaveStatus.dibatalkan);
      expect(LeaveStatus.fromApi(''), LeaveStatus.unknown);
    });
  });
}
