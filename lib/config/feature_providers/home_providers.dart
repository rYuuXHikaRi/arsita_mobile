import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../data/repositories/attendance/attendance_repository.dart';
import '../../data/repositories/attendance/remote_attendance_repository.dart';
import '../../data/repositories/gps_report/gps_report_repository.dart';
import '../../data/repositories/gps_report/remote_gps_report_repository.dart';
import '../../data/repositories/session/session_repository.dart';
import '../../data/services/qr_capture/live_qr_capture_service.dart';
import '../../data/services/qr_capture/qr_capture_service.dart';
import '../../data/services/qr_capture/simulated_qr_capture_service.dart';
import '../../data/services/scan_feedback_service.dart';
import '../../domain/use_cases/report_mock_location_use_case.dart';
import '../../domain/use_cases/submit_attendance_use_case.dart';
import '../../ui/scan/scan_outcome_inbox.dart';
import '../../ui/scan/widgets/mobile_scanner_preview.dart';
import '../../utils/wib_time.dart';
import '../demo_attendance_repository.dart';

/// Home and scan providers. Owner: the Home and scan track.
///
/// Provides the QR capture service and preview, [ScanFeedbackService],
/// [AttendanceRepository] and [SubmitAttendanceUseCase]. The integrity gate
/// providers stay in `dependencies.dart` because the router redirect reads them.
List<SingleChildWidget> homeProvidersDevelopment() => [
  _scanOutcomeInbox,
  Provider<QrCaptureService>(create: (_) => const SimulatedQrCaptureService()),
  Provider<QrScannerPreviewBuilder>.value(value: buildMobileScannerPreview),
  Provider<ScanFeedbackService>(
    create: (_) => MethodChannelScanFeedbackService(),
  ),
  Provider<AttendanceRepository>(
    create: (context) =>
        DemoAttendanceRepository(serverClock: context.read<ServerClock>()),
  ),
  _submitAttendanceUseCase,
];

/// Same providers backed by the REST API. Needs `ApiClient` above it.
List<SingleChildWidget> homeProvidersRemote() => [
  _scanOutcomeInbox,
  Provider<QrCaptureService>(create: (_) => LiveQrCaptureService()),
  Provider<QrScannerPreviewBuilder>.value(value: buildMobileScannerPreview),
  Provider<ScanFeedbackService>(
    create: (_) => MethodChannelScanFeedbackService(),
  ),
  Provider<AttendanceRepository>(
    create: (context) => RemoteAttendanceRepository(apiClient: context.read()),
  ),
  _submitAttendanceUseCase,
  Provider<GpsReportRepository>(
    create: (context) => RemoteGpsReportRepository(apiClient: context.read()),
  ),
  // Not lazy: it must already be listening to the integrity gate when the
  // first check runs, not when something first asks for it.
  Provider<ReportMockLocationUseCase>(
    lazy: false,
    create: (context) {
      final session = context.read<SessionRepository>();
      return ReportMockLocationUseCase(
        integrityRepository: context.read(),
        gpsReportRepository: context.read(),
        isSignedIn: () => session.status == SessionStatus.signedIn,
      );
    },
    dispose: (_, useCase) => useCase.dispose(),
  ),
];

final SingleChildWidget _scanOutcomeInbox = Provider<ScanOutcomeInbox>(
  create: (_) => ScanOutcomeInbox(),
);

final SingleChildWidget _submitAttendanceUseCase =
    Provider<SubmitAttendanceUseCase>(
      create: (context) => SubmitAttendanceUseCase(
        checkLocationUseCase: context.read(),
        integrityRepository: context.read(),
        attendanceRepository: context.read(),
      ),
    );
