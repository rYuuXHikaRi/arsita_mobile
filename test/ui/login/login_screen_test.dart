import 'dart:async';

import 'package:arsita_mobile/app.dart';
import 'package:arsita_mobile/config/app_foreground_notifier.dart';
import 'package:arsita_mobile/config/dependencies.dart';
import 'package:arsita_mobile/data/repositories/attendance/attendance_repository.dart';
import 'package:arsita_mobile/data/repositories/integrity/integrity_repository.dart';
import 'package:arsita_mobile/data/repositories/location/location_repository.dart';
import 'package:arsita_mobile/data/repositories/profile/profile_repository.dart';
import 'package:arsita_mobile/data/repositories/session/session_repository.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/use_cases/check_location_use_case.dart';
import 'package:arsita_mobile/domain/use_cases/verify_integrity_use_case.dart';
import 'package:arsita_mobile/ui/core/strings/error_messages.dart';
import 'package:arsita_mobile/ui/home/widgets/home_screen.dart';
import 'package:arsita_mobile/ui/login/widgets/login_screen.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../testing/fakes/fake_attendance_repository.dart';
import '../../../testing/fakes/fake_location_repository.dart';
import '../../../testing/fakes/fake_profile_repository.dart';
import '../../../testing/fakes/fake_session_repository.dart';

class _PendingSessionRepository extends FakeSessionRepository {
  _PendingSessionRepository() : super(initialStatus: SessionStatus.signedOut);

  final Completer<Result<void>> completer = Completer<Result<void>>();

  @override
  Future<Result<void>> loginWithPin(String pin) {
    submittedPins.add(pin);
    return completer.future;
  }
}

