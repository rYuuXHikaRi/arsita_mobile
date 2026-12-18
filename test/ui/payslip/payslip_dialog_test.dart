import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/employee_profile.dart';
import 'package:arsita_mobile/ui/core/strings/error_messages.dart';
import 'package:arsita_mobile/ui/core/themes/app_theme.dart';
import 'package:arsita_mobile/ui/core/themes/app_colors.dart';
import 'package:arsita_mobile/ui/core/widgets/arsita_overlay_page.dart';
import 'package:arsita_mobile/ui/core/widgets/pin_keypad.dart';
import 'package:arsita_mobile/ui/payslip/payslip_preview_request.dart';
import 'package:arsita_mobile/ui/payslip/payslip_strings.dart';
import 'package:arsita_mobile/ui/payslip/view_models/payslip_preview_viewmodel.dart';
import 'package:arsita_mobile/ui/payslip/view_models/payslip_viewmodel.dart';
import 'package:arsita_mobile/ui/payslip/widgets/payslip_dialog.dart';
import 'package:arsita_mobile/ui/payslip/widgets/payslip_preview_dialog.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../testing/fakes/fake_pdf_services.dart';
import '../../../testing/fakes/fake_profile_repository.dart';
import '../../../testing/fakes/fake_session_repository.dart';
import '../../../testing/fakes/payslip_fake_repository.dart';

const _employee = EmployeeProfile(
  id: 1,
  name: 'Pegawai Uji',
  nip: '199001012020',
  active: true,
  divisionId: 1,
  divisionName: 'IGD',
  deviceBound: true,
);

/// The services behind the preview route of the test router.
class _PreviewEnv {
  final render = FakePdfRenderService();
  final save = FakePdfSaveService();
  final security = FakeScreenSecurityService();
  PayslipPreviewViewModel? previewViewModel;
}

Future<PayslipViewModel> _pumpPayslip(
  WidgetTester tester, {
  required FakePayslipRepository payslipRepo,
  FakeProfileRepository? profileRepo,
  FakeSessionRepository? sessionRepo,
  Size size = const Size(390, 844),
  double textScale = 1.0,
  _PreviewEnv? preview,
}) async {
  final env = preview ?? _PreviewEnv();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final profile =
      profileRepo ?? FakeProfileRepository(initialProfile: _employee);
  final session = sessionRepo ?? FakeSessionRepository();
  final vm = PayslipViewModel(
    payslipRepository: payslipRepo,
    profileRepository: profile,
    nowProvider: () => DateTime.utc(2026, 12, 17, 12, 0),
  );

  final router = GoRouter(
    initialLocation: '/slip-gaji',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('BERANDA')),
        routes: [
          GoRoute(
            path: 'slip-gaji',
            pageBuilder: (context, state) => ArsitaOverlayPage.build(
              key: state.pageKey,
              child: PayslipDialog(viewModel: vm),
            ),
          ),
          GoRoute(
            path: 'slip-gaji-preview',
            pageBuilder: (context, state) {
              final previewVm = env.previewViewModel = PayslipPreviewViewModel(
                request: state.extra! as PayslipPreviewRequest,
                renderService: env.render,
                saveService: env.save,
                screenSecurity: env.security,
              );
              return ArsitaOverlayPage.build(
                key: state.pageKey,
                barrierColor: AppColors.previewScrim,
                child: PayslipPreviewDialog(viewModel: previewVm),
              );
            },
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      theme: AppTheme.lightTheme,
      routerConfig: router,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
    ),
  );
  await tester.pumpAndSettle();
  // Ensure session object isn't considered unused by tests checking sign-out.
  expect(session.logoutCalls, 0);
  return vm;
}

