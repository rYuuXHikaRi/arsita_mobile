import '../../../domain/models/server_health.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/health_dto.dart';
import 'server_status_repository.dart';

/// API-backed [ServerStatusRepository].
class RemoteServerStatusRepository implements ServerStatusRepository {
  RemoteServerStatusRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<Result<ServerHealth>> check() async {
    final result = await _apiClient.get(
      '/health',
      authenticated: false,
      fromJson: HealthResponseDto.fromJson,
    );
    return switch (result) {
      Ok<HealthResponseDto>(:final value) => Result.ok(
        ServerHealth(writesEnabled: value.writesEnabled),
      ),
      Error<HealthResponseDto>(:final error) => Result.error(error),
    };
  }
}
