import 'dart:convert';
import 'dart:typed_data';

import 'package:arsita_mobile/data/repositories/profile/remote_profile_repository.dart';
import 'package:arsita_mobile/data/services/api/models/profile_dto.dart';
import 'package:arsita_mobile/data/repositories/pin/remote_pin_repository.dart';
import 'package:arsita_mobile/data/services/api/api_client.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/data/repositories/profile/profile_repository.dart';
import 'package:arsita_mobile/domain/models/employee_profile.dart';
import 'package:arsita_mobile/domain/models/profile_photo.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../../testing/fixtures/api_fixtures.dart';

ApiException _apiError<T>(Result<T> result) =>
    (result as Error<T>).error as ApiException;

void main() {
  group('RemoteProfileRepository', () {
    test('loads /v1/me, caches in memory, and clears on clear()', () async {
      var hits = 0;
      final apiClient = ApiClient(
        baseUri: Uri.parse('https://api.example.test'),
        client: MockClient((_) async {
          hits++;
          return http.Response(jsonEncode(ApiFixtures.me), 200);
        }),
      );
      final repo = RemoteProfileRepository(apiClient: apiClient);

      final first = await repo.loadProfile();
      expect(first, isA<Ok<EmployeeProfile>>());
      expect(repo.profile?.name, 'Budi Santoso');
      expect(hits, 1);

      await repo.loadProfile();
      expect(hits, 1);

      repo.clear();
      expect(repo.profile, isNull);

      await repo.loadProfile();
      expect(hits, 2);
    });
  });

  group('MeResponseDto (full profile)', () {
    test('reads every field of GET /v1/me', () {
      final profile = MeResponseDto.fromJson(ApiFixtures.meFull).profile;
      expect(profile.name, 'Budi Santoso, S.Kom');
      expect(profile.realName, 'Budi Santoso');
      expect(profile.birthDate, DateTime(1990, 1, 31));
      expect(profile.gender, 'L');
      expect(profile.nik, '3201000000000001');
      expect(profile.employmentStatus, 'BLU');
      expect(profile.divisionId, 12);
      expect(profile.employeeTypeId, 1);
      expect(profile.employeeTypeName, 'Dokter');
      expect(profile.sipRequired, isTrue);
      expect(profile.sipNumber, 'SIP-0001');
      expect(profile.sipValidUntil, DateTime(2027, 6, 30));
      expect(profile.options.divisions.map((c) => c.name), [
        'Instalasi Gawat Darurat',
        'Instalasi Farmasi',
      ]);
      expect(profile.options.employmentStatuses, ['PNS', 'BLU']);
    });

    test('accepts a profile where everything optional is null', () {
      final profile = MeResponseDto.fromJson(ApiFixtures.meSparse).profile;
      expect(profile.name, '');
      expect(profile.nip, '');
      expect(profile.divisionId, isNull);
      expect(profile.divisionName, isNull);
      expect(profile.birthDate, isNull);
      expect(profile.sipRequired, isFalse);
      expect(profile.options.employeeTypes, isEmpty);
    });

    test('still reads the old short answer without options', () {
      final profile = MeResponseDto.fromJson(ApiFixtures.me).profile;
      expect(profile.name, 'Budi Santoso');
      expect(profile.options.divisions, isEmpty);
    });

    test('a date that is not YYYY-MM-DD is an unreadable answer', () {
      final bad = Map<String, dynamic>.from(ApiFixtures.meFull)
        ..['birth_date'] = '31/01/1990';
      expect(() => MeResponseDto.fromJson(bad), throwsFormatException);
    });
  });

  group('RemoteProfileRepository writes', () {
    late List<http.BaseRequest> seen;
    late List<List<int>> bodies;

    ApiClient clientFor(Future<http.Response> Function(http.Request r) answer) {
      seen = [];
      bodies = [];
      return ApiClient(
        baseUri: Uri.parse('https://api.example.test'),
        tokenProvider: () => 'tok',
        deviceIdProvider: () => 'DEV',
        client: MockClient((request) async {
          seen.add(request);
          bodies.add(request.bodyBytes);
          return answer(request);
        }),
      );
    }

    test('updateProfile sends only the changed fields with PATCH', () async {
      final repo = RemoteProfileRepository(
        apiClient: clientFor(
          (_) async => http.Response(jsonEncode(ApiFixtures.meFull), 200),
        ),
      );
      final result = await repo.updateProfile({
        ProfileFields.phone: '0812',
        ProfileFields.nik: null,
      });
      expect(result, isA<Ok<EmployeeProfile>>());
      expect(seen.single.method, 'PATCH');
      expect(seen.single.url.path, '/v1/me');
      expect(seen.single.headers['Authorization'], 'Bearer tok');
      expect(jsonDecode(utf8.decode(bodies.single)), {
        'phone': '0812',
        'nik': null,
      });
      expect(repo.profile?.realName, 'Budi Santoso');
    });

    test(
      'a refused write keeps the old profile and passes the code on',
      () async {
        final repo = RemoteProfileRepository(
          apiClient: clientFor(
            (_) async => http.Response(
              jsonEncode({
                'code': 'READ_ONLY',
                'message': 'x',
                'retry_after_seconds': null,
              }),
              503,
            ),
          ),
        );
        final result = await repo.updateProfile({ProfileFields.phone: '1'});
        expect(_apiError<EmployeeProfile>(result).code, ApiErrorCode.readOnly);
        expect(repo.profile, isNull);
      },
    );

    test('a validation error keeps its field name', () async {
      final repo = RemoteProfileRepository(
        apiClient: clientFor(
          (_) async => http.Response(
            jsonEncode({
              'code': 'VALIDATION_ERROR',
              'field': 'nik',
              'message': 'NIK harus 16 digit',
              'retry_after_seconds': null,
            }),
            400,
          ),
        ),
      );
      final result = await repo.updateProfile({ProfileFields.nik: '1'});
      final error = _apiError<EmployeeProfile>(result);
      expect(error.code, ApiErrorCode.validationError);
      expect(error.field, 'nik');
    });

    test('loadPhoto reads the photo state', () async {
      final repo = RemoteProfileRepository(
        apiClient: clientFor(
          (_) async => http.Response(jsonEncode(ApiFixtures.photoNone), 200),
        ),
      );
      final photo = (await repo.loadPhoto() as Ok<ProfilePhoto>).value;
      expect(photo.hasPhoto, isFalse);
      expect(photo.defaultPhoto, 'icon_cowo.png');
      expect(seen.single.url.path, '/v1/profile/photo');
    });

    test('uploadPhoto sends one multipart part named photo', () async {
      final repo = RemoteProfileRepository(
        apiClient: clientFor(
          (_) async =>
              http.Response(jsonEncode(ApiFixtures.photoUploaded), 200),
        ),
      );
      final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);
      final photo = (await repo.uploadPhoto(jpeg) as Ok<ProfilePhoto>).value;
      expect(photo.hasPhoto, isTrue);
      expect(photo.message, 'Foto profil berhasil diperbarui.');
      expect(seen.single.method, 'POST');
      expect(
        seen.single.headers['content-type'],
        startsWith('multipart/form-data'),
      );
      expect(seen.single.headers['Authorization'], 'Bearer tok');
      final text = latin1.decode(bodies.single);
      expect(text, contains('name="photo"'));
      expect(text, contains('filename="profile.jpg"'));
    });

    test('deletePhoto uses DELETE', () async {
      final repo = RemoteProfileRepository(
        apiClient: clientFor(
          (_) async => http.Response(jsonEncode(ApiFixtures.photoNone), 200),
        ),
      );
      await repo.deletePhoto();
      expect(seen.single.method, 'DELETE');
      expect(seen.single.url.path, '/v1/profile/photo');
    });

    test(
      'fetchPhotoBytes returns the raw body, 404 is PHOTO_NOT_FOUND',
      () async {
        var found = true;
        final repo = RemoteProfileRepository(
          apiClient: clientFor((_) async {
            if (found) {
              return http.Response.bytes([0xFF, 0xD8, 9], 200);
            }
            return http.Response(
              jsonEncode({
                'code': 'PHOTO_NOT_FOUND',
                'message': 'Foto profil belum ada',
                'retry_after_seconds': null,
              }),
              404,
            );
          }),
        );
        final ok = await repo.fetchPhotoBytes();
        expect((ok as Ok<Uint8List>).value, [0xFF, 0xD8, 9]);
        expect(seen.single.url.path, '/v1/profile/photo/file');
        found = false;
        final missing = await repo.fetchPhotoBytes();
        expect(_apiError<Uint8List>(missing).code, ApiErrorCode.photoNotFound);
      },
    );

    test('a dropped connection is offline for a photo upload', () async {
      final repo = RemoteProfileRepository(
        apiClient: clientFor((_) async => throw http.ClientException('down')),
      );
      final result = await repo.uploadPhoto(Uint8List(3));
      expect(_apiError<ProfilePhoto>(result).code, ApiErrorCode.offline);
    });
  });

  group('RemotePinRepository', () {
    test('posts old_pin and new_pin and reads the answer', () async {
      late http.Request seen;
      final repo = RemotePinRepository(
        apiClient: ApiClient(
          baseUri: Uri.parse('https://api.example.test'),
          client: MockClient((request) async {
            seen = request;
            return http.Response(jsonEncode(ApiFixtures.pinChanged), 200);
          }),
        ),
      );
      final result = await repo.changePin(oldPin: '111111', newPin: '222222');
      final value = (result as Ok<PinChangeResult>).value;
      expect(value.message, 'PIN berhasil diperbarui');
      expect(value.revokedOtherSessions, 2);
      expect(seen.method, 'POST');
      expect(seen.url.path, '/v1/pin/change');
      expect(jsonDecode(seen.body), {'old_pin': '111111', 'new_pin': '222222'});
    });

    test(
      'a wrong old PIN is OLD_PIN_MISMATCH and does not end the session',
      () async {
        var lost = false;
        final repo = RemotePinRepository(
          apiClient: ApiClient(
            baseUri: Uri.parse('https://api.example.test'),
            onSessionLost: (_) => lost = true,
            client: MockClient(
              (_) async => http.Response(
                jsonEncode({
                  'code': 'OLD_PIN_MISMATCH',
                  'message': 'PIN lama tidak sesuai',
                  'retry_after_seconds': null,
                }),
                403,
              ),
            ),
          ),
        );
        final result = await repo.changePin(oldPin: '1', newPin: '2');
        expect(
          _apiError<PinChangeResult>(result).code,
          ApiErrorCode.oldPinMismatch,
        );
        expect(lost, isFalse);
      },
    );
  });
}
