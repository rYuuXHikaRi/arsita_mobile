import 'dart:typed_data';

import 'package:arsita_mobile/data/repositories/profile/profile_repository.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/employee_profile.dart';
import 'package:arsita_mobile/domain/models/profile_photo.dart';
import 'package:arsita_mobile/ui/account/account_strings.dart';
import 'package:arsita_mobile/ui/account/view_models/edit_profile_viewmodel.dart';
import 'package:arsita_mobile/ui/account/widgets/edit_profile_dialog.dart';
import 'package:arsita_mobile/ui/core/strings/error_messages.dart';
import 'package:arsita_mobile/ui/core/themes/app_theme.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_profile_repository.dart';

const _fullOptions = ProfileOptions(
  divisions: [
    ProfileChoice(id: 10, name: 'IGD'),
    ProfileChoice(id: 12, name: 'Rawat Jalan'),
  ],
  employeeTypes: [],
  employmentStatuses: ['PNS', 'BLU'],
);

const _employee = EmployeeProfile(
  id: 1,
  name: 'Budi Santoso, S.Kom',
  realName: 'Budi Santoso',
  nip: '19900101',
  nik: '3201000000000001',
  email: 'budi@example.test',
  phone: '08123456789',
  position: 'Staf IT',
  gender: 'L',
  employmentStatus: 'BLU',
  active: true,
  divisionId: 10,
  divisionName: 'IGD',
  deviceBound: true,
);

EmployeeProfile _profileWith({
  ProfileOptions options = _fullOptions,
  bool sipRequired = false,
  int? employeeTypeId,
  String? employeeTypeName,
  String? gender = 'L',
}) {
  return EmployeeProfile(
    id: _employee.id,
    name: _employee.name,
    realName: _employee.realName,
    nip: _employee.nip,
    nik: _employee.nik,
    email: _employee.email,
    phone: _employee.phone,
    position: _employee.position,
    gender: gender,
    employmentStatus: _employee.employmentStatus,
    active: true,
    divisionId: _employee.divisionId,
    divisionName: _employee.divisionName,
    employeeTypeId: employeeTypeId,
    employeeTypeName: employeeTypeName,
    sipRequired: sipRequired,
    sipNumber: sipRequired ? 'SIP-123' : null,
    deviceBound: true,
    options: options,
  );
}

Future<EditProfileViewModel> _pumpEditProfile(
  WidgetTester tester, {
  required FakeProfileRepository profileRepo,
  bool useFakeRepositories = false,
  PhotoBytesPicker? photoPicker,
  bool? forcedDemoSipSuccess,
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final vm = EditProfileViewModel(
    profileRepository: profileRepo,
    useFakeRepositories: useFakeRepositories,
    photoPicker: photoPicker,
    versionLoader: () async => '1.2.3+4',
    forcedDemoSipSuccess: forcedDemoSipSuccess,
  );

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(body: EditProfileDialog(viewModel: vm)),
    ),
  );
  await tester.pumpAndSettle();
  return vm;
}

