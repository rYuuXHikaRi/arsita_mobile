import 'dart:convert';

import 'package:arsita_mobile/data/repositories/payslip/demo_payslip_repository.dart';
import 'package:arsita_mobile/data/repositories/payslip/payslip_repository.dart';
import 'package:arsita_mobile/data/repositories/payslip/remote_payslip_repository.dart';
import 'package:arsita_mobile/data/services/api/api_client.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/data/services/api/models/payslip_dto.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ApiException _apiError<T>(Result<T> result) =>
    (result as Error<T>).error as ApiException;

void main() {
  group('PayslipTicketDto', () {
    test('parses valid response fields', () {
      final dto = PayslipTicketDto.fromJson({
        'type': 'blu',
        'period': '2026-12',
        'exp': 1797500060,
        'url': 'https://php.example.test/download-slip?token=abc',
      });
      expect(dto.type, 'blu');
      expect(dto.period, '2026-12');
      expect(dto.exp, 1797500060);
      expect(dto.url, 'https://php.example.test/download-slip?token=abc');
    });

    test('throws FormatException when url is missing', () {
      expect(
        () => PayslipTicketDto.fromJson({
          'type': 'blu',
          'period': '2026-12',
          'exp': 1797500060,
        }),
        throwsFormatException,
      );
    });
  });

  group('RemotePayslipRepository', () {
    test(
      'posts period and pin to /v1/payslip and never calls ticket url',
      () async {
        final seenRequests = <http.Request>[];
        final repo = RemotePayslipRepository(
          apiClient: ApiClient(
            baseUri: Uri.parse('https://api.example.test'),
            tokenProvider: () => 'tok',
            deviceIdProvider: () => 'DEV-1',
            client: MockClient((request) async {
              seenRequests.add(request);
              return http.Response(
                jsonEncode({
                  'type': 'blu',
                  'period': '2026-12',
                  'exp': 1797500060,
                  'url': 'https://php.example.test/slip?t=1',
                }),
                200,
              );
            }),
          ),
        );

        final result = await repo.requestTicket(
          period: '2026-12',
          pin: '123456',
        );
        expect(result, isA<Ok<PayslipTicket>>());
        final ticket = (result as Ok<PayslipTicket>).value;
        expect(ticket.period, '2026-12');
        expect(ticket.type, 'blu');
        expect(seenRequests, hasLength(1));
        expect(seenRequests.single.method, 'POST');
        expect(seenRequests.single.url.path, '/v1/payslip');
        expect(jsonDecode(seenRequests.single.body), {
          'period': '2026-12',
          'pin': '123456',
        });
      },
    );

    test(
      'INVALID_PIN returns error and does not trigger onSessionLost',
      () async {
        var sessionLost = false;
        final repo = RemotePayslipRepository(
          apiClient: ApiClient(
            baseUri: Uri.parse('https://api.example.test'),
            onSessionLost: (_) => sessionLost = true,
            client: MockClient(
              (_) async => http.Response(
                jsonEncode({
                  'code': 'INVALID_PIN',
                  'message': 'PIN salah',
                  'retry_after_seconds': null,
                }),
                401,
              ),
            ),
          ),
        );

        final result = await repo.requestTicket(
          period: '2026-12',
          pin: '000000',
        );
        expect(_apiError(result).code, ApiErrorCode.invalidPin);
        expect(sessionLost, isFalse);
      },
    );

    for (final entry in <(int, String)>[
      (503, ApiErrorCode.slipSchemaPending),
      (503, ApiErrorCode.slipUnavailable),
      (501, ApiErrorCode.payrollPending),
      (400, ApiErrorCode.nipMissing),
      (403, ApiErrorCode.slipNotVerified),
      (403, ApiErrorCode.slipTypeUnsupported),
      (503, ApiErrorCode.readOnly),
    ]) {
      test('maps HTTP ${entry.$1} ${entry.$2}', () async {
        final repo = RemotePayslipRepository(
          apiClient: ApiClient(
            baseUri: Uri.parse('https://api.example.test'),
            client: MockClient(
              (_) async => http.Response(
                jsonEncode({
                  'code': entry.$2,
                  'message': 'server msg',
                  'retry_after_seconds': null,
                }),
                entry.$1,
              ),
            ),
          ),
        );

        final result = await repo.requestTicket(
          period: '2026-12',
          pin: '123456',
        );
        expect(_apiError(result).code, entry.$2);
      });
    }

    test('PIN_LIMIT preserves retryAfterSeconds', () async {
      final repo = RemotePayslipRepository(
        apiClient: ApiClient(
          baseUri: Uri.parse('https://api.example.test'),
          client: MockClient(
            (_) async => http.Response(
              jsonEncode({
                'code': 'PIN_LIMIT',
                'message': 'Terlalu banyak',
                'retry_after_seconds': 900,
              }),
              429,
            ),
          ),
        ),
      );

      final result = await repo.requestTicket(period: '2026-12', pin: '123456');
      final error = _apiError(result);
      expect(error.code, ApiErrorCode.pinLimit);
      expect(error.retryAfterSeconds, 900);
    });
  });

  group('DemoPayslipRepository', () {
    test('defaults to SLIP_SCHEMA_PENDING', () async {
      final result = await DemoPayslipRepository().requestTicket(
        period: '2026-12',
        pin: '123456',
      );
      expect(_apiError(result).code, ApiErrorCode.slipSchemaPending);
    });

    test('returns simulated ticket when simulatePending is false', () async {
      final result = await DemoPayslipRepository(
        simulatePending: false,
      ).requestTicket(period: '2026-12', pin: '123456');
      expect(result, isA<Ok<PayslipTicket>>());
      expect((result as Ok<PayslipTicket>).value.period, '2026-12');
    });
  });
}
