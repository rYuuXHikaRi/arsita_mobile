import 'package:flutter/foundation.dart';

import '../../../domain/models/employee_profile.dart';
import '../../../domain/models/profile_photo.dart';
import '../../../utils/result.dart';

/// Source of truth for the signed-in employee profile (`/v1/me`) and photo.
abstract class ProfileRepository extends ChangeNotifier {
  EmployeeProfile? get profile;
  bool get isLoading;

  Future<Result<EmployeeProfile>> loadProfile({bool forceRefresh = false});

  /// `PATCH /v1/me`. [changes] holds only the fields to change, keyed by the
  /// API field names (`ProfileFields`); a `null` or `''` value empties an
  /// optional field. On success [profile] is the profile the server sent back.
  ///
  /// Needs `ENABLE_WRITES` on the server; without it the error is `READ_ONLY`.
  Future<Result<EmployeeProfile>> updateProfile(Map<String, Object?> changes);

  /// `GET /v1/profile/photo`: whether a photo exists. Does not download it.
  Future<Result<ProfilePhoto>> loadPhoto();

  /// `GET /v1/profile/photo/file`: the JPEG bytes. Call only when
  /// [ProfilePhoto.hasPhoto] is true.
  Future<Result<Uint8List>> fetchPhotoBytes();

  /// `POST /v1/profile/photo`: [jpeg] must be a JPEG of at most 200 KB.
  Future<Result<ProfilePhoto>> uploadPhoto(Uint8List jpeg);

  /// `DELETE /v1/profile/photo`.
  Future<Result<ProfilePhoto>> deletePhoto();

  void clear();
}

/// API field names accepted by `PATCH /v1/me` (README §Ubah profil).
abstract final class ProfileFields {
  static const String name = 'name';
  static const String realName = 'real_name';
  static const String email = 'email';
  static const String phone = 'phone';
  static const String position = 'position';
  static const String nip = 'nip';
  static const String nik = 'nik';
  static const String birthDate = 'birth_date';
  static const String gender = 'gender';
  static const String employmentStatus = 'employment_status';
  static const String divisionId = 'division_id';
  static const String employeeTypeId = 'employee_type_id';
  static const String sipNumber = 'sip_number';
  static const String sipValidUntil = 'sip_valid_until';
}
