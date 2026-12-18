import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:arsita_mobile/data/services/api/api_client.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// `%PDF-`
const _pdfMagic = [0x25, 0x50, 0x44, 0x46, 0x2D];

Uint8List _pdf([int total = 40]) {
  final bytes = Uint8List(total);
  bytes.setRange(0, _pdfMagic.length, _pdfMagic);
  return bytes;
}

/// A client whose answer the test builds by hand, to control the body stream.
class _StreamClient extends http.BaseClient {
  _StreamClient(this.handler);

  final Future<http.StreamedResponse> Function(http.BaseRequest request)
  handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      handler(request);
}

ApiClient _client(
  http.Client client, {
  SessionLostCallback? onSessionLost,
  Duration timeout = const Duration(seconds: 10),
}) => ApiClient(
  baseUri: Uri.parse('https://api.example.test/arsita-api'),
  client: client,
  tokenProvider: () => 'tok-1',
  deviceIdProvider: () => 'DEV-1',
  onSessionLost: onSessionLost,
  timeout: timeout,
);

Future<Result<Uint8List>> _post(
  ApiClient client, {
  int maxBytes = 1000,
  Duration? timeout,
}) => client.postForBytes(
  '/v1/payslip/pdf',
  body: {'period': '2026-12', 'pin': '123456'},
  contentType: 'application/pdf',
  signature: _pdfMagic,
  maxBytes: maxBytes,
  timeout: timeout,
);

ApiException _error(Result<Uint8List> result) =>
    (result as Error<Uint8List>).error as ApiException;

http.Response _json(String code, int status, {int? retryAfter}) =>
    http.Response(
      jsonEncode({
        'code': code,
        'message': 'SERVER-TEXT',
        'retry_after_seconds': retryAfter,
      }),
      status,
      headers: {'content-type': 'application/json'},
    );

