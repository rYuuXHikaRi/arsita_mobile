import 'dart:async';

import 'package:arsita_mobile/config/dependencies.dart';
import 'package:arsita_mobile/config/feature_providers/leave_providers.dart';
import 'package:arsita_mobile/data/repositories/leave/leave_repository.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/leave.dart';
import 'package:arsita_mobile/routing/feature_routes/leave_routes.dart';
import 'package:arsita_mobile/routing/routes.dart';
import 'package:arsita_mobile/ui/core/strings/app_strings.dart';
import 'package:arsita_mobile/ui/core/strings/error_messages.dart';
import 'package:arsita_mobile/ui/core/themes/app_theme.dart';
import 'package:arsita_mobile/ui/core/widgets/arsita_dialog.dart';
import 'package:arsita_mobile/ui/leave/leave_strings.dart';
import 'package:arsita_mobile/ui/leave/view_models/leave_viewmodel.dart';
import 'package:arsita_mobile/ui/leave/widgets/pengajuan_overlay.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../testing/fakes/fake_leave_repository.dart';

class _ControlledSubmitRepo extends FakeLeaveRepository {
  _ControlledSubmitRepo({super.initialTypes});

  final Completer<Result<LeaveSubmitResult>> completer =
      Completer<Result<LeaveSubmitResult>>();

  @override
  Future<Result<LeaveSubmitResult>> submit(LeaveSubmission submission) {
    submitCalls++;
    submissions.add(submission);
    return completer.future;
  }
}

Widget _buildRoutedApp({
  required FakeLeaveRepository leaveRepo,
  ServerClock? clock,
}) {
  final effectiveClock =
      clock ??
      (ServerClock()..syncFromHttpDateHeader('Mon, 14 Dec 2026 01:00:00 GMT'));
  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, _) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => context.go(Routes.pengajuan),
              child: const Text('Buka Pengajuan'),
            ),
          ),
        ),
        routes: [...leaveOverlayRoutes()],
      ),
    ],
  );

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ServerClock>.value(value: effectiveClock),
      Provider<LeaveRepository>.value(value: leaveRepo),
    ],
    child: MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
  );
}

