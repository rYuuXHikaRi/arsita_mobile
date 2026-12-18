import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:arsita_mobile/data/repositories/payslip/demo_payslip_pdf.dart';
import 'package:arsita_mobile/data/repositories/payslip/demo_payslip_repository.dart';
import 'package:arsita_mobile/data/repositories/payslip/payslip_repository.dart';
import 'package:arsita_mobile/data/repositories/payslip/remote_payslip_repository.dart';
import 'package:arsita_mobile/data/services/api/api_client.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/data/services/api/models/payslip_dto.dart';
import 'package:arsita_mobile/domain/models/payslip_document.dart';
import 'package:arsita_mobile/ui/core/strings/error_messages.dart';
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

  group('RemotePayslipRepository.fetchDocument', () {
    final pdf = demoPayslipPdf();

    RemotePayslipRepository build(
      http.Client client, {
      SessionLostCallback? onSessionLost,
      Duration documentTimeout = RemotePayslipRepository.defaultDocumentTimeout,
    }) => RemotePayslipRepository(
      documentTimeout: documentTimeout,
      apiClient: ApiClient(
        baseUri: Uri.parse('https://api.example.test/arsita-api'),
        tokenProvider: () => 'tok',
        deviceIdProvider: () => 'DEV-1',
        onSessionLost: onSessionLost,
        client: client,
      ),
    );

    http.Response pdfAnswer([List<int>? bytes]) => http.Response.bytes(
      bytes ?? pdf,
      200,
      headers: {'content-type': 'application/pdf'},
    );

    Future<Result<PayslipDocument>> fetch(RemotePayslipRepository repo) =>
        repo.fetchDocument(period: '2026-12', pin: '123456');

    test('one POST to /v1/payslip/pdf carries period and PIN', () async {
      final seen = <http.Request>[];
      final repo = build(
        MockClient((request) async {
          seen.add(request);
          return pdfAnswer();
        }),
      );

      final result = await fetch(repo);

      final document = (result as Ok<PayslipDocument>).value;
      expect(document.period, '2026-12');
      expect(document.bytes, pdf);
      expect(seen, hasLength(1));
      expect(seen.single.method, 'POST');
      expect(seen.single.url.host, 'api.example.test');
      expect(seen.single.url.path, '/arsita-api/v1/payslip/pdf');
      expect(jsonDecode(seen.single.body), {
        'period': '2026-12',
        'pin': '123456',
      });
    });

    test('never asks for a signed link or contacts another host', () async {
      final hosts = <String>{};
      final paths = <String>[];
      final repo = build(
        MockClient((request) async {
          hosts.add(request.url.host);
          paths.add(request.url.path);
          return pdfAnswer();
        }),
      );
      await fetch(repo);
      expect(hosts, {'api.example.test'});
      expect(paths, ['/arsita-api/v1/payslip/pdf']);
    });

    for (final entry in <(String, http.Response)>[
      (
        'a JSON body',
        http.Response(
          '{"url":"https://web.example.test/slip"}',
          200,
          headers: {'content-type': 'application/json'},
        ),
      ),
      (
        'an HTML page',
        http.Response(
          '<html>Akses ditolak</html>',
          200,
          headers: {'content-type': 'text/html'},
        ),
      ),
      (
        'bytes that are not a PDF',
        http.Response.bytes(
          utf8.encode('GIF89a not a pdf'),
          200,
          headers: {'content-type': 'application/pdf'},
        ),
      ),
    ]) {
      test('${entry.$1} is "not a payslip" and never a document', () async {
        final result = await fetch(build(MockClient((_) async => entry.$2)));
        final error = _apiError(result);
        expect(error.code, ApiErrorCode.notADocument);
        expect(ErrorMessages.forException(error), 'Slip gaji tidak ditemukan');
      });
    }

    test('5 MB is accepted, one byte more is not', () async {
      Uint8List sized(int n) => Uint8List(n)..setRange(0, 5, pdf.sublist(0, 5));
      const limit = RemotePayslipRepository.defaultMaxDocumentBytes;
      expect(limit, 5 * 1024 * 1024);

      final okResult = await fetch(
        build(MockClient((_) async => pdfAnswer(sized(limit)))),
      );
      expect((okResult as Ok<PayslipDocument>).value.sizeInBytes, limit);

      final tooBig = await fetch(
        build(MockClient((_) async => pdfAnswer(sized(limit + 1)))),
      );
      expect(_apiError(tooBig).code, ApiErrorCode.notADocument);
    });

    test(
      'the default timeout is 30 seconds and a slow answer times out',
      () async {
        expect(
          RemotePayslipRepository.defaultDocumentTimeout,
          const Duration(seconds: 30),
        );
        final never = Completer<http.Response>();
        final repo = build(
          MockClient((_) => never.future),
          documentTimeout: const Duration(milliseconds: 50),
        );
        expect(_apiError(await fetch(repo)).code, ApiErrorCode.timeout);
      },
    );

    group('error mapping uses fixed app texts, never the server text', () {
      const expectedText = <String, String>{
        ApiErrorCode.invalidPin:
            'PIN salah. Jika masalah berlanjut, hubungi SDM.',
        ApiErrorCode.nipMissing: 'NIP Anda belum terisi. Silakan hubungi SDM.',
        ApiErrorCode.slipNotVerified:
            'Slip gaji Anda belum diverifikasi. Silakan hubungi SDM.',
        ApiErrorCode.slipTypeUnsupported:
            'Slip gaji tidak tersedia untuk jenis kepegawaian Anda.',
        ApiErrorCode.slipSchemaPending: 'Slip gaji belum tersedia',
        ApiErrorCode.slipUnavailable: 'Slip gaji belum tersedia',
        ApiErrorCode.slipNotFound: 'Slip gaji tidak ditemukan',
        ApiErrorCode.slipUpstreamRefused:
            'Slip gaji belum dapat diambil. Silakan hubungi Tim EDP.',
        ApiErrorCode.slipUpstreamFailed:
            'Slip gaji belum dapat diambil. Silakan coba lagi.',
        ApiErrorCode.notEligible: 'Akun Anda tidak aktif. Silakan hubungi SDM.',
        ApiErrorCode.readOnly:
            'Server sedang tidak menerima perubahan. Silakan coba lagi nanti.',
      };

      for (final entry in <(int, String)>[
        (401, ApiErrorCode.invalidPin),
        (400, ApiErrorCode.nipMissing),
        (403, ApiErrorCode.slipNotVerified),
        (403, ApiErrorCode.slipTypeUnsupported),
        (503, ApiErrorCode.slipSchemaPending),
        (503, ApiErrorCode.slipUnavailable),
        (404, ApiErrorCode.slipNotFound),
        (502, ApiErrorCode.slipUpstreamRefused),
        (502, ApiErrorCode.slipUpstreamFailed),
        (403, ApiErrorCode.notEligible),
        (503, ApiErrorCode.readOnly),
      ]) {
        test('${entry.$1} ${entry.$2}', () async {
          var sessionLost = false;
          final repo = build(
            MockClient(
              (_) async => http.Response(
                jsonEncode({
                  'code': entry.$2,
                  'message': 'SERVER-TEXT',
                  'retry_after_seconds': null,
                }),
                entry.$1,
                headers: {'content-type': 'application/json'},
              ),
            ),
            onSessionLost: (_) => sessionLost = true,
          );

          final error = _apiError(await fetch(repo));

          expect(error.code, entry.$2);
          final text = ErrorMessages.forException(error);
          expect(text, expectedText[entry.$2]);
          expect(text, isNot(contains('SERVER-TEXT')));
          expect(sessionLost, isFalse);
        });
      }

      test('PIN_LIMIT keeps the countdown', () async {
        final repo = build(
          MockClient(
            (_) async => http.Response(
              jsonEncode({
                'code': 'PIN_LIMIT',
                'message': 'SERVER-TEXT',
                'retry_after_seconds': 900,
              }),
              429,
              headers: {'content-type': 'application/json'},
            ),
          ),
        );
        final error = _apiError(await fetch(repo));
        expect(error.retryAfterSeconds, 900);
        expect(
          ErrorMessages.forException(error),
          'Terlalu banyak percobaan. Coba lagi dalam 900 detik.',
        );
      });

      test('an unknown server code gets the generic sentence', () async {
        final repo = build(
          MockClient(
            (_) async => http.Response(
              jsonEncode({
                'code': 'SOMETHING_NEW',
                'message': 'SERVER-TEXT',
                'retry_after_seconds': null,
              }),
              502,
              headers: {'content-type': 'application/json'},
            ),
          ),
        );
        final error = _apiError(await fetch(repo));
        expect(error.code, 'SOMETHING_NEW');
        expect(ErrorMessages.forException(error), ErrorMessages.generic);
      });

      test('SESSION_EXPIRED still ends the session', () async {
        var lost = 0;
        final repo = build(
          MockClient(
            (_) async => http.Response(
              jsonEncode({
                'code': 'SESSION_EXPIRED',
                'message': 'x',
                'retry_after_seconds': null,
              }),
              401,
              headers: {'content-type': 'application/json'},
            ),
          ),
          onSessionLost: (_) => lost++,
        );
        expect(_apiError(await fetch(repo)).code, ApiErrorCode.sessionExpired);
        expect(lost, 1);
      });
    });

    test('prints nothing: no PIN, no payslip bytes', () async {
      final printed = <String>[];
      await runZoned(
        () async {
          await fetch(build(MockClient((_) async => pdfAnswer())));
          await fetch(
            build(
              MockClient(
                (_) async => http.Response(
                  jsonEncode({
                    'code': 'INVALID_PIN',
                    'message': 'x',
                    'retry_after_seconds': null,
                  }),
                  401,
                  headers: {'content-type': 'application/json'},
                ),
              ),
            ),
          );
        },
        zoneSpecification: ZoneSpecification(
          print: (self, parent, zone, line) => printed.add(line),
        ),
      );
      expect(printed.join('\n'), isNot(contains('123456')));
      expect(printed.join('\n'), isNot(contains('%PDF')));
    });
  });

  group('PayslipDocument', () {
    test('toString shows the size and never the bytes or a PIN', () {
      final document = PayslipDocument(
        period: '2026-12',
        bytes: demoPayslipPdf(),
      );
      expect(document.toString(), contains('2026-12'));
      expect(document.toString(), contains('${document.sizeInBytes}'));
      expect(document.toString(), isNot(contains('%PDF')));
      expect(document.toString(), isNot(contains('CONTOH')));
    });
  });

  group('DemoPayslipRepository.fetchDocument', () {
    test('returns the tiny bundled PDF and keeps the period', () async {
      final result = await DemoPayslipRepository().fetchDocument(
        period: '2026-11',
        pin: '123456',
      );
      final document = (result as Ok<PayslipDocument>).value;
      expect(document.period, '2026-11');
      expect(utf8.decode(document.bytes.sublist(0, 5)), '%PDF-');
      expect(
        utf8.decode(document.bytes.sublist(document.bytes.length - 6)),
        contains('%%EOF'),
      );
      expect(document.sizeInBytes, lessThan(1024));
      expect(latin1.decode(document.bytes), contains('CONTOH SLIP GAJI'));
      expect(latin1.decode(document.bytes), contains('Data palsu'));
    });

    test('is the same whether or not the ticket is pending', () async {
      for (final pending in [true, false]) {
        final result = await DemoPayslipRepository(
          simulatePending: pending,
        ).fetchDocument(period: '2026-12', pin: '123456');
        expect(result, isA<Ok<PayslipDocument>>());
      }
    });

    test('hands out a fresh copy each time', () {
      final first = demoPayslipPdf();
      first[0] = 0;
      expect(demoPayslipPdf()[0], 0x25);
    });
  });
}
