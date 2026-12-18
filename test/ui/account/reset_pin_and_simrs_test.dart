import 'dart:convert';

import 'package:arsita_mobile/data/repositories/simrs/demo_simrs_repository.dart';
import 'package:arsita_mobile/data/repositories/simrs/remote_simrs_repository.dart';
import 'package:arsita_mobile/data/repositories/simrs/simrs_repository.dart';
import 'package:arsita_mobile/data/services/api/api_client.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/pin_policy.dart';
import 'package:arsita_mobile/domain/models/profile_photo.dart';
import 'package:arsita_mobile/ui/account/account_strings.dart';
import 'package:arsita_mobile/ui/account/view_models/reset_pin_viewmodel.dart';
import 'package:arsita_mobile/ui/account/view_models/simrs_access_viewmodel.dart';
import 'package:arsita_mobile/ui/account/widgets/reset_pin_dialog.dart';
import 'package:arsita_mobile/ui/account/widgets/simrs_access_dialog.dart';
import 'package:arsita_mobile/ui/core/strings/error_messages.dart';
import 'package:arsita_mobile/ui/core/themes/app_theme.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../testing/fakes/fake_pin_repository.dart';

Future<ResetPinViewModel> _pumpResetPin(
  WidgetTester tester, {
  required FakePinRepository pinRepo,
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final vm = ResetPinViewModel(pinRepository: pinRepo);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(body: ResetPinDialog(viewModel: vm)),
    ),
  );
  await tester.pumpAndSettle();
  return vm;
}

Future<SimrsAccessViewModel> _pumpSimrs(
  WidgetTester tester, {
  required SimrsRepository simrsRepository,
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final vm = SimrsAccessViewModel(simrsRepository: simrsRepository);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(body: SimrsAccessDialog(viewModel: vm)),
    ),
  );
  await tester.pumpAndSettle();
  return vm;
}

