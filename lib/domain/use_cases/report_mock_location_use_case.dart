import 'dart:async';

import '../../data/repositories/gps_report/gps_report_repository.dart';
import '../../data/repositories/integrity/integrity_repository.dart';
import '../models/location_fix.dart';
import 'check_location_use_case.dart';

/// Reports a detected mock location to the server, once per detection.
///
/// It listens to [IntegrityRepository], the single place that every launch,
/// resume, "Periksa ulang" and scan check reports to. The report is a log for
/// the web admin only: the phone has already held the scan, the server never
/// blocks the employee, and every failure is ignored.
///
/// A report is sent only when the employee is signed in, the fix is a new one,
/// and [minInterval] has passed since the last report (the server accepts at
/// most 10 an hour).
class ReportMockLocationUseCase {
  ReportMockLocationUseCase({
    required IntegrityRepository integrityRepository,
    required GpsReportRepository gpsReportRepository,
    required bool Function() isSignedIn,
    Duration Function()? monotonicClock,
    this.minInterval = const Duration(minutes: 6),
  }) : _integrityRepository = integrityRepository,
       _gpsReportRepository = gpsReportRepository,
       _isSignedIn = isSignedIn,
       _monotonicClock = monotonicClock ?? defaultMonotonicClock {
    _integrityRepository.addListener(_onIntegrityChanged);
  }

  final IntegrityRepository _integrityRepository;
  final GpsReportRepository _gpsReportRepository;
  final bool Function() _isSignedIn;
  final Duration Function() _monotonicClock;
  final Duration minInterval;

  LocationFix? _lastSeenFix;
  Duration? _lastSentAt;

  void _onIntegrityChanged() {
    final fix = _integrityRepository.lastMockFix;
    if (fix == null || identical(fix, _lastSeenFix)) return;
    _lastSeenFix = fix;
    if (!_isSignedIn()) return;

    final now = _monotonicClock();
    final lastSentAt = _lastSentAt;
    if (lastSentAt != null && now - lastSentAt < minInterval) return;
    _lastSentAt = now;

    unawaited(_send(fix));
  }

  Future<void> _send(LocationFix fix) async {
    try {
      await _gpsReportRepository.report(fix);
    } catch (_) {
      // Best effort: a report that cannot be sent changes nothing for the user.
    }
  }

  void dispose() => _integrityRepository.removeListener(_onIntegrityChanged);
}
