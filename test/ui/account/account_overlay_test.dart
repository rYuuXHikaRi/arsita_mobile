import 'package:arsita_mobile/config/app_config.dart';
import 'package:arsita_mobile/data/repositories/pin/pin_repository.dart';
import 'package:arsita_mobile/data/repositories/profile/profile_repository.dart';
import 'package:arsita_mobile/data/repositories/session/session_repository.dart';
import 'package:arsita_mobile/data/repositories/simrs/simrs_repository.dart';
import 'package:arsita_mobile/domain/models/employee_profile.dart';
import 'package:arsita_mobile/ui/account/account_strings.dart';
import 'package:arsita_mobile/ui/account/widgets/account_action_tile.dart';
import 'package:arsita_mobile/ui/account/widgets/account_overlay.dart';
import 'package:arsita_mobile/ui/core/themes/app_colors.dart';
import 'package:arsita_mobile/ui/core/themes/app_theme.dart';
import 'package:arsita_mobile/ui/core/widgets/arsita_overlay_page.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../testing/fakes/fake_pin_repository.dart';
import '../../../testing/fakes/fake_profile_repository.dart';
import '../../../testing/fakes/fake_session_repository.dart';
import '../../../testing/fakes/fake_simrs_repository.dart';

Future<void> _pump(
  WidgetTester tester, {
  required FakeProfileRepository profile,
  required FakeSessionRepository session,
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/akun',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('BERANDA')),
        routes: [
          GoRoute(
            path: 'akun',
            pageBuilder: (context, state) => ArsitaOverlayPage.build(
              key: state.pageKey,
              child: const AccountOverlay(),
              barrierColor: AppColors.accountScrim,
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AppConfig>.value(
          value: const AppConfig(useFakeRepositories: true),
        ),
        ChangeNotifierProvider<ProfileRepository>.value(value: profile),
        ChangeNotifierProvider<SessionRepository>.value(value: session),
        Provider<PinRepository>.value(value: FakePinRepository()),
        Provider<SimrsRepository>.value(value: FakeSimrsRepository()),
      ],
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        routerConfig: router,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _employee = EmployeeProfile(
  id: 1,
  name: 'dr. Contoh Pegawai',
  nip: '19900101',
  active: true,
  divisionId: 10,
  divisionName: 'IGD',
  deviceBound: true,
  boundDeviceId: 'FAKE-DEVICE-001',
);

void main() {
  group('Akun menu content (web js/account.js createUi)', () {
    testWidgets('shows the web title, description and four entries in order', (
      tester,
    ) async {
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
      );

      expect(find.text('Pengaturan Akun'), findsOneWidget);
      expect(
        find.text('Kelola profil dan keamanan akun Anda.'),
        findsOneWidget,
      );

      const titles = ['Edit Profil', 'Reset PIN', 'Akses SIMRS', 'Logout'];
      const descriptions = [
        'Perbarui data diri dan kepegawaian',
        'Ubah PIN untuk masuk ke aplikasi',
        'Pindai QR untuk masuk ke SIMRS',
        'Keluar dari akun Anda',
      ];
      final tops = <double>[];
      for (var i = 0; i < titles.length; i++) {
        expect(find.text(titles[i]), findsOneWidget);
        expect(find.text(descriptions[i]), findsOneWidget);
        tops.add(tester.getTopLeft(find.text(titles[i])).dy);
      }
      expect([...tops]..sort(), tops, reason: 'entries must stay in web order');
      expect(find.byType(AccountActionTile), findsNWidgets(4));
    });

    testWidgets('does not show the old Data Pegawai entry or extra lines', (
      tester,
    ) async {
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
      );
      expect(find.text('Data Pegawai'), findsNothing);
      expect(find.textContaining('NIP'), findsNothing);
      expect(find.textContaining('ID Perangkat'), findsNothing);
    });

    testWidgets('shows the employee name above the entries', (tester) async {
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
      );
      final name = tester.getTopLeft(find.text('dr. Contoh Pegawai')).dy;
      expect(name, lessThan(tester.getTopLeft(find.text('Edit Profil')).dy));
      expect(
        name,
        greaterThan(tester.getTopLeft(find.text('Pengaturan Akun')).dy),
      );
    });

    testWidgets('falls back to "Akun Pegawai" without a profile', (
      tester,
    ) async {
      final profile = FakeProfileRepository()
        ..nextResult = Result.error(Exception('offline'));
      await _pump(tester, profile: profile, session: FakeSessionRepository());
      expect(find.text('Akun Pegawai'), findsOneWidget);
    });
  });

  group('Akun menu look (web css/account.css, phone values)', () {
    testWidgets('logout row is solid brown, the others use the gradient', (
      tester,
    ) async {
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
      );
      BoxDecoration decorationOf(String title) {
        final ink = tester.widget<Ink>(
          find.descendant(
            of: find.ancestor(
              of: find.text(title),
              matching: find.byType(AccountActionTile),
            ),
            matching: find.byType(Ink),
          ),
        );
        return ink.decoration! as BoxDecoration;
      }

      expect(decorationOf('Edit Profil').gradient, AppColors.primaryGradient);
      expect(decorationOf('Reset PIN').gradient, AppColors.primaryGradient);
      expect(decorationOf('Akses SIMRS').gradient, AppColors.primaryGradient);
      expect(decorationOf('Logout').gradient, isNull);
      expect(decorationOf('Logout').color, AppColors.primary);
    });

    testWidgets('logout sits 20 below Akses SIMRS, other rows 12 apart', (
      tester,
    ) async {
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
      );
      Rect tile(String title) => tester.getRect(
        find.ancestor(
          of: find.text(title),
          matching: find.byType(AccountActionTile),
        ),
      );
      expect(tile('Reset PIN').top - tile('Edit Profil').bottom, 12);
      expect(tile('Akses SIMRS').top - tile('Reset PIN').bottom, 12);
      expect(tile('Logout').top - tile('Akses SIMRS').bottom, 20);
    });

    testWidgets('uses the account scrim behind the dialog', (tester) async {
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
      );
      final barrier = tester.widget<ModalBarrier>(
        find.byType(ModalBarrier).last,
      );
      expect(barrier.color, AppColors.accountScrim);
    });

    testWidgets('dialog is at most 440 wide and 12 from the screen edge', (
      tester,
    ) async {
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
      );
      final header = tester.getRect(find.text('Pengaturan Akun'));
      expect(header.left, greaterThanOrEqualTo(12));

      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
        size: const Size(900, 900),
      );
      final tile = tester.getRect(find.byType(AccountActionTile).first);
      expect(tile.width, lessThanOrEqualTo(440));
    });
  });

  group('Akun menu behaviour', () {
    testWidgets('the close button returns to Beranda', (tester) async {
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
      );
      await tester.tap(find.text('×'));
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan Akun'), findsNothing);
    });

    testWidgets('Logout asks first and Batal keeps the session', (
      tester,
    ) async {
      final session = FakeSessionRepository();
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: session,
      );
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Konfirmasi Logout'), findsOneWidget);
      expect(find.text('Anda akan keluar dari akun ini.'), findsOneWidget);
      // "Batal" is above "Ya, Logout" (web reverseButtons).
      expect(
        tester.getTopLeft(find.text('Batal')).dy,
        lessThan(tester.getTopLeft(find.text('Ya, Logout')).dy),
      );

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(session.logoutCalls, 0);
      expect(find.text('Pengaturan Akun'), findsOneWidget);
    });

    testWidgets('"Ya, Logout" signs out and clears the profile', (
      tester,
    ) async {
      final session = FakeSessionRepository();
      final profile = FakeProfileRepository(initialProfile: _employee);
      await _pump(tester, profile: profile, session: session);

      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ya, Logout'));
      await tester.pumpAndSettle();

      expect(session.logoutCalls, 1);
      expect(profile.profile, isNull);
    });

    testWidgets('Edit Profil, Reset PIN and Akses SIMRS open real dialogs', (
      tester,
    ) async {
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
      );

      await tester.tap(find.text('Edit Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Data Diri'), findsWidgets);
      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reset PIN'));
      await tester.pumpAndSettle();
      expect(find.text('PIN Lama'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Akses SIMRS'));
      await tester.pumpAndSettle();
      expect(find.text('Masuk ke SIMRS'), findsOneWidget);
      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan Akun'), findsOneWidget);
    });

    testWidgets(
      'Foto Profil picker button opens the real source chooser dialog',
      (tester) async {
        await _pump(
          tester,
          profile: FakeProfileRepository(initialProfile: _employee),
          session: FakeSessionRepository(),
        );

        await tester.tap(find.text('Edit Profil'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AccountStrings.tabFotoProfil));
        await tester.pumpAndSettle();

        await tester.tap(find.text(AccountStrings.photoPick));
        await tester.pumpAndSettle();

        expect(find.text(AccountStrings.photoSourceTitle), findsOneWidget);
        expect(find.text(AccountStrings.photoSourceCamera), findsOneWidget);
        expect(find.text(AccountStrings.photoSourceGallery), findsOneWidget);
        expect(find.text(AccountStrings.photoPickerPending), findsNothing);
      },
    );
  });

  group('Akun menu accessibility and small screens', () {
    testWidgets('every row and the close button are real buttons with names', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
      );
      final label = find.bySemanticsLabel(
        'Reset PIN, Ubah PIN untuk masuk ke aplikasi',
      );
      expect(label, findsOneWidget);
      expect(
        tester.getSemantics(label).hasFlag(SemanticsFlag.isButton),
        isTrue,
      );
      expect(find.bySemanticsLabel('Tutup Pengaturan Akun'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('meets tap target and label guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('fits 320x568 at text scale 1.3 and scrolls instead', (
      tester,
    ) async {
      await _pump(
        tester,
        profile: FakeProfileRepository(initialProfile: _employee),
        session: FakeSessionRepository(),
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      // The last row can be reached by scrolling.
      await tester.dragUntilVisible(
        find.text('Keluar dari akun Anda'),
        find.byType(SingleChildScrollView),
        const Offset(0, -80),
      );
      expect(find.text('Keluar dari akun Anda'), findsOneWidget);
    });

    testWidgets('a long name wraps instead of overflowing', (tester) async {
      await _pump(
        tester,
        profile: FakeProfileRepository(
          initialProfile: const EmployeeProfile(
            id: 2,
            name:
                'dr. Nama Panjang Sekali Dengan Gelar Lengkap Spesialis Penyakit Dalam Konsultan',
            nip: '1',
            active: true,
            divisionId: 1,
            divisionName: 'IGD',
            deviceBound: false,
          ),
        ),
        session: FakeSessionRepository(),
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
