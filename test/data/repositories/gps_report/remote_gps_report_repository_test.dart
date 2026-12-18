import 'dart:convert';

import 'package:arsita_mobile/data/repositories/gps_report/remote_gps_report_repository.dart';
import 'package:arsita_mobile/data/services/api/api_client.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/location_fix.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

LocationFix _fix() => LocationFix(
  latitude: -6.2,
  longitude: 106.8,
  accuracyMeters: 8,
  timestamp: DateTime(2026, 12, 18),
  isMocked: true,
);

RemoteGpsReportRepository _repo(
  Future<http.Response> Function(http.Request) handler,
) => RemoteGpsReportRepository(
  apiClient: ApiClient(
    baseUri: Uri.parse('https://api.example.test'),
    client: MockClient(handler),
  ),
);

void main() {
  group('RemoteGpsReportRepository', () {
    test('posts exactly lat, lng, accuracy and provider', () async {
      late http.Request seen;
      final repo = _repo((request) async {
        seen = request;
        return http.Response(jsonEncode({'status': 'ok'}), 200);
      });

      final result = await repo.report(_fix());

      expect(result, isA<Ok<void>>());
      expect(seen.method, 'POST');
      expect(seen.url.path, '/v1/attendance/gps-report');
      expect(jsonDecode(seen.body), {
        'lat': -6.2,
        'lng': 106.8,
        'accuracy': 8,
        'provider': 'gps',
      });
    });

    test('returns the error when the route is not deployed (404)', () async {
      final repo = _repo(
        (_) async => http.Response(
          jsonEncode({'code': 'NOT_FOUND', 'message': 'Tidak ditemukan'}),
          404,
        ),
      );

      final result = await repo.report(_fix());

      expect(result, isA<Error<void>>());
      expect(
        ((result as Error<void>).error as ApiException).code,
        ApiErrorCode.notFound,
      );
    });
  });
}
