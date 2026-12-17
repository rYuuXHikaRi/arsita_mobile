import 'dart:convert';

import 'package:arsita_mobile/data/repositories/simrs/demo_simrs_repository.dart';
import 'package:arsita_mobile/data/repositories/simrs/remote_simrs_repository.dart';
import 'package:arsita_mobile/data/services/api/api_client.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/data/services/api/models/simrs_dto.dart';
import 'package:arsita_mobile/domain/models/simrs_access.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../../testing/fakes/fake_simrs_repository.dart';

ApiException _apiError<T>(Result<T> result) =>
    (result as Error<T>).error as ApiException;

void main() {
  group('SimrsAccessDto', () {
    test('parses response fields and defaults null strings', () {
      final dto = SimrsAccessDto.fromJson({
        'eligible': true,
        'eligibility_message': 'Siap scan',
        'nama': 'dr. Uji',
        'qr_required': true,
        'login_mode': 'qr',
        'location_required': false,
      });
      expect(dto.info.eligible, isTrue);
      expect(dto.info.eligibilityMessage, 'Siap scan');
      expect(dto.info.employeeName, 'dr. Uji');
      expect(dto.info.qrRequired, isTrue);
      expect(dto.info.loginMode, 'qr');
      expect(dto.info.locationRequired, isFalse);

      final sparse = SimrsAccessDto.fromJson({'eligible': false});
      expect(sparse.info.eligible, isFalse);
      expect(sparse.info.eligibilityMessage, '');
      expect(sparse.info.loginMode, 'qr');
    });
  });

  group('RemoteSimrsRepository', () {
    test(
      'fetchAccessInfo calls GET /v1/simrs/access/me with session headers',
      () async {
        late http.Request seen;
        final repo = RemoteSimrsRepository(
          apiClient: ApiClient(
            baseUri: Uri.parse('https://api.example.test'),
            tokenProvider: () => 'tok',
            deviceIdProvider: () => 'DEV-1',
            client: MockClient((request) async {
              seen = request;
              return http.Response(
                jsonEncode({
                  'eligible': true,
                  'eligibility_message': 'Dokter aktif',
                  'nama': 'dr. Budi',
                  'qr_required': true,
                  'login_mode': 'qr',
                  'location_required': true,
                }),
                200,
              );
            }),
          ),
        );

        final result = await repo.fetchAccessInfo();
        expect(result, isA<Ok<SimrsAccessInfo>>());
        final info = (result as Ok<SimrsAccessInfo>).value;
        expect(info.eligible, isTrue);
        expect(info.employeeName, 'dr. Budi');
        expect(seen.method, 'GET');
        expect(seen.url.path, '/v1/simrs/access/me');
        expect(seen.headers['Authorization'], 'Bearer tok');
        expect(seen.headers['X-Device-Id'], 'DEV-1');
      },
    );

    test('runReservedAction returns 503 SIMRS_UNAVAILABLE', () async {
      final repo = RemoteSimrsRepository(
        apiClient: ApiClient(
          baseUri: Uri.parse('https://api.example.test'),
          client: MockClient((_) async => http.Response('{}', 200)),
        ),
      );
      expect(repo.isDemoMode, isFalse);
      final result = await repo.runReservedAction();
      expect(_apiError(result).code, ApiErrorCode.simrsUnavailable);
      expect(_apiError(result).httpStatus, 503);
    });
  });

  group('DemoSimrsRepository and FakeSimrsRepository', () {
    test('DemoSimrsRepository supports deterministic D4 outcomes', () async {
      final okRepo = DemoSimrsRepository(forcedSuccess: true);
      expect(okRepo.isDemoMode, isTrue);
      expect(await okRepo.fetchAccessInfo(), isA<Ok<SimrsAccessInfo>>());
      expect(await okRepo.runReservedAction(), isA<Ok<String>>());

      final failRepo = DemoSimrsRepository(forcedSuccess: false);
      expect(
        _apiError(await failRepo.runReservedAction()).code,
        ApiErrorCode.simrsUnavailable,
      );
    });

    test('FakeSimrsRepository records calls', () async {
      final fake = FakeSimrsRepository();
      await fake.fetchAccessInfo();
      await fake.runReservedAction();
      expect(fake.fetchCalls, 1);
      expect(fake.actionCalls, 1);
    });
  });
}
