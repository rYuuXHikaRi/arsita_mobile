import 'dart:ui' show SemanticsFlag;

import 'package:arsita_mobile/app.dart';
import 'package:arsita_mobile/config/app_foreground_notifier.dart';
import 'package:arsita_mobile/config/dependencies.dart';
import 'package:arsita_mobile/data/repositories/attendance/attendance_repository.dart';
import 'package:arsita_mobile/data/repositories/holiday/holiday_repository.dart';
import 'package:arsita_mobile/data/repositories/integrity/integrity_repository.dart';
import 'package:arsita_mobile/data/repositories/leave/leave_repository.dart';
import 'package:arsita_mobile/data/repositories/location/location_repository.dart';
import 'package:arsita_mobile/data/repositories/payslip/payslip_repository.dart';
import 'package:arsita_mobile/data/repositories/profile/profile_repository.dart';
import 'package:arsita_mobile/data/repositories/schedule/schedule_repository.dart';
import 'package:arsita_mobile/data/repositories/session/session_repository.dart';
import 'package:arsita_mobile/domain/models/device_signals.dart';
import 'package:arsita_mobile/domain/models/location_fix.dart';
import 'package:arsita_mobile/domain/models/location_verdict.dart';
import 'package:arsita_mobile/domain/use_cases/build_attendance_month_use_case.dart';
import 'package:arsita_mobile/domain/use_cases/check_location_use_case.dart';
import 'package:arsita_mobile/domain/use_cases/verify_integrity_use_case.dart';
import 'package:arsita_mobile/routing/router.dart';
import 'package:arsita_mobile/routing/routes.dart';
import 'package:arsita_mobile/ui/account/widgets/account_overlay.dart';
import 'package:arsita_mobile/ui/core/themes/app_theme.dart';
import 'package:arsita_mobile/ui/core/widgets/arsita_confirm_dialog.dart';
import 'package:arsita_mobile/ui/core/widgets/arsita_dialog.dart';
import 'package:arsita_mobile/ui/home/widgets/home_screen.dart';
import 'package:arsita_mobile/ui/location_gate/widgets/location_blocked_screen.dart';
import 'package:arsita_mobile/ui/shell/arsita_shell.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../testing/fakes/fake_attendance_repository.dart';
import '../../../testing/fakes/fake_holiday_repository.dart';
import '../../../testing/fakes/fake_leave_repository.dart';
import '../../../testing/fakes/fake_location_repository.dart';
import '../../../testing/fakes/fake_profile_repository.dart';
import '../../../testing/fakes/fake_schedule_repository.dart';
import '../../../testing/fakes/fake_session_repository.dart';
import '../../../testing/fakes/payslip_fake_repository.dart';

Widget _buildShellApp({
  required IntegrityRepository integrityRepo,
  required ServerClock clock,
  GlobalKey<NavigatorState>? navigatorKey,
}) {
  final sessionRepo = FakeSessionRepository();
  final router = createRouter(
    navigatorKey: navigatorKey,
    integrityRepository: integrityRepo,
    sessionRepository: sessionRepo,
    initialLocation: Routes.home,
  );
  return MultiProvider(
    providers: [
      Provider<AppConfig>.value(
        value: const AppConfig(useFakeRepositories: true),
      ),
      ChangeNotifierProvider<AppForegroundNotifier>(
        create: (_) => AppForegroundNotifier(),
      ),
      ChangeNotifierProvider<ServerClock>.value(value: clock),
      ChangeNotifierProvider<SessionRepository>.value(value: sessionRepo),
      ChangeNotifierProvider<ProfileRepository>(
        create: (_) => FakeProfileRepository(),
      ),
      Provider<PayslipRepository>(create: (_) => FakePayslipRepository()),
      Provider<AttendanceRepository>(create: (_) => FakeAttendanceRepository()),
      Provider<LeaveRepository>(create: (_) => FakeLeaveRepository()),
      // Fakes, not the asset-backed holiday repository: real file IO would make
      // pumpAndSettle flaky.
      Provider<ScheduleRepository>(create: (_) => FakeScheduleRepository()),
      Provider<HolidayRepository>(create: (_) => FakeHolidayRepository()),
      Provider<BuildAttendanceMonthUseCase>(
        create: (_) => const BuildAttendanceMonthUseCase(),
      ),
      ChangeNotifierProvider<IntegrityRepository>.value(value: integrityRepo),
      Provider<LocationRepository>(create: (_) => FakeLocationRepository()),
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
    ],
    child: ArsitaApp(router: router),
  );
}

