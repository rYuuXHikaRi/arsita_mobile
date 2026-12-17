import '../../../domain/models/simrs_access.dart';
import '../../../utils/result.dart';

/// Source of truth for Akses SIMRS (`GET /v1/simrs/access/me` and reserved
/// scan/history/doctor-login actions per Decision D4).
abstract class SimrsRepository {
  bool get isDemoMode;

  Future<Result<SimrsAccessInfo>> fetchAccessInfo();

  /// Scan, doctor login, and history actions follow D4: random result in
  /// demo mode, honest `503 SIMRS_UNAVAILABLE` outside demo mode.
  Future<Result<String>> runReservedAction();
}
