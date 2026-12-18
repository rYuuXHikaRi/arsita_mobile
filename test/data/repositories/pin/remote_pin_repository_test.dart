import 'dart:convert';

import 'package:arsita_mobile/data/repositories/pin/remote_pin_repository.dart';
import 'package:arsita_mobile/data/services/api/api_client.dart';
import 'package:arsita_mobile/domain/models/pin_policy.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

RemotePinRepository _repo(
  Future<http.Response> Function(http.Request) handler,
) => RemotePinRepository(
  apiClient: ApiClient(
    baseUri: Uri.parse('https://api.example.test'),
    client: MockClient(handler),
  ),
);

void main() {
  group('RemotePinRepository.policy', () {
    test('reads GET /v1/config without logging in', () async {
      late http.Request seen;
      final repo = _repo((request) async {
        seen = request;
        return http.Response(
          jsonEncode({'pin_min_length': 6, 'pin_max_length': 8}),
          200,
        );
      });

      final result = await repo.policy();

      expect(seen.method, 'GET');
      expect(seen.url.path, '/v1/config');
      expect(seen.headers.containsKey('Authorization'), isFalse);
      expect(
        (result as Ok<PinPolicy>).value,
        const PinPolicy(minLength: 6, maxLength: 8),
      );
    });

    test('an absurd answer becomes the 6 to 6 fallback', () async {
      final repo = _repo(
        (_) async => http.Response(
          jsonEncode({'pin_min_length': 2, 'pin_max_length': 99}),
          200,
        ),
      );

      final result = await repo.policy();
      expect((result as Ok<PinPolicy>).value, PinPolicy.fallback);
    });

    test('returns the error on 404 so the caller can fall back', () async {
      final repo = _repo(
        (_) async => http.Response(
          jsonEncode({'code': 'NOT_FOUND', 'message': 'Tidak ditemukan'}),
          404,
        ),
      );

      expect(await repo.policy(), isA<Error<PinPolicy>>());
    });
  });
}
