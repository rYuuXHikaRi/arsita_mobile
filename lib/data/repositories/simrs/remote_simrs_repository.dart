import '../../../domain/models/simrs_access.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_exception.dart';
import '../../services/api/models/simrs_dto.dart';
import 'simrs_repository.dart';

/// API-backed [SimrsRepository].
///
/// Calls `GET /v1/simrs/access/me` for eligibility. Scan, doctor login and
/// history endpoints are not built in the Rust API yet, so [runReservedAction]
/// always returns `503 SIMRS_UNAVAILABLE`.
class RemoteSimrsRepository implements SimrsRepository {
  RemoteSimrsRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  bool get isDemoMode => false;

  @override
  Future<Result<SimrsAccessInfo>> fetchAccessInfo() async {
    final result = await _apiClient.get(
      '/v1/simrs/access/me',
      fromJson: SimrsAccessDto.fromJson,
    );
    return switch (result) {
      Ok<SimrsAccessDto>(:final value) => Result.ok(value.info),
      Error<SimrsAccessDto>(:final error) => Result.error(error),
    };
  }

  @override
  Future<Result<String>> runReservedAction() async {
    return const Result.error(
      ApiException(
        code: ApiErrorCode.simrsUnavailable,
        message: 'Fitur ini belum tersedia di server. Silakan hubungi Tim EDP.',
        httpStatus: 503,
      ),
    );
  }
}