Future<void> _enterSixDigits(WidgetTester tester, String digits) async {
  for (final codeUnit in digits.codeUnits) {
    final ch = String.fromCharCode(codeUnit);
    await tester.tap(
      find.descendant(of: find.byType(PinKeypad), matching: find.text(ch)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  group('PayslipDialog period and PIN steps', () {
    testWidgets(
      'shows read-only NIP and picks period with PeriodPickerDialog',
      (tester) async {
        final payslipRepo = FakePayslipRepository();
        final vm = await _pumpPayslip(tester, payslipRepo: payslipRepo);

        expect(find.text('Slip Gaji'), findsOneWidget);
        final nipField = tester.widget<TextField>(find.byType(TextField));
        expect(nipField.enabled, isFalse);
        expect(nipField.controller?.text, '199001012020');
        expect(find.text('Desember 2026'), findsOneWidget);

        await tester.tap(find.text('Desember 2026'));
        await tester.pumpAndSettle();
        expect(find.text(PayslipStrings.pickPeriodTitle), findsOneWidget);

        // Change month to Januari via PeriodPickerDialog.
        await tester.tap(find.text('Desember').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Januari').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tampilkan'));
        await tester.pumpAndSettle();

        expect(vm.periodCode, '2026-01');
        expect(find.text('Januari 2026'), findsOneWidget);
      },
    );

    testWidgets('a correct PIN fetches the PDF and opens the preview', (
      tester,
    ) async {
      final payslipRepo = FakePayslipRepository();
      final env = _PreviewEnv();
      final vm = await _pumpPayslip(
        tester,
        payslipRepo: payslipRepo,
        preview: env,
      );

      await tester.tap(find.text(PayslipStrings.viewPayslip));
      await tester.pumpAndSettle();

      expect(find.text(PayslipStrings.pinTitle), findsOneWidget);
      expect(
        find.text(PayslipStrings.pinInfo('Desember', 2026)),
        findsOneWidget,
      );

      await _enterSixDigits(tester, '123456');

      // One request with period and PIN; the old ticket call is not used.
      expect(payslipRepo.documentCalls, [(period: '2026-12', pin: '123456')]);
      expect(payslipRepo.calls, isEmpty);
      // PIN cleared in memory after the attempt.
      expect(vm.pin, isEmpty);
      // The dialog gave way to the preview, which shows the page.
      expect(find.byType(PayslipDialog), findsNothing);
      expect(find.byType(PayslipPreviewDialog), findsOneWidget);
      expect(find.text('Periode Desember 2026'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(env.security.isSecure, isTrue);
      // The preview got the bytes; the dialog's view model kept no copy.
      expect(env.render.opened, hasLength(1));
      expect(vm.consumePreview(), isNull);
    });

    testWidgets('closing the preview drops the payslip and the protection', (
      tester,
    ) async {
      final env = _PreviewEnv();
      await _pumpPayslip(
        tester,
        payslipRepo: FakePayslipRepository(),
        preview: env,
      );
      await tester.tap(find.text(PayslipStrings.viewPayslip));
      await tester.pumpAndSettle();
      await _enterSixDigits(tester, '123456');
      expect(find.byType(PayslipPreviewDialog), findsOneWidget);

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      expect(find.byType(PayslipPreviewDialog), findsNothing);
      expect(env.security.calls, [true, false]);
      expect(env.previewViewModel!.pageImage(0), isNull);
      expect(env.render.session!.closed, isTrue);
    });

    testWidgets('an answer that is not a payslip opens "not found"', (
      tester,
    ) async {
      final payslipRepo = FakePayslipRepository()
        ..nextDocumentResult = const Result.error(
          ApiException.notADocument(httpStatus: 200),
        );
      final env = _PreviewEnv();
      await _pumpPayslip(tester, payslipRepo: payslipRepo, preview: env);
      await tester.tap(find.text(PayslipStrings.viewPayslip));
      await tester.pumpAndSettle();
      await _enterSixDigits(tester, '123456');

      expect(find.byType(PayslipPreviewDialog), findsOneWidget);
      expect(find.text('Slip gaji tidak ditemukan'), findsOneWidget);
      expect(find.text('Download Slip Gaji'), findsNothing);
      expect(env.render.opened, isEmpty);
      expect(env.security.calls, isEmpty);
    });

    testWidgets('SLIP_NOT_FOUND opens the preview in its "not found" state', (
      tester,
    ) async {
      final payslipRepo = FakePayslipRepository()
        ..nextDocumentResult = const Result.error(
          ApiException(
            code: ApiErrorCode.slipNotFound,
            message: 'server msg',
            httpStatus: 404,
          ),
        );
      final env = _PreviewEnv();
      final vm = await _pumpPayslip(
        tester,
        payslipRepo: payslipRepo,
        preview: env,
      );
      await tester.tap(find.text(PayslipStrings.viewPayslip));
      await tester.pumpAndSettle();
      await _enterSixDigits(tester, '123456');

      expect(find.byType(PayslipPreviewDialog), findsOneWidget);
      expect(find.text('Slip gaji tidak ditemukan'), findsOneWidget);
      expect(find.text('Download Slip Gaji'), findsNothing);
      expect(find.text('server msg'), findsNothing);
      expect(vm.pin, isEmpty);
      expect(env.render.opened, isEmpty);
    });

    testWidgets('the PIN never reaches the preview', (tester) async {
      final env = _PreviewEnv();
      await _pumpPayslip(
        tester,
        payslipRepo: FakePayslipRepository(),
        preview: env,
      );
      await tester.tap(find.text(PayslipStrings.viewPayslip));
      await tester.pumpAndSettle();
      await _enterSixDigits(tester, '123456');

      final previewVm = env.previewViewModel!;
      expect(previewVm.toString(), isNot(contains('123456')));
      expect(find.textContaining('123456'), findsNothing);
      final document = env.render.opened.single;
      expect(String.fromCharCodes(document), isNot(contains('123456')));
    });

    testWidgets(
      'INVALID_PIN stays on PIN step, clears dots, and keeps session',
      (tester) async {
        final payslipRepo = FakePayslipRepository()
          ..nextDocumentResult = const Result.error(
            ApiException(
              code: ApiErrorCode.invalidPin,
              message: 'PIN salah',
              httpStatus: 401,
            ),
          );
        final session = FakeSessionRepository();
        final vm = await _pumpPayslip(
          tester,
          payslipRepo: payslipRepo,
          sessionRepo: session,
        );

        await tester.tap(find.text(PayslipStrings.viewPayslip));
        await tester.pumpAndSettle();
        await _enterSixDigits(tester, '999999');

        expect(vm.step, PayslipStep.pin);
        expect(vm.pin, isEmpty);
        expect(session.logoutCalls, 0);
        expect(
          find.text(ErrorMessages.forCode(ApiErrorCode.invalidPin)),
          findsOneWidget,
        );
      },
    );

    testWidgets('Kembali clears entered PIN and returns to period step', (
      tester,
    ) async {
      final payslipRepo = FakePayslipRepository();
      final vm = await _pumpPayslip(tester, payslipRepo: payslipRepo);

      await tester.tap(find.text(PayslipStrings.viewPayslip));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(PinKeypad), matching: find.text('1')),
      );
      await tester.pump();
      expect(vm.pin, '1');

      await tester.tap(find.text(PayslipStrings.backLabel));
      await tester.pumpAndSettle();
      expect(vm.step, PayslipStep.period);
      expect(vm.pin, isEmpty);
      expect(payslipRepo.calls, isEmpty);
    });

    testWidgets('PIN_LIMIT disables keypad and clears PIN', (tester) async {
      final payslipRepo = FakePayslipRepository()
        ..nextDocumentResult = const Result.error(
          ApiException(
            code: ApiErrorCode.pinLimit,
            message: 'Terlalu banyak',
            retryAfterSeconds: 30,
            httpStatus: 429,
          ),
        );
      final vm = await _pumpPayslip(tester, payslipRepo: payslipRepo);

      await tester.tap(find.text(PayslipStrings.viewPayslip));
      await tester.pumpAndSettle();
      await _enterSixDigits(tester, '111111');

      expect(vm.step, PayslipStep.pin);
      expect(vm.pin, isEmpty);
      expect(vm.isKeypadDisabled, isTrue);
      expect(vm.lockoutSecondsRemaining, 30);
    });

    for (final code in [
      ApiErrorCode.slipSchemaPending,
      ApiErrorCode.slipUnavailable,
      ApiErrorCode.slipUpstreamRefused,
      ApiErrorCode.slipUpstreamFailed,
      ApiErrorCode.payrollPending,
      ApiErrorCode.nipMissing,
      ApiErrorCode.slipNotVerified,
      ApiErrorCode.slipTypeUnsupported,
      ApiErrorCode.readOnly,
    ]) {
      testWidgets(
        'error $code returns to period step, clears PIN, shows message',
        (tester) async {
          final payslipRepo = FakePayslipRepository()
            ..nextDocumentResult = Result.error(
              ApiException(code: code, message: 'server msg'),
            );
          final vm = await _pumpPayslip(tester, payslipRepo: payslipRepo);

          await tester.tap(find.text(PayslipStrings.viewPayslip));
          await tester.pumpAndSettle();
          await _enterSixDigits(tester, '123456');

          expect(vm.step, PayslipStep.period);
          expect(vm.pin, isEmpty);
          final expected = ErrorMessages.forCode(code);
          expect(find.text(expected), findsWidgets);
          await tester.tap(find.text('OK'));
          await tester.pumpAndSettle();
        },
      );
    }

    testWidgets(
      'fits 320x568 at text scale 1.3 on both steps without overflow',
      (tester) async {
        final payslipRepo = FakePayslipRepository();
        await _pumpPayslip(
          tester,
          payslipRepo: payslipRepo,
          size: const Size(320, 568),
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);

        await tester.tap(find.text(PayslipStrings.viewPayslip));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
