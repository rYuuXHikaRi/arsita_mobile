import 'package:arsita_mobile/app.dart';
import 'package:arsita_mobile/config/app_foreground_notifier.dart';
import 'package:arsita_mobile/config/dependencies.dart';
import 'package:arsita_mobile/config/demo_attendance_repository.dart';
import 'package:arsita_mobile/data/repositories/attendance/attendance_repository.dart';
import 'package:arsita_mobile/data/repositories/integrity/integrity_repository.dart';
import 'package:arsita_mobile/data/repositories/location/location_repository.dart';
import 'package:arsita_mobile/data/repositories/profile/profile_repository.dart';
import 'package:arsita_mobile/data/repositories/session/session_repository.dart';
import 'package:arsita_mobile/data/services/qr_capture/qr_capture_service.dart';
import 'package:arsita_mobile/data/services/qr_capture/simulated_qr_capture_service.dart';
import 'package:arsita_mobile/data/services/scan_feedback_service.dart';
import 'package:arsita_mobile/domain/use_cases/check_location_use_case.dart';
import 'package:arsita_mobile/domain/use_cases/submit_attendance_use_case.dart';
import 'package:arsita_mobile/domain/use_cases/verify_integrity_use_case.dart';
import 'package:arsita_mobile/routing/router.dart';
import 'package:arsita_mobile/routing/routes.dart';
import 'package:arsita_mobile/ui/scan/scan_outcome_inbox.dart';
import 'package:arsita_mobile/ui/scan/widgets/mobile_scanner_preview.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../testing/fakes/fake_location_repository.dart';
import '../../../testing/fakes/fake_profile_repository.dart';
import '../../../testing/fakes/fake_scan_feedback_service.dart';
import '../../../testing/fakes/fake_session_repository.dart';

/// Walks the real router: Beranda, the scan route, the demo repository and back.
/// The integrity gate notifies the router after the submit, which used to drop
/// the scan result (go_router leaves the `push` future unfinished).
void main() {
  testWidgets(
    'Beranda shows the new status and the 30 s countdown after a scan, with no pull to refresh',
    (tester) async {
      final clock = ServerClock()
        ..syncFromHttpDateHeader('Mon, 14 Dec 2026 01:12:00 GMT');
      final integrity = IntegrityRepository(
        initialStatus: IntegrityStatus.allowed,
      );
      final session = FakeSessionRepository();
      final router = createRouter(
        integrityRepository: integrity,
        sessionRepository: session,
        initialLocation: Routes.home,
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<AppConfig>.value(
              value: const AppConfig(useFakeRepositories: true),
            ),
            ChangeNotifierProvider<AppForegroundNotifier>(
              create: (_) => AppForegroundNotifier(),
            ),
            ChangeNotifierProvider<ServerClock>.value(value: clock),
            ChangeNotifierProvider<SessionRepository>.value(value: session),
            ChangeNotifierProvider<ProfileRepository>(
              create: (_) => FakeProfileRepository(),
            ),
            Provider<AttendanceRepository>(
              create: (_) => DemoAttendanceRepository(serverClock: clock),
            ),
            ChangeNotifierProvider<IntegrityRepository>.value(value: integrity),
            Provider<LocationRepository>(
              create: (_) => FakeLocationRepository(),
            ),
            Provider<CheckLocationUseCase>(
              create: (c) => CheckLocationUseCase(locationRepository: c.read()),
            ),
            Provider<VerifyIntegrityUseCase>(
              create: (c) => VerifyIntegrityUseCase(
                checkLocationUseCase: c.read(),
                locationRepository: c.read(),
                integrityRepository: c.read(),
              ),
            ),
            Provider<QrCaptureService>(
              create: (_) => const SimulatedQrCaptureService(
                delay: Duration(milliseconds: 100),
              ),
            ),
            Provider<QrScannerPreviewBuilder>.value(
              value:
                  (
                    context, {
                    required onPreviewRunning,
                    required onCameraError,
                    onQrDetected,
                  }) {
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => onPreviewRunning(),
                    );
                    return const SizedBox.expand();
                  },
            ),
            Provider<ScanOutcomeInbox>(create: (_) => ScanOutcomeInbox()),
            Provider<ScanFeedbackService>(
              create: (_) => FakeScanFeedbackService(),
            ),
            Provider<SubmitAttendanceUseCase>(
              create: (c) => SubmitAttendanceUseCase(
                checkLocationUseCase: c.read(),
                integrityRepository: c.read(),
                attendanceRepository: c.read(),
              ),
            ),
          ],
          child: ArsitaApp(router: router),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Mulai Scan'), findsOneWidget);
      await tester.tap(find.text('Mulai Scan'));
      // Scan, success card (1150 ms), then back on Beranda.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(find.textContaining('Scan Lagi ('), findsOneWidget);
      expect(find.text('Data presensi berhasil diproses'), findsOneWidget);
      expect(find.text('Mulai Scan'), findsNothing);
      // Only Jam Pulang is still empty.
      expect(find.text('Belum presensi'), findsOneWidget);

      // The countdown runs.
      final before = tester
          .widget<Text>(find.textContaining('Scan Lagi ('))
          .data;
      await tester.pump(const Duration(seconds: 3));
      final after = tester
          .widget<Text>(find.textContaining('Scan Lagi ('))
          .data;
      expect(after, isNot(before));
    },
  );
}
