import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/strings/app_strings.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_dialog.dart';
import '../account_strings.dart';

/// Abstraction around `ImagePicker.pickImage` so widget tests can exercise the
/// source chooser and compression parameters without hitting a platform channel.
typedef PickImageFileFn =
    Future<XFile?> Function({
      required ImageSource source,
      double? maxWidth,
      double? maxHeight,
      int? imageQuality,
      CameraDevice preferredCameraDevice,
      bool requestFullMetadata,
    });

Future<XFile?> _defaultPickImageFile({
  required ImageSource source,
  double? maxWidth,
  double? maxHeight,
  int? imageQuality,
  CameraDevice preferredCameraDevice = CameraDevice.rear,
  bool requestFullMetadata = true,
}) {
  return ImagePicker().pickImage(
    source: source,
    maxWidth: maxWidth,
    maxHeight: maxHeight,
    imageQuality: imageQuality,
    preferredCameraDevice: preferredCameraDevice,
    requestFullMetadata: requestFullMetadata,
  );
}

/// Prompts the user to take a selfie or pick a gallery photo (`js/account.js:235-243`),
/// then compresses with `image_picker`'s own options to stay under 200 KB and
/// 4096 px per side (`js/account.js:624-625`, `api-contract.md:36`).
Future<Uint8List?> pickProfilePhotoBytes(
  BuildContext context, {
  PickImageFileFn? pickImageFile,
}) async {
  final source = await showDialog<ImageSource>(
    context: context,
    barrierColor: AppColors.accountScrim,
    builder: (dialogContext) => ArsitaDialog(
      title: AccountStrings.photoSourceTitle,
      style: ArsitaDialogStyle.plain,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ArsitaButton(
            label: AccountStrings.photoSourceCamera,
            icon: const Icon(Icons.camera_alt_outlined),
            variant: ArsitaButtonVariant.primary,
            borderRadius: AppRadii.r12,
            onPressed: () =>
                Navigator.of(dialogContext).pop(ImageSource.camera),
          ),
          const SizedBox(height: AppSpacing.s10),
          ArsitaButton(
            label: AccountStrings.photoSourceGallery,
            icon: const Icon(Icons.photo_library_outlined),
            variant: ArsitaButtonVariant.dismiss,
            borderRadius: AppRadii.r12,
            onPressed: () =>
                Navigator.of(dialogContext).pop(ImageSource.gallery),
          ),
        ],
      ),
      footer: ArsitaButton(
        label: AppStrings.cancel,
        variant: ArsitaButtonVariant.dismissSoft,
        borderRadius: AppRadii.r12,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
    ),
  );
  if (source == null) return null;

  final picker = pickImageFile ?? _defaultPickImageFile;
  final XFile? picked;
  try {
    // web js/account.js:624-625 starts at 512px and quality 0.82/0.72 so the
    // resulting JPEG stays well below the 200 KB / 4096 px API limits.
    picked = await picker(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 78,
      preferredCameraDevice: CameraDevice.front,
      requestFullMetadata: false,
    );
  } on PlatformException {
    rethrow;
  }
  if (picked == null) return null;
  return picked.readAsBytes();
}
