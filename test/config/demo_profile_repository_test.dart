import 'dart:typed_data';

import 'package:arsita_mobile/config/demo_pin_repository.dart';
import 'package:arsita_mobile/config/demo_profile_repository.dart';
import 'package:arsita_mobile/data/repositories/profile/profile_repository.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/employee_profile.dart';
import 'package:arsita_mobile/domain/models/profile_photo.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DemoProfileRepository', () {
    test('loads a profile that has the dropdown lists', () async {
      final repo = DemoProfileRepository();
      final profile = (await repo.loadProfile() as Ok<EmployeeProfile>).value;
      expect(profile.options.divisions, isNotEmpty);
      expect(profile.options.employmentStatuses, contains('PNS'));
    });

    test('updateProfile changes only what was sent', () async {
      final repo = DemoProfileRepository();
      await repo.loadProfile();
      final before = repo.profile!;
      final result = await repo.updateProfile({
        ProfileFields.phone: ' 0812 ',
        ProfileFields.birthDate: '1991-02-03',
        ProfileFields.divisionId: 2,
      });
      final after = (result as Ok<EmployeeProfile>).value;
      expect(after.phone, '0812');
      expect(after.birthDate, DateTime(1991, 2, 3));
      expect(after.divisionName, 'Instalasi Gawat Darurat');
      expect(after.name, before.name);
      expect(repo.profile, same(after));
    });

    test('an empty value empties an optional field', () async {
      final repo = DemoProfileRepository();
      await repo.updateProfile({ProfileFields.email: 'a@example.test'});
      expect(repo.profile!.email, 'a@example.test');
      await repo.updateProfile({ProfileFields.email: ''});
      expect(repo.profile!.email, isNull);
    });

    test('an empty name is a VALIDATION_ERROR', () async {
      final repo = DemoProfileRepository();
      final result = await repo.updateProfile({ProfileFields.name: ' '});
      final error = (result as Error<EmployeeProfile>).error as ApiException;
      expect(error.code, ApiErrorCode.validationError);
    });

    test('a photo can be uploaded, read back and deleted', () async {
      final repo = DemoProfileRepository();
      final missing = await repo.fetchPhotoBytes();
      expect(
        ((missing as Error<Uint8List>).error as ApiException).code,
        ApiErrorCode.photoNotFound,
      );
      final up =
          (await repo.uploadPhoto(Uint8List.fromList([1, 2]))
                  as Ok<ProfilePhoto>)
              .value;
      expect(up.hasPhoto, isTrue);
      expect((await repo.fetchPhotoBytes() as Ok<Uint8List>).value, [1, 2]);
      final gone = (await repo.deletePhoto() as Ok<ProfilePhoto>).value;
      expect(gone.hasPhoto, isFalse);
    });

    test('clear forgets the profile and the photo', () async {
      final repo = DemoProfileRepository();
      await repo.loadProfile();
      await repo.uploadPhoto(Uint8List(1));
      repo.clear();
      expect(repo.profile, isNull);
      expect(
        (await repo.loadPhoto() as Ok<ProfilePhoto>).value.hasPhoto,
        isFalse,
      );
    });
  });

  test('DemoPinRepository succeeds and keeps nothing', () async {
    final result = await DemoPinRepository().changePin(
      oldPin: '111111',
      newPin: '222222',
    );
    expect((result as Ok<PinChangeResult>).value.revokedOtherSessions, 0);
  });
}
