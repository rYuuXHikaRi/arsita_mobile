import '../../../domain/models/location_fix.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import 'gps_report_repository.dart';

/// API-backed [GpsReportRepository].
///
/// The body holds exactly `lat`, `lng`, `accuracy` and `provider`: the server
/// refuses any other field. `provider` is always `gps` because the app does
/// not know which provider produced a mocked fix.
class RemoteGpsReportRepository implements GpsReportRepository {
  RemoteGpsReportRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<Result<void>> report(LocationFix fix) async {
    final result = await _apiClient.post<void>(
      '/v1/attendance/gps-report',
      body: {
        'lat': fix.latitude,
        'lng': fix.longitude,
        'accuracy': fix.accuracyMeters,
        'provider': 'gps',
      },
      fromJson: (_) {},
    );
    return switch (result) {
      Ok<void>() => const Result.ok(null),
      Error<void>(:final error) => Result.error(error),
    };
  }
}
