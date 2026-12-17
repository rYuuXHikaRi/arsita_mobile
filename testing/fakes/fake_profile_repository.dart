import 'dart:typed_data';

import 'package:arsita_mobile/data/repositories/profile/profile_repository.dart';
import 'package:arsita_mobile/domain/models/employee_profile.dart';
import 'package:arsita_mobile/domain/models/profile_photo.dart';
import 'package:arsita_mobile/utils/result.dart';

/// Configurable fake [ProfileRepository] for tests.
class FakeProfileRepository extends ProfileRepository {
  FakeProfileRepository({EmployeeProfile? initialProfile})
    : _profile = initialProfile;

  EmployeeProfile? _profile;
  @override
  EmployeeProfile? get profile => _profile;

  @override
  bool isLoading = false;

  Result<EmployeeProfile>? nextResult;
  int loadCalls = 0;

  /// Answer of the next [updateProfile]; `null` means "ok, apply nothing".
  Result<EmployeeProfile>? nextUpdateResult;
  final List<Map<String, Object?>> updateCalls = [];

  Result<ProfilePhoto> nextPhotoResult = const Result.ok(
    ProfilePhoto(hasPhoto: false, defaultPhoto: 'icon_cowo.png'),
  );
  Result<Uint8List> nextPhotoBytesResult = Result.ok(Uint8List(0));
  final List<Uint8List> uploadedPhotos = [];
  int deletePhotoCalls = 0;

  @override
  Future<Result<EmployeeProfile>> loadProfile({
    bool forceRefresh = false,
  }) async {
    loadCalls++;
    if (_profile != null && !forceRefresh && nextResult == null) {
      return Result.ok(_profile!);
    }
    final res =
        nextResult ??
        const Result.ok(
          EmployeeProfile(
            id: 1,
            name: 'Pegawai Uji',
            nip: '19900101',
            active: true,
            divisionId: 10,
            divisionName: 'IGD',
            deviceBound: true,
            boundDeviceId: 'FAKE-DEVICE-001',
          ),
        );
    if (res is Ok<EmployeeProfile>) {
      _profile = res.value;
    }
    notifyListeners();
    return res;
  }

  @override
  Future<Result<EmployeeProfile>> updateProfile(
    Map<String, Object?> changes,
  ) async {
    updateCalls.add(Map.of(changes));
    final res = nextUpdateResult ?? Result.ok(_profile!);
    if (res is Ok<EmployeeProfile>) {
      _profile = res.value;
      notifyListeners();
    }
    return res;
  }

  @override
  Future<Result<ProfilePhoto>> loadPhoto() async => nextPhotoResult;

  @override
  Future<Result<Uint8List>> fetchPhotoBytes() async => nextPhotoBytesResult;

  @override
  Future<Result<ProfilePhoto>> uploadPhoto(Uint8List jpeg) async {
    uploadedPhotos.add(jpeg);
    return nextPhotoResult;
  }

  @override
  Future<Result<ProfilePhoto>> deletePhoto() async {
    deletePhotoCalls++;
    return nextPhotoResult;
  }

  @override
  void clear() {
    _profile = null;
    notifyListeners();
  }
}