void main() {
  group('ArsitaShell and overlays', () {
    for (final size in [const Size(320, 568), const Size(360, 640)]) {
      testWidgets(
        'renders without overflow at ${size.width.toInt()}x${size.height.toInt()} with 1.3x text scale',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final clock = ServerClock();
          clock.syncFromHttpDateHeader('Mon, 14 Dec 2026 01:12:00 GMT');
          final integrityRepo = IntegrityRepository(
            initialStatus: IntegrityStatus.allowed,
          );

          await tester.pumpWidget(
            _buildShellApp(integrityRepo: integrityRepo, clock: clock),
          );
          await tester.pumpAndSettle();

          expect(find.byType(HomeScreen), findsOneWidget);
          expect(find.text('WIB'), findsOneWidget);
        },
      );
    }

    testWidgets(
      'header ticks WIB clock from fake ServerClock without rebuilding child',
      (tester) async {
        var elapsed = Duration.zero;
        final clock = ServerClock(monotonicClock: () => elapsed);
        clock.syncFromHttpDateHeader('Mon, 14 Dec 2026 01:12:00 GMT');
        var childBuilds = 0;

        await tester.pumpWidget(
          ChangeNotifierProvider<ServerClock>.value(
            value: clock,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: ArsitaShell(
                userName: '👤  dr. Contoh Pegawai ',
                child: Builder(
                  builder: (context) {
                    childBuilds++;
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
        );

        expect(find.text('dr. Contoh Pegawai'), findsOneWidget);
        expect(find.text('Senin, 14 Desember 2026 | 08.12.00'), findsOneWidget);
        expect(find.text('WIB'), findsOneWidget);
        expect(childBuilds, 1);

        elapsed = const Duration(seconds: 2);
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('Senin, 14 Desember 2026 | 08.12.02'), findsOneWidget);
        expect(childBuilds, 1);
      },
    );

    testWidgets('header falls back to User when userName is empty', (
      tester,
    ) async {
      final clock = ServerClock();

      await tester.pumpWidget(
        ChangeNotifierProvider<ServerClock>.value(
          value: clock,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ArsitaShell(
              userName: '👤   ',
              child: SizedBox.shrink(),
            ),
          ),
        ),
      );

      expect(find.text('User'), findsOneWidget);
    });

    testWidgets('bottom nav items expose button semantics in web order', (
      tester,
    ) async {
      final clock = ServerClock();
      final integrityRepo = IntegrityRepository(
        initialStatus: IntegrityStatus.allowed,
      );

      await tester.pumpWidget(
        _buildShellApp(integrityRepo: integrityRepo, clock: clock),
      );
      await tester.pumpAndSettle();

      const labels = ['Riwayat', 'Jadwal', 'Akun', 'Pengajuan', 'Slip Gaji'];
      final positions = <double>[];
      for (final label in labels) {
        final node = tester.getSemantics(find.bySemanticsLabel(label));
        expect(node.hasFlag(SemanticsFlag.isButton), isTrue);
        positions.add(tester.getCenter(find.bySemanticsLabel(label)).dx);
      }
      for (var i = 1; i < positions.length; i++) {
        expect(positions[i], greaterThan(positions[i - 1]));
      }
    });

    testWidgets('each bottom nav item opens and closes its overlay', (
      tester,
    ) async {
      final clock = ServerClock();
      final integrityRepo = IntegrityRepository(
        initialStatus: IntegrityStatus.allowed,
      );

      await tester.pumpWidget(
        _buildShellApp(integrityRepo: integrityRepo, clock: clock),
      );
      await tester.pumpAndSettle();

      const items = [
        ('Riwayat', 'Riwayat Presensi', 'Rekap Kehadiran'),
        ('Jadwal', 'Jadwal Kerja', 'Tidak Ada Jadwal'),
        ('Akun', 'Pengaturan Akun', 'Logout'),
        ('Pengajuan', 'Pilih Pengajuan', 'Cuti / Izin'),
        (
          'Slip Gaji',
          'Slip Gaji',
          'Pilih periode slip gaji yang ingin diunduh',
        ),
      ];

      for (final (navLabel, dialogTitle, bodyText) in items) {
        // The Akun dialog is the web's own account dialog (css/account.css):
        // it has no ArsitaDialog frame and closes with the x in its header.
        final isAccount = navLabel == 'Akun';

        await tester.tap(find.text(navLabel).last);
        await tester.pumpAndSettle();

        if (isAccount) {
          expect(find.byType(AccountOverlay), findsOneWidget);
          expect(find.text(dialogTitle), findsOneWidget);
        } else {
          // Jadwal Kerja is also a legend label, so the title may match twice.
          expect(
            find.descendant(
              of: find.byType(ArsitaDialog),
              matching: find.text(dialogTitle),
            ),
            findsWidgets,
          );
        }
        expect(find.text(bodyText), findsOneWidget);

        await tester.tap(
          find.text(
            isAccount
                ? '×'
                // The Pengajuan chooser closes with "Batal" (scan.html chooser).
                : navLabel == 'Pengajuan'
                ? 'Batal'
                : 'Tutup',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ArsitaDialog), findsNothing);
        expect(find.byType(AccountOverlay), findsNothing);
        expect(find.byType(HomeScreen), findsOneWidget);
      }
    });

    testWidgets('system back closes overlay instead of exiting app', (
      tester,
    ) async {
      final clock = ServerClock();
      final integrityRepo = IntegrityRepository(
        initialStatus: IntegrityStatus.allowed,
      );
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        _buildShellApp(
          integrityRepo: integrityRepo,
          clock: clock,
          navigatorKey: navKey,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(find.text('Riwayat Presensi'), findsOneWidget);

      await navKey.currentState!.maybePop();
      await tester.pumpAndSettle();

      expect(find.text('Riwayat Presensi'), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets(
      'integrity block while an overlay is open leaves only /blocked',
      (tester) async {
        final clock = ServerClock();
        final integrityRepo = IntegrityRepository(
          initialStatus: IntegrityStatus.allowed,
        );

        await tester.pumpWidget(
          _buildShellApp(integrityRepo: integrityRepo, clock: clock),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Jadwal'));
        await tester.pumpAndSettle();
        expect(find.text('Jadwal Kerja'), findsWidgets);

        integrityRepo.reportVerdict(
          LocationVerdict.rejected(
            reason: LocationRejectionReason.mockedFix,
            message: 'Lokasi palsu',
            guidance: 'Matikan fake GPS',
            fix: LocationFix(
              latitude: -6.2,
              longitude: 106.8,
              accuracyMeters: 5,
              timestamp: DateTime.utc(2026),
              isMocked: true,
            ),
            signals: const DeviceSignals.unknown(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LocationBlockedScreen), findsOneWidget);
        expect(find.text('Jadwal Kerja'), findsNothing);
      },
    );

    testWidgets(
      'integrity block while a confirm dialog is open leaves only /blocked',
      (tester) async {
        final clock = ServerClock();
        final integrityRepo = IntegrityRepository(
          initialStatus: IntegrityStatus.allowed,
        );
        final navKey = GlobalKey<NavigatorState>();

        await tester.pumpWidget(
          _buildShellApp(
            integrityRepo: integrityRepo,
            clock: clock,
            navigatorKey: navKey,
          ),
        );
        await tester.pumpAndSettle();

        // Open an imperative confirm dialog on top of the home screen.
        ArsitaConfirmDialog.show(
          navKey.currentContext!,
          title: 'Konfirmasi Uji',
          message: 'Apakah Anda yakin?',
          confirmLabel: 'Ya',
        );
        await tester.pumpAndSettle();
        expect(find.text('Konfirmasi Uji'), findsOneWidget);

        integrityRepo.reportVerdict(
          LocationVerdict.rejected(
            reason: LocationRejectionReason.mockedFix,
            message: 'Lokasi palsu',
            guidance: 'Matikan fake GPS',
            fix: LocationFix(
              latitude: -6.2,
              longitude: 106.8,
              accuracyMeters: 5,
              timestamp: DateTime.utc(2026),
              isMocked: true,
            ),
            signals: const DeviceSignals.unknown(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LocationBlockedScreen), findsOneWidget);
        expect(find.text('Konfirmasi Uji'), findsNothing);
      },
    );
  });
}