void main() {
  group('PengajuanOverlay and leave routes', () {
    testWidgets(
      'leaveOverlayRoutes opens chooser with Cuti / Izin, Manual, and Batal',
      (tester) async {
        final repo = FakeLeaveRepository();
        await tester.pumpWidget(_buildRoutedApp(leaveRepo: repo));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Pengajuan'));
        await tester.pumpAndSettle();

        expect(find.byType(PengajuanOverlay), findsOneWidget);
        expect(find.text(LeaveStrings.chooserTitle), findsOneWidget);
        expect(find.text(LeaveStrings.chooseCuti), findsOneWidget);
        expect(find.text(LeaveStrings.chooseManual), findsOneWidget);
        expect(find.text(AppStrings.cancel), findsOneWidget);

        await tester.tap(find.text(AppStrings.cancel));
        await tester.pumpAndSettle();
        expect(find.byType(PengajuanOverlay), findsNothing);
      },
    );

    testWidgets(
      'Manual info dialog renders guidance without sending requests',
      (tester) async {
        final repo = FakeLeaveRepository();
        await tester.pumpWidget(_buildRoutedApp(leaveRepo: repo));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Pengajuan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(LeaveStrings.chooseManual));
        await tester.pumpAndSettle();

        expect(find.text(LeaveStrings.manualTitle), findsOneWidget);
        expect(find.text(LeaveStrings.manualHeadline), findsOneWidget);
        expect(
          find.textContaining(LeaveStrings.manualHelpAdmin),
          findsOneWidget,
        );
        expect(repo.typesCalls, 0);
        expect(repo.submitCalls, 0);
        expect(repo.listCalls, 0);

        await tester.tap(find.text(AppStrings.close));
        await tester.pumpAndSettle();
        expect(find.byType(PengajuanOverlay), findsNothing);
      },
    );

    testWidgets('double tapping Ajukan while sending submits only once', (
      tester,
    ) async {
      final repo = _ControlledSubmitRepo(
        initialTypes: const ['Tahunan', 'Dinas Luar'],
      );
      final clock = ServerClock()
        ..syncFromHttpDateHeader('Mon, 14 Dec 2026 01:00:00 GMT');
      final vm = LeaveViewModel(leaveRepository: repo, serverClock: clock);

      await vm.openCutiForm();
      vm.setType('Dinas Luar');
      vm.setStartDate(DateTime(2026, 12, 21));
      vm.setEndDate(DateTime(2026, 12, 22));
      vm.setReason('Kunjungan dinas');

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: PengajuanOverlay(viewModel: vm)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dinas Luar'), findsOneWidget);

      await tester.ensureVisible(find.text(LeaveStrings.submitButton));
      await tester.tap(find.text(LeaveStrings.submitButton));
      await tester.pump();

      expect(find.text(LeaveStrings.submittingLabel), findsOneWidget);
      expect(repo.submitCalls, 1);

      await tester.tap(find.text(LeaveStrings.submittingLabel));
      await tester.pump();
      expect(repo.submitCalls, 1);

      repo.completer.complete(
        const Result.ok(
          LeaveSubmitResult(id: 50, status: LeaveStatus.menunggu),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(vm.step, LeaveStep.history);
    });

    testWidgets(
      'history renders statuses, empty/error states, long reason detail, and cancel flow',
      (tester) async {
        const longReason =
            'Menghadiri kegiatan keluarga besar di luar kota selama beberapa hari berturut-turut dan perlu koordinasi jadwal piket.';
        final pending = LeaveRequest(
          id: 1,
          type: 'Izin',
          startDate: '2026-12-21',
          endDate: '2026-12-22',
          reason: longReason,
          status: LeaveStatus.menunggu,
          statusText: 'Menunggu',
          rejectionReason: null,
          createdAt: DateTime.utc(2026, 12, 14),
        );
        final rejected = LeaveRequest(
          id: 2,
          type: 'Tahunan',
          startDate: '2026-10-12',
          endDate: '2026-10-14',
          reason: 'Liburan',
          status: LeaveStatus.ditolak,
          statusText: 'Ditolak',
          rejectionReason: 'Jadwal jaga penuh',
          createdAt: DateTime.utc(2026, 10, 1),
        );
        final cancelled = LeaveRequest(
          id: 3,
          type: 'Sakit',
          startDate: '2026-09-01',
          endDate: '2026-09-02',
          reason: 'Flu',
          status: LeaveStatus.dibatalkan,
          statusText: 'Dibatalkan',
          rejectionReason: null,
          createdAt: DateTime.utc(2026, 9, 1),
        );

        final repo = FakeLeaveRepository(
          initialRequests: [pending, rejected, cancelled],
        )..nextListResult = const Result.error(ApiException.offline());

        await tester.pumpWidget(_buildRoutedApp(leaveRepo: repo));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Pengajuan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(LeaveStrings.chooseCuti));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text(LeaveStrings.viewHistoryButton));
        await tester.tap(find.text(LeaveStrings.viewHistoryButton));
        await tester.pumpAndSettle();

        // Error state with retry
        expect(
          find.text(ErrorMessages.forCode(ApiErrorCode.offline)),
          findsOneWidget,
        );
        repo.nextListResult = null;
        await tester.tap(find.text(AppStrings.retry));
        await tester.pumpAndSettle();

        expect(find.text(LeaveStrings.statusPendingLabel), findsOneWidget);
        expect(find.text('Ditolak'), findsOneWidget);
        expect(find.text('Dibatalkan'), findsOneWidget);

        // Switch year filter to empty year
        await tester.tap(find.text('2026'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2025').last);
        await tester.pumpAndSettle();
        expect(find.text(LeaveStrings.emptyForYear(2025)), findsOneWidget);

        // Switch back to 2026 and inspect rejected detail (no cancel button)
        await tester.tap(find.text('2025'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2026').last);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text(LeaveStrings.detailButton).at(1));
        await tester.tap(find.text(LeaveStrings.detailButton).at(1));
        await tester.pumpAndSettle();
        expect(find.text(LeaveStrings.detailTitle), findsOneWidget);
        expect(find.text('Jadwal jaga penuh'), findsOneWidget);
        expect(find.text(LeaveStrings.cancelRequestButton), findsNothing);

        await tester.tap(find.text(AppStrings.close));
        await tester.pumpAndSettle();

        // Inspect pending detail (long reason + cancel confirmation flow)
        await tester.ensureVisible(find.text(LeaveStrings.detailButton).first);
        await tester.tap(find.text(LeaveStrings.detailButton).first);
        await tester.pumpAndSettle();
        expect(find.text(longReason), findsOneWidget);
        expect(find.text(LeaveStrings.cancelRequestButton), findsOneWidget);

        await tester.tap(find.text(LeaveStrings.cancelRequestButton));
        await tester.pumpAndSettle();
        expect(find.text(LeaveStrings.cancelConfirmTitle), findsOneWidget);
        expect(find.text(AppStrings.cancel), findsOneWidget);

        repo.setRequests([rejected, cancelled]);
        await tester.tap(find.text(LeaveStrings.cancelConfirmAction));
        await tester.pump();
        await tester.pump(const Duration(seconds: 3));

        expect(repo.cancelledIds, [1]);
        expect(find.text(LeaveStrings.historyTitle), findsOneWidget);
        expect(find.text(LeaveStrings.statusPendingLabel), findsNothing);
      },
    );

    testWidgets(
      'renders form without overflow at 320x568 with 1.3x text scale and open keyboard',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        tester.view.viewInsets = const FakeViewPadding(bottom: 240);
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final repo = FakeLeaveRepository();
        await tester.pumpWidget(_buildRoutedApp(leaveRepo: repo));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Pengajuan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(LeaveStrings.chooseCuti));
        await tester.pumpAndSettle();

        expect(find.byType(ArsitaDialog), findsOneWidget);
        expect(find.text(LeaveStrings.formTitle), findsOneWidget);
      },
    );

    test('leaveProvidersDevelopment provides working LeaveRepository', () {
      expect(leaveProvidersDevelopment(), hasLength(1));
      expect(leaveProvidersRemote(), hasLength(1));
      expect(providersDevelopment, isNotEmpty);
    });
  });
}
