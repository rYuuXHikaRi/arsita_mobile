import 'dart:typed_data';

import '../../../domain/models/employee_profile.dart';
import '../../../domain/models/profile_photo.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/profile_dto.dart';
import 'profile_repository.dart';

/// API-backed [ProfileRepository] with in-memory caching cleared on sign-out.
class RemoteProfileRepository extends ProfileRepository {
  RemoteProfileRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  EmployeeProfile? _profile;
  @override
  EmployeeProfile? get profile => _profile;

  bool _isLoading = false;
  @override
  bool get isLoading => _isLoading;

  @override
  Future<Result<EmployeeProfile>> loadProfile({
    bool forceRefresh = false,
  }) async {
    final cached = _profile;
    if (cached != null && !forceRefresh) {
      return Result.ok(cached);
    }

    _isLoading = true;
    notifyListeners();

    final result = await _apiClient.get(
      '/v1/me',
      fromJson: MeResponseDto.fromJson,
    );

    _isLoading = false;

    switch (result) {
      case Ok<MeResponseDto>(:final value):
        _profile = value.profile;
        notifyListeners();
        return Result.ok(value.profile);
      case Error<MeResponseDto>(:final error):
        notifyListeners();
        return Result.error(error);
    }
  }

  @override
  Future<Result<EmployeeProfile>> updateProfile(
    Map<String, Object?> changes,
  ) async {
    final result = await _apiClient.patch(
      '/v1/me',
      body: changes,
      fromJson: MeResponseDto.fromJson,
    );
    switch (result) {
      case Ok<MeResponseDto>(:final value):
        _profile = value.profile;
        notifyListeners();
        return Result.ok(value.profile);
      case Error<MeResponseDto>(:final error):
        return Result.error(error);
    }
  }

  @override
  Future<Result<ProfilePhoto>> loadPhoto() async {
    final result = await _apiClient.get(
      '/v1/profile/photo',
      fromJson: PhotoResponseDto.fromJson,
    );
    return _photo(result);
  }

  @override
  Future<Result<Uint8List>> fetchPhotoBytes() {
    return _apiClient.getBytes('/v1/profile/photo/file');
  }

  @override
  Future<Result<ProfilePhoto>> uploadPhoto(Uint8List jpeg) async {
    final result = await _apiClient.postFile(
      '/v1/profile/photo',
      field: 'photo',
      bytes: jpeg,
      filename: 'profile.jpg',
      fromJson: PhotoResponseDto.fromJson,
    );
    return _photo(result);
  }

  @override
  Future<Result<ProfilePhoto>> deletePhoto() async {
    final result = await _apiClient.delete(
      '/v1/profile/photo',
      fromJson: PhotoResponseDto.fromJson,
    );
    return _photo(result);
  }

  Result<ProfilePhoto> _photo(Result<PhotoResponseDto> result) {
    return switch (result) {
      Ok<PhotoResponseDto>(:final value) => Result.ok(value.photo),
      Error<PhotoResponseDto>(:final error) => Result.error(error),
    };
  }

  @override
  void clear() {
    if (_profile == null && !_isLoading) return;
    _profile = null;
    _isLoading = false;
    notifyListeners();
  }
}
