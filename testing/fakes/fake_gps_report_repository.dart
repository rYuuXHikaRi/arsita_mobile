import 'package:arsita_mobile/data/repositories/gps_report/gps_report_repository.dart';
import 'package:arsita_mobile/domain/models/location_fix.dart';
import 'package:arsita_mobile/utils/result.dart';

/// Records every report. Set [throwOnReport] to simulate a crash.
class FakeGpsReportRepository implements GpsReportRepository {
  final List<LocationFix> reported = [];
  bool throwOnReport = false;

  @override
  Future<Result<void>> report(LocationFix fix) async {
    reported.add(fix);
    if (throwOnReport) throw StateError('boom');
    return const Result.ok(null);
  }
}
