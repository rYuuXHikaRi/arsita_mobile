import 'package:arsita_mobile/app.dart';
import 'package:arsita_mobile/config/app_foreground_notifier.dart';
import 'package:arsita_mobile/config/dependencies.dart';
import 'package:arsita_mobile/config/feature_providers/records_providers.dart';
import 'package:arsita_mobile/data/repositories/attendance/attendance_repository.dart';
import 'package:arsita_mobile/data/repositories/integrity/integrity_repository.dart';
import 'package:arsita_mobile/data/repositories/leave/leave_repository.dart';
import 'package:arsita_mobile/data/repositories/location/location_repository.dart';
import 'package:arsita_mobile/data/repositories/profile/profile_repository.dart';
import 'package:arsita_mobile/data/repositories/session/session_repository.dart';
import 'package:arsita_mobile/domain/use_cases/check_location_use_case.dart';
import 'package:arsita_mobile/domain/use_cases/verify_integrity_use_case.dart';
import 'package:arsita_mobile/routing/router.dart';
import 'package:arsita_mobile/routing/routes.dart';
import 'package:arsita_mobile/ui/records/jadwal/widgets/jadwal_screen.dart';
import 'package:arsita_mobile/ui/records/records_strings.dart';
import 'package:arsita_mobile/ui/records/riwayat/widgets/riwayat_screen.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../testing/fakes/fake_attendance_repository.dart';
import '../../../testing/fakes/fake_leave_repository.dart';
import '../../../testing/fakes/fake_location_repository.dart';
import '../../../testing/fakes/fake_profile_repository.dart';
import '../../../testing/fakes/fake_session_repository.dart';

void main() {
  group('Records routing and provider wiring', () {
    testWidgets(
      '/riwayat and /jadwal resolve to real screens via recordsProvidersDevelopment',
      (tester) async {
        final integrityRepo = IntegrityRepository(
          initialStatus: IntegrityStatus.allowed,
        );
        final sessionRepo = FakeSessionRepository(
          initialStatus: SessionStatus.signedIn,
        );
        final router = createRouter(
          integrityRepository: integrityRepo,
          sessionRepository: sessionRepo,
          initialLocation: Routes.riwayat,
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<AppConfig>.value(
                value: const AppConfig(useFakeRepositories: true),
              ),
              ChangeNotifierProvider<AppForegroundNotifier>(
                create: (_) => AppForegroundNotifier(),
              ),
              ChangeNotifierProvider<ServerClock>(
                create: (_) => ServerClock(
                  fallbackWallClock: () => DateTime.utc(2026, 12, 14, 1, 0),
                ),
              ),
              ChangeNotifierProvider<IntegrityRepository>.value(
                value: integrityRepo,
              ),
              ChangeNotifierProvider<SessionRepository>.value(
                value: sessionRepo,
              ),
              ChangeNotifierProvider<ProfileRepository>(
                create: (_) => FakeProfileRepository(),
              ),
              Provider<LocationRepository>(
                create: (_) => FakeLocationRepository(),
              ),
              Provider<CheckLocationUseCase>(
                create: (context) =>
                    CheckLocationUseCase(locationRepository: context.read()),
              ),
              Provider<VerifyIntegrityUseCase>(
                create: (context) => VerifyIntegrityUseCase(
                  checkLocationUseCase: context.read(),
                  locationRepository: context.read(),
                  integrityRepository: context.read(),
                ),
              ),
              Provider<AttendanceRepository>(
                create: (_) => FakeAttendanceRepository(),
              ),
              Provider<LeaveRepository>(create: (_) => FakeLeaveRepository()),
              ...recordsProvidersDevelopment(),
            ],
            child: ArsitaApp(router: router),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RiwayatScreen), findsOneWidget);
        expect(find.text('Segera hadir'), findsNothing);
        expect(find.text(RecordsStrings.riwayatTitle), findsOneWidget);

        router.go(Routes.jadwal);
        await tester.pumpAndSettle();

        expect(find.byType(JadwalScreen), findsOneWidget);
        expect(find.text('Segera hadir'), findsNothing);
        expect(find.text(RecordsStrings.jadwalTitle), findsNWidgets(2));
      },
    );
  });
}