void main() {
  group('ApiClient.postForBytes', () {
    test('posts JSON with the session headers and returns the bytes', () async {
      late http.Request seen;
      final client = _client(
        MockClient((request) async {
          seen = request;
          return http.Response.bytes(
            _pdf(),
            200,
            headers: {'content-type': 'application/pdf'},
          );
        }),
      );

      final result = await _post(client);

      expect((result as Ok<Uint8List>).value, _pdf());
      expect(seen.method, 'POST');
      expect(seen.url.path, '/arsita-api/v1/payslip/pdf');
      expect(seen.headers['Accept'], 'application/pdf, application/json');
      expect(seen.headers['Content-Type'], 'application/json');
      expect(seen.headers['Authorization'], 'Bearer tok-1');
      expect(seen.headers['X-Device-Id'], 'DEV-1');
      expect(jsonDecode(seen.body), {'period': '2026-12', 'pin': '123456'});
    });

    test('ignores case and parameters of the content type', () async {
      for (final header in [
        'Application/PDF',
        'application/pdf; charset=binary',
        '  application/pdf ;q=1',
      ]) {
        final client = _client(
          MockClient(
            (_) async => http.Response.bytes(
              _pdf(),
              200,
              headers: {'content-type': header},
            ),
          ),
        );
        expect(await _post(client), isA<Ok<Uint8List>>(), reason: header);
      }
    });

    group('refuses a 2xx answer that is not the file', () {
      final cases = <String, http.Response>{
        'JSON': http.Response(
          '{"url":"https://x.example.test"}',
          200,
          headers: {'content-type': 'application/json'},
        ),
        'HTML': http.Response(
          '<html>Akses ditolak</html>',
          200,
          headers: {'content-type': 'text/html'},
        ),
        'no content type': http.Response.bytes(_pdf(), 200),
        'a near miss of the type': http.Response.bytes(
          _pdf(),
          200,
          headers: {'content-type': 'application/pdfx'},
        ),
        'a PDF type but other bytes': http.Response(
          'not a pdf at all',
          200,
          headers: {'content-type': 'application/pdf'},
        ),
        'a PDF type with a short signature': http.Response.bytes(
          [0x25, 0x50, 0x44, 0x46],
          200,
          headers: {'content-type': 'application/pdf'},
        ),
        'an empty body': http.Response.bytes(
          const [],
          200,
          headers: {'content-type': 'application/pdf'},
        ),
      };

      for (final entry in cases.entries) {
        test(entry.key, () async {
          final client = _client(MockClient((_) async => entry.value));
          final error = _error(await _post(client));
          expect(error.code, ApiErrorCode.notADocument);
          expect(error.httpStatus, 200);
          expect(error.toString(), isNot(contains('Akses')));
        });
      }
    });

    test('accepts exactly the size limit, refuses one byte more', () async {
      Future<Result<Uint8List>> run(int size) => _post(
        _client(
          MockClient(
            (_) async => http.Response.bytes(
              _pdf(size),
              200,
              headers: {'content-type': 'application/pdf'},
            ),
          ),
        ),
        maxBytes: 1000,
      );

      expect(await run(1000), isA<Ok<Uint8List>>());
      expect(_error(await run(1001)).code, ApiErrorCode.notADocument);
    });

    test('stops reading once the limit is passed', () async {
      var chunksSent = 0;
      var cancelled = false;
      late StreamController<List<int>> controller;
      controller = StreamController<List<int>>(
        onListen: () {
          // Far more data than the limit, one chunk at a time.
          Timer.periodic(const Duration(milliseconds: 1), (timer) {
            if (controller.isClosed || cancelled) {
              timer.cancel();
              return;
            }
            chunksSent++;
            controller.add(_pdf(400));
            if (chunksSent >= 500) timer.cancel();
          });
        },
        onCancel: () => cancelled = true,
      );
      final client = _client(
        _StreamClient(
          (request) async => http.StreamedResponse(
            controller.stream,
            200,
            headers: {'content-type': 'application/pdf'},
            request: request,
          ),
        ),
      );

      final result = await _post(client, maxBytes: 1000);

      expect(_error(result).code, ApiErrorCode.notADocument);
      expect(cancelled, isTrue);
      expect(chunksSent, lessThan(10));
    });

    test('refuses a declared size over the limit without reading', () async {
      var listened = false;
      final controller = StreamController<List<int>>(
        onListen: () => listened = true,
      );
      final client = _client(
        _StreamClient(
          (request) async => http.StreamedResponse(
            controller.stream,
            200,
            contentLength: 5000,
            headers: {'content-type': 'application/pdf'},
            request: request,
          ),
        ),
      );

      final result = await _post(client, maxBytes: 1000);

      expect(_error(result).code, ApiErrorCode.notADocument);
      // Listened only to cancel; no data was asked for.
      expect(listened, isTrue);
      expect(controller.hasListener, isFalse);
    });

    group('error answers keep the normal mapping', () {
      test(
        'INVALID_PIN is an ApiException and does not end the session',
        () async {
          var lost = 0;
          final client = _client(
            MockClient((_) async => _json(ApiErrorCode.invalidPin, 401)),
            onSessionLost: (_) => lost++,
          );
          final error = _error(await _post(client));
          expect(error.code, ApiErrorCode.invalidPin);
          expect(error.httpStatus, 401);
          expect(lost, 0);
        },
      );

      test('PIN_LIMIT keeps retry_after_seconds', () async {
        final client = _client(
          MockClient(
            (_) async => _json(ApiErrorCode.pinLimit, 429, retryAfter: 900),
          ),
        );
        final error = _error(await _post(client));
        expect(error.code, ApiErrorCode.pinLimit);
        expect(error.retryAfterSeconds, 900);
      });

      test('SESSION_EXPIRED fires onSessionLost once', () async {
        var lost = 0;
        final client = _client(
          MockClient((_) async => _json(ApiErrorCode.sessionExpired, 401)),
          onSessionLost: (_) => lost++,
        );
        expect(_error(await _post(client)).code, ApiErrorCode.sessionExpired);
        expect(lost, 1);
      });

      test('a non-JSON error page is unreadable, not a document', () async {
        final client = _client(
          MockClient(
            (_) async => http.Response(
              '<html>502 Bad Gateway</html>',
              502,
              headers: {'content-type': 'text/html'},
            ),
          ),
        );
        final error = _error(await _post(client));
        expect(error.code, ApiErrorCode.unreadableResponse);
        expect(error.httpStatus, 502);
      });

      test('an oversized error body is unreadable', () async {
        final client = _client(
          MockClient(
            (_) async => http.Response.bytes(
              Uint8List(70 * 1024),
              500,
              headers: {'content-type': 'application/json'},
            ),
          ),
        );
        expect(
          _error(await _post(client)).code,
          ApiErrorCode.unreadableResponse,
        );
      });
    });

    group('transport failures', () {
      test('a connection error is offline', () async {
        final client = _client(
          MockClient((_) async => throw http.ClientException('no route')),
        );
        expect(_error(await _post(client)).code, ApiErrorCode.offline);
      });

      test('no answer within the timeout is a timeout', () async {
        final never = Completer<http.StreamedResponse>();
        final client = _client(_StreamClient((_) => never.future));
        final result = await _post(
          client,
          timeout: const Duration(milliseconds: 50),
        );
        expect(_error(result).code, ApiErrorCode.timeout);
      });

      test(
        'a body that stalls is a timeout and the read is cancelled',
        () async {
          var cancelled = false;
          final controller = StreamController<List<int>>(
            onCancel: () => cancelled = true,
          );
          controller.add(_pdf(10));
          final client = _client(
            _StreamClient(
              (request) async => http.StreamedResponse(
                controller.stream,
                200,
                headers: {'content-type': 'application/pdf'},
                request: request,
              ),
            ),
          );

          final result = await _post(
            client,
            timeout: const Duration(milliseconds: 80),
          );

          expect(_error(result).code, ApiErrorCode.timeout);
          expect(cancelled, isTrue);
        },
      );

      test('the timeout argument replaces the client default', () async {
        final client = _client(
          MockClient((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 120));
            return http.Response.bytes(
              _pdf(),
              200,
              headers: {'content-type': 'application/pdf'},
            );
          }),
          timeout: const Duration(milliseconds: 30),
        );
        expect(
          await _post(client, timeout: const Duration(seconds: 2)),
          isA<Ok<Uint8List>>(),
        );
        expect(_error(await _post(client)).code, ApiErrorCode.timeout);
      });
    });

    test('prints nothing: no PIN, no body', () async {
      final printed = <String>[];
      await runZoned(
        () async {
          final ok = _client(
            MockClient(
              (_) async => http.Response.bytes(
                _pdf(),
                200,
                headers: {'content-type': 'application/pdf'},
              ),
            ),
          );
          final bad = _client(
            MockClient((_) async => _json(ApiErrorCode.invalidPin, 401)),
          );
          final html = _client(
            MockClient(
              (_) async => http.Response(
                'SECRET-BODY',
                200,
                headers: {'content-type': 'text/html'},
              ),
            ),
          );
          await _post(ok);
          await _post(bad);
          await _post(html);
        },
        zoneSpecification: ZoneSpecification(
          print: (self, parent, zone, line) => printed.add(line),
        ),
      );
      expect(printed.join('\n'), isNot(contains('123456')));
      expect(printed.join('\n'), isNot(contains('SECRET-BODY')));
      expect(printed.join('\n'), isNot(contains('%PDF')));
    });
  });
}