void main() {
  group('EditProfileDialog Data Diri tab', () {
    testWidgets(
      'populates GET /v1/me fields, handles empty employee_types, and shows app version',
      (tester) async {
        final repo = FakeProfileRepository()
          ..nextResult = Result.ok(_profileWith());
        await _pumpEditProfile(tester, profileRepo: repo);

        expect(find.text('Budi Santoso, S.Kom'), findsOneWidget);
        expect(find.text('3201000000000001'), findsOneWidget);
        expect(
          find.text(AccountStrings.employeeTypeUnavailableHint),
          findsOneWidget,
        );
        expect(find.text(AccountStrings.appVersion('1.2.3+4')), findsOneWidget);
        expect(find.text(AccountStrings.sectionSip), findsNothing);
      },
    );

    testWidgets(
      'sends only changed fields and handles READ_ONLY without wiping form',
      (tester) async {
        final repo = FakeProfileRepository()
          ..nextResult = Result.ok(_profileWith())
          ..nextUpdateResult = const Result.error(
            ApiException(
              code: ApiErrorCode.readOnly,
              message: 'read only',
              httpStatus: 503,
            ),
          );
        final vm = await _pumpEditProfile(tester, profileRepo: repo);

        vm.phoneController.text = '0899999999';
        await tester.tap(find.text(AccountStrings.saveData));
        await tester.pumpAndSettle();

        expect(repo.updateCalls, hasLength(1));
        expect(repo.updateCalls.single, {ProfileFields.phone: '0899999999'});
        expect(
          find.text(ErrorMessages.forCode(ApiErrorCode.readOnly)),
          findsWidgets,
        );
        expect(vm.phoneController.text, '0899999999');
      },
    );

    testWidgets('validates NIK 16 non-zero digits before sending PATCH', (
      tester,
    ) async {
      final repo = FakeProfileRepository()
        ..nextResult = Result.ok(_profileWith());
      final vm = await _pumpEditProfile(tester, profileRepo: repo);

      vm.nikController.text = '0000000000000000';
      await tester.tap(find.text(AccountStrings.saveData));
      await tester.pumpAndSettle();

      expect(repo.updateCalls, isEmpty);
      expect(vm.errorFor(ProfileFields.nik), AccountStrings.nikInvalidError);
    });

    testWidgets(
      'SIP section shows only when sipRequired; doctor SIP obeys D4',
      (tester) async {
        final doctor = _profileWith(
          options: const ProfileOptions(
            divisions: [ProfileChoice(id: 10, name: 'IGD')],
            employeeTypes: [ProfileChoice(id: 1, name: 'Dokter')],
            employmentStatuses: ['PNS'],
          ),
          sipRequired: true,
          employeeTypeId: 1,
          employeeTypeName: 'Dokter',
        );
        final repo = FakeProfileRepository()..nextResult = Result.ok(doctor);
        await _pumpEditProfile(
          tester,
          profileRepo: repo,
          useFakeRepositories: false,
        );

        expect(find.text(AccountStrings.sectionSip), findsOneWidget);
        await tester.dragUntilVisible(
          find.text(AccountStrings.saveSipNumber),
          find.byType(SingleChildScrollView),
          const Offset(0, -120),
        );
        await tester.tap(find.text(AccountStrings.saveSipNumber));
        await tester.pumpAndSettle();

        expect(
          find.text(ErrorMessages.forCode(ApiErrorCode.simrsUnavailable)),
          findsWidgets,
        );
      },
    );
  });

  group('EditProfileDialog Foto Profil tab', () {
    testWidgets(
      'hides Simpan Data, shows gender icon, stages/uploads/deletes JPEG',
      (tester) async {
        final validJpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);
        final repo = FakeProfileRepository()
          ..nextResult = Result.ok(_profileWith(gender: 'P'))
          ..nextPhotoResult = const Result.ok(
            ProfilePhoto(hasPhoto: false, defaultPhoto: 'icon_cewe.png'),
          );
        final vm = await _pumpEditProfile(
          tester,
          profileRepo: repo,
          photoPicker: () async => validJpeg,
        );

        await tester.tap(find.text(AccountStrings.tabFotoProfil));
        await tester.pumpAndSettle();

        expect(find.text(AccountStrings.saveData), findsNothing);
        expect(find.byIcon(Icons.face_3), findsOneWidget);

        await tester.tap(find.text(AccountStrings.photoPick));
        await tester.pumpAndSettle();
        expect(vm.hasPhotoDraft, isTrue);
        expect(find.text(AccountStrings.photoSave), findsOneWidget);

        repo.nextPhotoResult = const Result.ok(
          ProfilePhoto(
            hasPhoto: true,
            defaultPhoto: 'icon_cewe.png',
            userPhoto: 'abc.jpg',
            message: 'Foto profil berhasil diperbarui.',
          ),
        );
        await tester.tap(find.text(AccountStrings.photoSave));
        await tester.pumpAndSettle();
        expect(repo.uploadedPhotos, [validJpeg]);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        expect(find.text(AccountStrings.photoRemove), findsOneWidget);
        await tester.tap(find.text(AccountStrings.photoRemove));
        await tester.pumpAndSettle();
        expect(repo.deletePhotoCalls, 1);
      },
    );

    testWidgets('fits 320x568 at text scale 1.3 without overflow', (
      tester,
    ) async {
      final repo = FakeProfileRepository()
        ..nextResult = Result.ok(_profileWith());
      await _pumpEditProfile(
        tester,
        profileRepo: repo,
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
