import 'package:arsita_mobile/data/repositories/integrity/integrity_repository.dart';
import 'package:arsita_mobile/domain/models/device_signals.dart';
import 'package:arsita_mobile/domain/models/location_fix.dart';
import 'package:arsita_mobile/domain/models/location_verdict.dart';
import 'package:arsita_mobile/domain/use_cases/report_mock_location_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_gps_report_repository.dart';

LocationFix _fix({bool mocked = true}) => LocationFix(
  latitude: -6.2,
  longitude: 106.8,
  accuracyMeters: 5,
  timestamp: DateTime(2026, 12, 18),
  isMocked: mocked,
);

LocationVerdict _mockVerdict(LocationFix fix) => LocationVerdict.rejected(
  reason: LocationRejectionReason.mockedFix,
  message: 'm',
  guidance: 'g',
  fix: fix,
  signals: const DeviceSignals.unknown(),
);

void main() {
  group('ReportMockLocationUseCase', () {
    late IntegrityRepository integrity;
    late FakeGpsReportRepository reports;
    late bool signedIn;
    late Duration now;
    late ReportMockLocationUseCase useCase;

    setUp(() {
      integrity = IntegrityRepository();
      reports = FakeGpsReportRepository();
      signedIn = true;
      now = Duration.zero;
      useCase = ReportMockLocationUseCase(
        integrityRepository: integrity,
        gpsReportRepository: reports,
        isSignedIn: () => signedIn,
        monotonicClock: () => now,
      );
    });

    tearDown(() => useCase.dispose());

    test('reports the fix of a mock detection', () async {
      final fix = _fix();
      integrity.reportVerdict(_mockVerdict(fix));
      await Future<void>.delayed(Duration.zero);

      expect(reports.reported, [fix]);
    });

    test('does not report an allowed verdict', () async {
      integrity.reportVerdict(
        LocationVerdict.ok(
          fix: _fix(mocked: false),
          signals: const DeviceSignals.unknown(),
          message: 'ok',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(reports.reported, isEmpty);
    });

    test('does not report a detection that has no fix', () async {
      integrity.reportVerdict(
        const LocationVerdict.rejected(
          reason: LocationRejectionReason.mockLocationSwitchOn,
          message: 'm',
          guidance: 'g',
          signals: DeviceSignals.unknown(),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(reports.reported, isEmpty);
    });

    test('does not report while signed out', () async {
      signedIn = false;
      integrity.reportVerdict(_mockVerdict(_fix()));
      await Future<void>.delayed(Duration.zero);

      expect(reports.reported, isEmpty);
    });

    test('reports one fix once, however often the gate notifies', () async {
      final fix = _fix();
      integrity.reportVerdict(_mockVerdict(fix));
      integrity.setRechecking(true);
      integrity.setRechecking(false);
      await Future<void>.delayed(Duration.zero);

      expect(reports.reported, hasLength(1));
    });

    test('waits 6 minutes between reports, then reports again', () async {
      integrity.reportVerdict(_mockVerdict(_fix()));
      now = const Duration(minutes: 5);
      integrity.reportVerdict(_mockVerdict(_fix()));
      await Future<void>.delayed(Duration.zero);
      expect(reports.reported, hasLength(1));

      now = const Duration(minutes: 6);
      integrity.reportVerdict(_mockVerdict(_fix()));
      await Future<void>.delayed(Duration.zero);
      expect(reports.reported, hasLength(2));
    });

    test('ignores a report that throws', () async {
      reports.throwOnReport = true;
      integrity.reportVerdict(_mockVerdict(_fix()));
      await Future<void>.delayed(Duration.zero);

      expect(reports.reported, hasLength(1));
    });
  });
}