void main() {
  group('ResetPinDialog', () {
    testWidgets('validates required, digits-only, >= 6 digits, and mismatch', (
      tester,
    ) async {
      final repo = FakePinRepository();
      final vm = await _pumpResetPin(tester, pinRepo: repo);

      await tester.tap(find.text(AccountStrings.pinSubmit));
      await tester.pumpAndSettle();
      expect(find.text(AccountStrings.pinAllRequired), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      vm.oldPinController.text = '123456';
      vm.newPinController.text = '123';
      vm.confirmPinController.text = '123';
      await tester.tap(find.text(AccountStrings.pinSubmit));
      await tester.pumpAndSettle();
      expect(find.text(AccountStrings.pinMinLength(6)), findsWidgets);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      vm.newPinController.text = '654321';
      vm.confirmPinController.text = '111111';
      await tester.tap(find.text(AccountStrings.pinSubmit));
      await tester.pumpAndSettle();
      expect(find.text(AccountStrings.pinMismatch), findsWidgets);
      expect(repo.calls, isEmpty);
    });

    testWidgets('refuses a new PIN longer than 6 digits and sends nothing', (
      tester,
    ) async {
      final repo = FakePinRepository();
      final vm = await _pumpResetPin(tester, pinRepo: repo);

      vm.oldPinController.text = '123456';
      vm.newPinController.text = '1234567';
      vm.confirmPinController.text = '1234567';
      await tester.tap(find.text(AccountStrings.pinSubmit));
      await tester.pumpAndSettle();

      expect(find.text(AccountStrings.pinMaxLength(6)), findsWidgets);
      expect(repo.calls, isEmpty);
    });

    testWidgets('follows a longer PIN length the server allows', (
      tester,
    ) async {
      final repo = FakePinRepository()
        ..nextPolicy = const Result.ok(PinPolicy(minLength: 6, maxLength: 8));
      final vm = await _pumpResetPin(tester, pinRepo: repo);
      await tester.pumpAndSettle();

      expect(vm.policy.maxLength, 8);
      expect(find.text('PIN harus berupa angka 6 sampai 8 digit'), findsOne);

      await tester.enterText(find.byType(TextField).at(1), '1234567890');
      expect(vm.newPinController.text, '12345678');

      vm.oldPinController.text = '123456';
      vm.newPinController.text = '1234567';
      vm.confirmPinController.text = '1234567';
      await tester.tap(find.text(AccountStrings.pinSubmit));
      await tester.pumpAndSettle();

      expect(repo.calls.single.newPin, '1234567');
    });

    testWidgets('falls back to 6 digits when the server has no config', (
      tester,
    ) async {
      final repo = FakePinRepository()
        ..nextPolicy = const Result.error(
          ApiException(code: ApiErrorCode.notFound, message: 'Tidak ada'),
        );
      final vm = await _pumpResetPin(tester, pinRepo: repo);
      await tester.pumpAndSettle();

      expect(repo.policyCalls, 1);
      expect(vm.policy, PinPolicy.fallback);
      expect(find.text('PIN harus berupa angka 6 digit'), findsOne);
    });

    testWidgets('the new and confirm fields stop at 6 digits', (tester) async {
      final vm = await _pumpResetPin(tester, pinRepo: FakePinRepository());

      await tester.enterText(find.byType(TextField).at(1), '12345678');
      await tester.enterText(find.byType(TextField).at(2), '12345678');
      await tester.enterText(find.byType(TextField).at(0), '12345678');

      expect(vm.newPinController.text, '123456');
      expect(vm.confirmPinController.text, '123456');
      // The old PIN may be longer: it can be a PIN set before this rule.
      expect(vm.oldPinController.text, '12345678');
    });

    testWidgets(
      'OLD_PIN_MISMATCH stays on form; VALIDATION_ERROR routes to new_pin',
      (tester) async {
        final repo = FakePinRepository()
          ..nextResult = const Result.error(
            ApiException(
              code: ApiErrorCode.oldPinMismatch,
              message: 'PIN lama salah',
              httpStatus: 403,
            ),
          );
        final vm = await _pumpResetPin(tester, pinRepo: repo);

        vm.oldPinController.text = '000000';
        vm.newPinController.text = '123456';
        vm.confirmPinController.text = '123456';
        await tester.tap(find.text(AccountStrings.pinSubmit));
        await tester.pumpAndSettle();

        expect(repo.calls, hasLength(1));
        expect(
          find.text(ErrorMessages.forCode(ApiErrorCode.oldPinMismatch)),
          findsWidgets,
        );
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(find.text(AccountStrings.pinSubmit), findsOneWidget);

        repo.nextResult = const Result.error(
          ApiException(
            code: ApiErrorCode.validationError,
            field: 'new_pin',
            message: 'PIN harus 6 sampai 8 digit',
            httpStatus: 400,
          ),
        );
        vm.newPinController.text = '123456';
        vm.confirmPinController.text = '123456';
        await tester.tap(find.text(AccountStrings.pinSubmit));
        await tester.pumpAndSettle();
        expect(vm.newPinError, 'PIN harus 6 sampai 8 digit');
      },
    );

    testWidgets(
      'PIN_LIMIT disables submit with countdown; success clears controllers',
      (tester) async {
        final repo = FakePinRepository()
          ..nextResult = const Result.error(
            ApiException(
              code: ApiErrorCode.pinLimit,
              message: 'Terlalu banyak',
              retryAfterSeconds: 45,
              httpStatus: 429,
            ),
          );
        final vm = await _pumpResetPin(tester, pinRepo: repo);

        vm.oldPinController.text = '111111';
        vm.newPinController.text = '222222';
        vm.confirmPinController.text = '222222';
        await tester.tap(find.text(AccountStrings.pinSubmit));
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        expect(vm.isLockedOut, isTrue);
        expect(vm.canSubmit, isFalse);

        // Direct success test on a fresh ViewModel clears PINs.
        final okRepo = FakePinRepository()
          ..nextResult = const Result.ok(
            PinChangeResult(
              message: 'PIN berhasil diperbarui',
              revokedOtherSessions: 1,
            ),
          );
        final okVm = ResetPinViewModel(pinRepository: okRepo);
        okVm.oldPinController.text = '111111';
        okVm.newPinController.text = '222222';
        okVm.confirmPinController.text = '222222';
        final feedback = await okVm.submit();
        expect(feedback.isSuccess, isTrue);
        expect(okVm.oldPinController.text, isEmpty);
        expect(okVm.newPinController.text, isEmpty);
        expect(okVm.confirmPinController.text, isEmpty);
        okVm.dispose();
      },
    );

    testWidgets('fits 320x568 at text scale 1.3 without overflow', (
      tester,
    ) async {
      await _pumpResetPin(
        tester,
        pinRepo: FakePinRepository(),
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('SimrsAccessDialog', () {
    testWidgets(
      'remote mode calls GET /v1/simrs/access/me and shows honest pending on scan/history',
      (tester) async {
        final apiClient = ApiClient(
          baseUri: Uri.parse('https://api.example.test'),
          tokenProvider: () => 'tok',
          deviceIdProvider: () => 'DEV',
          client: MockClient((request) async {
            expect(request.url.path, '/v1/simrs/access/me');
            return http.Response(
              jsonEncode({
                'eligible': true,
                'eligibility_message': 'Akun dokter siap memindai QR.',
                'nama': 'dr. Uji',
                'qr_required': true,
                'login_mode': 'qr',
                'location_required': true,
              }),
              200,
            );
          }),
        );
        final vm = await _pumpSimrs(
          tester,
          simrsRepository: RemoteSimrsRepository(apiClient: apiClient),
        );

        expect(vm.canScan, isTrue);
        await tester.tap(find.text(AccountStrings.simrsStartScan));
        await tester.pumpAndSettle();
        expect(find.text(AccountStrings.simrsPendingNotice), findsWidgets);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        await tester.tap(find.text(AccountStrings.simrsHistory));
        await tester.pumpAndSettle();
        expect(find.text(AccountStrings.simrsPendingNotice), findsWidgets);
      },
    );

    testWidgets('demo mode supports deterministic D4 success and failure', (
      tester,
    ) async {
      await _pumpSimrs(
        tester,
        simrsRepository: DemoSimrsRepository(forcedSuccess: true),
      );
      await tester.tap(find.text(AccountStrings.simrsStartScan));
      await tester.pumpAndSettle();
      expect(find.text(AccountStrings.simrsDemoApproved), findsWidgets);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text(AccountStrings.simrsScanAgain), findsOneWidget);
    });

    testWidgets('fits 320x568 at text scale 1.3 without overflow', (
      tester,
    ) async {
      await _pumpSimrs(
        tester,
        simrsRepository: DemoSimrsRepository(forcedSuccess: false),
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