Widget _buildAuthTestApp({
  required FakeSessionRepository sessionRepo,
  FakeProfileRepository? profileRepo,
}) {
  return MultiProvider(
    providers: [
      Provider<AppConfig>.value(
        value: const AppConfig(useFakeRepositories: true),
      ),
      ChangeNotifierProvider<AppForegroundNotifier>(
        create: (_) => AppForegroundNotifier(),
      ),
      ChangeNotifierProvider<ServerClock>(create: (_) => ServerClock()),
      ChangeNotifierProvider<SessionRepository>.value(value: sessionRepo),
      ChangeNotifierProvider<ProfileRepository>.value(
        value: profileRepo ?? FakeProfileRepository(),
      ),
      Provider<AttendanceRepository>(create: (_) => FakeAttendanceRepository()),
      ChangeNotifierProvider<IntegrityRepository>(
        create: (_) =>
            IntegrityRepository(initialStatus: IntegrityStatus.allowed),
      ),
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
    child: const ArsitaApp(),
  );
}

Future<void> _enterPin(WidgetTester tester, List<String> digits) async {
  for (final d in digits) {
    final finder = find.text(d);
    await tester.ensureVisible(finder);
    await tester.tap(finder);
  }
}

void main() {
  group('LoginScreen and Logout flow', () {
    testWidgets('sixth keypad digit submits once and navigates to HomeScreen', (
      tester,
    ) async {
      final sessionRepo = FakeSessionRepository(
        initialStatus: SessionStatus.signedOut,
      );

      await tester.pumpWidget(_buildAuthTestApp(sessionRepo: sessionRepo));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.bySemanticsLabel('Angka 7'), findsOneWidget);
      expect(find.bySemanticsLabel('Hapus satu digit'), findsOneWidget);
      expect(find.bySemanticsLabel('Bersihkan PIN'), findsOneWidget);

      await _enterPin(tester, ['7', '3', '1', '4', '0', '1']);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));

      expect(sessionRepo.submittedPins, ['731401']);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('shows loading indicator and Memproses... while submitting', (
      tester,
    ) async {
      final sessionRepo = _PendingSessionRepository();

      await tester.pumpWidget(_buildAuthTestApp(sessionRepo: sessionRepo));
      await tester.pumpAndSettle();

      await _enterPin(tester, ['1', '2', '3', '4', '5', '6']);
      await tester.pump();

      expect(find.text('Memproses...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      sessionRepo.completer.complete(
        const Result.error(
          ApiException(code: ApiErrorCode.invalidPin, message: 'err'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Memproses...'), findsNothing);
    });

    testWidgets('INVALID_PIN shows ErrorMessages copy and clears PIN dots', (
      tester,
    ) async {
      final sessionRepo =
          FakeSessionRepository(initialStatus: SessionStatus.signedOut)
            ..nextLoginResult = const Result.error(
              ApiException(
                code: ApiErrorCode.invalidPin,
                message: 'raw message',
              ),
            );

      await tester.pumpWidget(_buildAuthTestApp(sessionRepo: sessionRepo));
      await tester.pumpAndSettle();

      await _enterPin(tester, ['1', '2', '3', '4', '5', '6']);
      await tester.pumpAndSettle();

      expect(
        find.text(ErrorMessages.forCode(ApiErrorCode.invalidPin)),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('PIN 0 dari 6 digit'), findsOneWidget);
    });

    testWidgets('PIN_LIMIT shows countdown error card and disables keypad', (
      tester,
    ) async {
      final sessionRepo =
          FakeSessionRepository(initialStatus: SessionStatus.signedOut)
            ..nextLoginResult = const Result.error(
              ApiException(
                code: ApiErrorCode.pinLimit,
                message: 'raw rate limit',
                retryAfterSeconds: 2,
              ),
            );

      await tester.pumpWidget(_buildAuthTestApp(sessionRepo: sessionRepo));
      await tester.pumpAndSettle();

      await _enterPin(tester, ['1', '2', '3', '4', '5', '6']);
      await tester.pump();

      expect(find.text('Terlalu Banyak Percobaan'), findsOneWidget);
      expect(
        find.text(
          ErrorMessages.forCode(ApiErrorCode.pinLimit, retryAfterSeconds: 2),
        ),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('9'));
      await tester.tap(find.text('9'));
      await tester.pump();
      expect(find.bySemanticsLabel('PIN 0 dari 6 digit'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Terlalu Banyak Percobaan'), findsNothing);
    });

    testWidgets('DEVICE_MISMATCH displays binding guidance and device ID', (
      tester,
    ) async {
      final sessionRepo =
          FakeSessionRepository(
              initialStatus: SessionStatus.signedOut,
              initialDeviceId: 'DEV-ANDROID-XYZ',
            )
            ..nextLoginResult = const Result.error(
              ApiException(
                code: ApiErrorCode.deviceMismatch,
                message: 'raw mismatch',
              ),
            );

      await tester.pumpWidget(_buildAuthTestApp(sessionRepo: sessionRepo));
      await tester.pumpAndSettle();

      await _enterPin(tester, ['1', '2', '3', '4', '5', '6']);
      await tester.pumpAndSettle();

      expect(
        find.text(ErrorMessages.forCode(ApiErrorCode.deviceMismatch)),
        findsOneWidget,
      );
      expect(find.text('ID Perangkat: DEV-ANDROID-XYZ'), findsOneWidget);
    });

    testWidgets('device_used_by_other shows the phone sentence and device ID', (
      tester,
    ) async {
      final sessionRepo =
          FakeSessionRepository(
              initialStatus: SessionStatus.signedOut,
              initialDeviceId: 'DEV-ANDROID-XYZ',
            )
            ..nextLoginResult = const Result.error(
              ApiException(
                code: ApiErrorCode.deviceMismatch,
                message: 'Perangkat ini sudah terikat ke akun lain',
                reason: 'device_used_by_other',
              ),
            );

      await tester.pumpWidget(_buildAuthTestApp(sessionRepo: sessionRepo));
      await tester.pumpAndSettle();

      await _enterPin(tester, ['1', '2', '3', '4', '5', '6']);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Perangkat ini sudah terikat ke akun pegawai lain. Hubungi Admin untuk melepas perangkat ini.',
        ),
        findsOneWidget,
      );
      expect(find.text('Perangkat Tidak Cocok'), findsOneWidget);
      expect(find.text('ID Perangkat: DEV-ANDROID-XYZ'), findsOneWidget);
      expect(find.textContaining('terikat pada perangkat lain'), findsNothing);
    });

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

          final sessionRepo = FakeSessionRepository(
            initialStatus: SessionStatus.signedOut,
          );

          await tester.pumpWidget(_buildAuthTestApp(sessionRepo: sessionRepo));
          await tester.pumpAndSettle();

          expect(find.byType(LoginScreen), findsOneWidget);
        },
      );
    }

    testWidgets('Akun overlay Logout confirmation signs out to LoginScreen', (
      tester,
    ) async {
      final sessionRepo = FakeSessionRepository(
        initialStatus: SessionStatus.signedIn,
      );
      final profileRepo = FakeProfileRepository();

      await tester.pumpWidget(
        _buildAuthTestApp(sessionRepo: sessionRepo, profileRepo: profileRepo),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan Akun'), findsOneWidget);

      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Konfirmasi Logout'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);
      expect(find.text('Ya, Logout'), findsOneWidget);

      await tester.tap(find.text('Ya, Logout'));
      await tester.pumpAndSettle();

      expect(sessionRepo.logoutCalls, 1);
      expect(profileRepo.profile, isNull);
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });
}
