import '../../../domain/models/location_fix.dart';
import '../../../utils/result.dart';

/// Tells the server that this phone detected a mock location
/// (`POST /v1/attendance/gps-report`). Holds no state.
///
/// The server only writes a log row for the web admin and never blocks the
/// employee. Callers ignore the result: a `404` (route not deployed yet), a
/// `429` (over 10 reports an hour) or no network all mean "nothing to do".
abstract class GpsReportRepository {
  Future<Result<void>> report(LocationFix fix);
}
