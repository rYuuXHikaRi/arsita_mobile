import 'dart:typed_data';

import '../data/repositories/profile/profile_repository.dart';
import '../data/services/api/api_exception.dart';
import '../domain/models/employee_profile.dart';
import '../domain/models/profile_photo.dart';
import '../utils/result.dart';

/// In-memory [ProfileRepository] for demo mode (`main_development.dart`).
///
/// DEMO DATA ONLY. Every name, number and list below is made up so the screens
/// can be seen without a server. It is never used with the real API, and the
/// repository is public: nothing here is a real person.
class DemoProfileRepository extends ProfileRepository {
  /// Statuses are the ones the server accepts (README §Ubah profil).
  static const ProfileOptions _demoOptions = ProfileOptions(
    divisions: [
      ProfileChoice(id: 1, name: 'Instalasi Rawat Jalan'),
      ProfileChoice(id: 2, name: 'Instalasi Gawat Darurat'),
      ProfileChoice(id: 3, name: 'Instalasi Farmasi'),
    ],
    employeeTypes: [
      ProfileChoice(id: 1, name: 'Dokter (contoh)'),
      ProfileChoice(id: 3, name: 'Perawat (contoh)'),
    ],
    employmentStatuses: [
      'PNS',
      'CPNS',
      'PPPK',
      'BLU',
      'THL',
      'MOU',
      'OUTSOURCING',
      'MAGANG',
    ],
  );

  static const EmployeeProfile _demoProfile = EmployeeProfile(
    id: 1001,
    name: 'Pegawai Simulasi',
    nip: 'SIM-1001',
    active: true,
    divisionId: 1,
    divisionName: 'Instalasi Rawat Jalan',
    deviceBound: true,
    boundDeviceId: 'DEMO-DEVICE-001',
    options: _demoOptions,
  );

  EmployeeProfile? _profile;
  @override
  EmployeeProfile? get profile => _profile;

  @override
  bool get isLoading => false;

  Uint8List? _photo;

  @override
  Future<Result<EmployeeProfile>> loadProfile({
    bool forceRefresh = false,
  }) async {
    _profile ??= _demoProfile;
    notifyListeners();
    return Result.ok(_profile!);
  }

  @override
  Future<Result<EmployeeProfile>> updateProfile(
    Map<String, Object?> changes,
  ) async {
    final current = _profile ?? _demoProfile;
    String? text(String key, String? old) {
      if (!changes.containsKey(key)) return old;
      final value = changes[key];
      final trimmed = value is String ? value.trim() : null;
      return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    }

    final name = text(ProfileFields.name, current.name);
    if (name == null) {
      return const Result.error(
        ApiException(
          code: ApiErrorCode.validationError,
          message: 'Nama wajib diisi',
          httpStatus: 400,
        ),
      );
    }
    final divisionId = changes.containsKey(ProfileFields.divisionId)
        ? changes[ProfileFields.divisionId] as int?
        : current.divisionId;
    final typeId = changes.containsKey(ProfileFields.employeeTypeId)
        ? changes[ProfileFields.employeeTypeId] as int?
        : current.employeeTypeId;
    String? nameIn(List<ProfileChoice> list, int? id) {
      for (final choice in list) {
        if (choice.id == id) return choice.name;
      }
      return null;
    }

    final birth = changes.containsKey(ProfileFields.birthDate)
        ? _parseDate(changes[ProfileFields.birthDate])
        : current.birthDate;
    final sipUntil = changes.containsKey(ProfileFields.sipValidUntil)
        ? _parseDate(changes[ProfileFields.sipValidUntil])
        : current.sipValidUntil;

    _profile = EmployeeProfile(
      id: current.id,
      name: name,
      nip: text(ProfileFields.nip, current.nip) ?? '',
      active: current.active,
      divisionId: divisionId,
      divisionName: nameIn(_demoOptions.divisions, divisionId),
      deviceBound: current.deviceBound,
      boundDeviceId: current.boundDeviceId,
      realName: text(ProfileFields.realName, current.realName),
      email: text(ProfileFields.email, current.email),
      phone: text(ProfileFields.phone, current.phone),
      birthDate: birth,
      gender: text(ProfileFields.gender, current.gender),
      position: text(ProfileFields.position, current.position),
      nik: text(ProfileFields.nik, current.nik),
      employmentStatus: text(
        ProfileFields.employmentStatus,
        current.employmentStatus,
      ),
      employeeTypeId: typeId,
      employeeTypeName: nameIn(_demoOptions.employeeTypes, typeId),
      sipRequired: const {
        1,
        2,
        8,
        9,
        10,
        11,
        12,
        13,
        14,
        15,
        16,
        17,
      }.contains(typeId),
      sipNumber: text(ProfileFields.sipNumber, current.sipNumber),
      sipValidUntil: sipUntil,
      options: _demoOptions,
    );
    notifyListeners();
    return Result.ok(_profile!);
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;
    final parts = value.split('-');
    if (parts.length != 3) return null;
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  ProfilePhoto _state({String? message}) => ProfilePhoto(
    hasPhoto: _photo != null,
    defaultPhoto: (_profile ?? _demoProfile).gender == 'P'
        ? 'icon_cewe.png'
        : 'icon_cowo.png',
    userPhoto: _photo == null ? null : 'demo.jpg',
    message: message,
  );

  @override
  Future<Result<ProfilePhoto>> loadPhoto() async => Result.ok(_state());

  @override
  Future<Result<Uint8List>> fetchPhotoBytes() async {
    final photo = _photo;
    if (photo == null) {
      return const Result.error(
        ApiException(
          code: ApiErrorCode.photoNotFound,
          message: 'Foto profil belum ada',
          httpStatus: 404,
        ),
      );
    }
    return Result.ok(photo);
  }

  @override
  Future<Result<ProfilePhoto>> uploadPhoto(Uint8List jpeg) async {
    _photo = jpeg;
    notifyListeners();
    return Result.ok(_state(message: 'Foto profil berhasil diperbarui.'));
  }

  @override
  Future<Result<ProfilePhoto>> deletePhoto() async {
    _photo = null;
    notifyListeners();
    return Result.ok(
      _state(message: 'Foto profil dihapus. Foto default sudah dipakai.'),
    );
  }

  @override
  void clear() {
    if (_profile == null) return;
    _profile = null;
    _photo = null;
    notifyListeners();
  }
}
