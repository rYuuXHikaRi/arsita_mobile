import 'package:arsita_mobile/domain/models/employee_profile.dart';
import 'package:arsita_mobile/ui/account/account_strings.dart';
import 'package:arsita_mobile/ui/account/view_models/edit_profile_viewmodel.dart';
import 'package:arsita_mobile/ui/account/widgets/profile_photo_picker.dart';
import 'package:arsita_mobile/ui/core/strings/app_strings.dart';
import 'package:arsita_mobile/ui/core/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import '../../../testing/fakes/fake_profile_repository.dart';

void main() {
  group('pickProfilePhotoBytes (image_picker 1.2.1 hook)', () {
    testWidgets(
      'camera option passes selfie + 512px/JPEG compression options',
      (tester) async {
        ImageSource? capturedSource;
        double? capturedMaxWidth;
        double? capturedMaxHeight;
        int? capturedQuality;
        CameraDevice? capturedDevice;
        bool? capturedMetadata;

        final expectedBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1]);
        Uint8List? result;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    result = await pickProfilePhotoBytes(
                      context,
                      pickImageFile:
                          ({
                            required ImageSource source,
                            double? maxWidth,
                            double? maxHeight,
                            int? imageQuality,
                            CameraDevice preferredCameraDevice =
                                CameraDevice.rear,
                            bool requestFullMetadata = true,
                          }) async {
                            capturedSource = source;
                            capturedMaxWidth = maxWidth;
                            capturedMaxHeight = maxHeight;
                            capturedQuality = imageQuality;
                            capturedDevice = preferredCameraDevice;
                            capturedMetadata = requestFullMetadata;
                            return XFile.fromData(
                              expectedBytes,
                              name: 'selfie.jpg',
                            );
                          },
                    );
                  },
                  child: const Text('PICK'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('PICK'));
        await tester.pumpAndSettle();

        expect(find.text(AccountStrings.photoSourceTitle), findsOneWidget);
        await tester.tap(find.text(AccountStrings.photoSourceCamera));
        await tester.pumpAndSettle();

        expect(capturedSource, ImageSource.camera);
        expect(capturedMaxWidth, 512);
        expect(capturedMaxHeight, 512);
        expect(capturedQuality, 78);
        expect(capturedDevice, CameraDevice.front);
        expect(capturedMetadata, isFalse);
        expect(result, expectedBytes);
      },
    );

    testWidgets('gallery option picks from ImageSource.gallery', (
      tester,
    ) async {
      ImageSource? capturedSource;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  pickProfilePhotoBytes(
                    context,
                    pickImageFile:
                        ({
                          required ImageSource source,
                          double? maxWidth,
                          double? maxHeight,
                          int? imageQuality,
                          CameraDevice preferredCameraDevice =
                              CameraDevice.rear,
                          bool requestFullMetadata = true,
                        }) async {
                          capturedSource = source;
                          return null;
                        },
                  );
                },
                child: const Text('PICK'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('PICK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AccountStrings.photoSourceGallery));
      await tester.pumpAndSettle();

      expect(capturedSource, ImageSource.gallery);
    });

    testWidgets('Batal returns null without invoking picker', (tester) async {
      var called = false;
      Uint8List? result = Uint8List(1);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  result = await pickProfilePhotoBytes(
                    context,
                    pickImageFile:
                        ({
                          required ImageSource source,
                          double? maxWidth,
                          double? maxHeight,
                          int? imageQuality,
                          CameraDevice preferredCameraDevice =
                              CameraDevice.rear,
                          bool requestFullMetadata = true,
                        }) async {
                          called = true;
                          return null;
                        },
                  );
                },
                child: const Text('PICK'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('PICK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.cancel));
      await tester.pumpAndSettle();

      expect(called, isFalse);
      expect(result, isNull);
    });
  });

  group('EditProfileViewModel photo validation and error handling', () {
    const profile = EmployeeProfile(
      id: 1,
      name: 'Pegawai Uji',
      nip: '1990',
      active: true,
      divisionId: 1,
      divisionName: 'IGD',
      deviceBound: true,
    );

    test('PlatformException from picker sets photoPickFailed notice', () async {
      final vm = EditProfileViewModel(
        profileRepository: FakeProfileRepository(initialProfile: profile),
        useFakeRepositories: true,
        photoPicker: () async =>
            throw PlatformException(code: 'camera_access_denied'),
      );
      addTearDown(vm.dispose);

      await vm.pickPhoto();
      expect(vm.photoNoticeMessage, AccountStrings.photoPickFailed);
      expect(vm.photoNoticeIsError, isTrue);
      expect(vm.hasPhotoDraft, isFalse);
    });

    test('rejects non-JPEG bytes and JPEGs larger than 200 KB', () async {
      final pngBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3]);
      final vm = EditProfileViewModel(
        profileRepository: FakeProfileRepository(initialProfile: profile),
        useFakeRepositories: true,
        photoPicker: () async => pngBytes,
      );
      addTearDown(vm.dispose);

      await vm.pickPhoto();
      expect(vm.photoNoticeMessage, AccountStrings.photoInvalid);
      expect(vm.photoNoticeIsError, isTrue);

      final bigJpeg = Uint8List(EditProfileViewModel.maxPhotoBytes + 1)
        ..[0] = 0xFF
        ..[1] = 0xD8
        ..[2] = 0xFF;
      vm.stagePhotoDraft(bigJpeg);
      expect(vm.photoNoticeMessage, AccountStrings.photoTooLarge);
      expect(vm.photoNoticeIsError, isTrue);
      expect(vm.hasPhotoDraft, isFalse);
    });
  });
}
