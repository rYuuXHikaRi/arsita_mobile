import '../../../domain/models/pin_policy.dart';
import '../../../domain/models/profile_photo.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/profile_dto.dart';
import 'pin_repository.dart';

/// API-backed [PinRepository]. The PINs are sent once and never kept or logged.
class RemotePinRepository implements PinRepository {
  RemotePinRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<Result<PinChangeResult>> changePin({
    required String oldPin,
    required String newPin,
  }) async {
    final result = await _apiClient.post(
      '/v1/pin/change',
      body: {'old_pin': oldPin, 'new_pin': newPin},
      fromJson: PinChangeResponseDto.fromJson,
    );
    return switch (result) {
      Ok<PinChangeResponseDto>(:final value) => Result.ok(value.result),
      Error<PinChangeResponseDto>(:final error) => Result.error(error),
    };
  }

  @override
  Future<Result<PinPolicy>> policy() async {
    final result = await _apiClient.get(
      '/v1/config',
      authenticated: false,
      fromJson: PinPolicyDto.fromJson,
    );
    return switch (result) {
      Ok<PinPolicyDto>(:final value) => Result.ok(
        PinPolicy.fromServer(min: value.minLength, max: value.maxLength),
      ),
      Error<PinPolicyDto>(:final error) => Result.error(error),
    };
  }
}
