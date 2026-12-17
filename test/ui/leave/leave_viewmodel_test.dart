import 'dart:async';

import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/leave.dart';
import 'package:arsita_mobile/ui/core/strings/error_messages.dart';
import 'package:arsita_mobile/ui/leave/leave_strings.dart';
import 'package:arsita_mobile/ui/leave/view_models/leave_viewmodel.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_leave_repository.dart';

class _ControlledLeaveRepository extends FakeLeaveRepository {
  Completer<Result<LeaveSubmitResult>>? pendingSubmit;

  @override
  Future<Result<LeaveSubmitResult>> submit(LeaveSubmission submission) {
    submitCalls++;
    submissions.add(submission);
    final completer = Completer<Result<LeaveSubmitResult>>();
    pendingSubmit = completer;
    return completer.future;
  }
}

LeaveRequest _req({
  required int id,
  String type = 'Tahunan',
  String startDate = '2026-12-19',
  String endDate = '2026-12-20',
  String reason = 'Keperluan keluarga',
  LeaveStatus status = LeaveStatus.menunggu,
  String statusText = 'Menunggu',
  String? rejectionReason,
}) {
  return LeaveRequest(
    id: id,
    type: type,
    startDate: startDate,
    endDate: endDate,
    reason: reason,
    status: status,
    statusText: statusText,
    rejectionReason: rejectionReason,
    createdAt: DateTime.utc(2026, 12, 14),
  );
}

void main() {
  ServerClock fixedClock() {
    final clock = ServerClock();
    clock.syncFromHttpDateHeader('Mon, 14 Dec 2026 01:00:00 GMT');
    return clock;
  }

  group('LeaveViewModel', () {
    test('loads types from server and retries after failure', () async {
      final repo = FakeLeaveRepository(initialTypes: const ['Sakit', 'Izin'])
        ..nextTypesResult = const Result.error(ApiException.offline());
      final vm = LeaveViewModel(
        leaveRepository: repo,
        serverClock: fixedClock(),
      );
      addTearDown(vm.dispose);

      await vm.openCutiForm();
      expect(vm.step, LeaveStep.form);
      expect(vm.leaveTypes, isEmpty);
      expect(vm.typesError, ErrorMessages.forCode(ApiErrorCode.offline));

      repo.nextTypesResult = null;
      await vm.loadTypes();
      expect(vm.typesError, isNull);
      expect(vm.leaveTypes, ['Sakit', 'Izin']);
    });

    test(
      'validates required fields, allows past start, and rejects end < start',
      () async {
        final repo = FakeLeaveRepository();
        final vm = LeaveViewModel(
          leaveRepository: repo,
          serverClock: fixedClock(),
        );
        addTearDown(vm.dispose);

        await vm.openCutiForm();
        expect(await vm.submit(), isFalse);
        expect(vm.typeError, LeaveStrings.validationTypeRequired);
        expect(vm.startDateError, LeaveStrings.validationStartRequired);
        expect(vm.endDateError, LeaveStrings.validationEndRequired);
        expect(vm.reasonError, LeaveStrings.validationReasonRequired);
        expect(repo.submitCalls, 0);

        // Moving start date past an existing end date clears endDate.
        vm.setStartDate(DateTime(2025, 1, 10));
        vm.setEndDate(DateTime(2025, 1, 12));
        vm.setStartDate(DateTime(2025, 1, 15));
        expect(vm.endDate, isNull);

        // Past start date is allowed when end >= start.
        vm.setType('Tahunan');
        vm.setStartDate(DateTime(2025, 1, 10));
        vm.setEndDate(DateTime(2025, 1, 12));
        vm.setReason('  Cuti tertunda  ');
        expect(await vm.submit(), isTrue);
        expect(repo.submitCalls, 1);
        expect(repo.submissions.single.startDate, '2025-01-10');
        expect(repo.submissions.single.endDate, '2025-01-12');
        expect(repo.submissions.single.reason, 'Cuti tertunda');
      },
    );

    test('double tap submits once and never resubmits automatically', () async {
      final repo = _ControlledLeaveRepository();
      final vm = LeaveViewModel(
        leaveRepository: repo,
        serverClock: fixedClock(),
      );
      addTearDown(vm.dispose);

      await vm.openCutiForm();
      vm.setType('Tahunan');
      vm.setStartDate(DateTime(2026, 12, 21));
      vm.setEndDate(DateTime(2026, 12, 22));
      vm.setReason('Libur keluarga');

      final first = vm.submit();
      expect(vm.isSubmitting, isTrue);
      final second = await vm.submit();
      expect(second, isFalse);
      expect(repo.submitCalls, 1);

      repo.pendingSubmit!.complete(
        const Result.ok(
          LeaveSubmitResult(id: 99, status: LeaveStatus.menunggu),
        ),
      );
      expect(await first, isTrue);
      expect(vm.isSubmitting, isFalse);
      expect(vm.step, LeaveStep.history);
      expect(vm.selectedType, isNull);
      expect(vm.startDate, isNull);
      expect(vm.endDate, isNull);
      expect(vm.reason, isEmpty);
      expect(vm.consumeToast(), LeaveStrings.submitSuccessToast);
    });

    test(
      'timeout reloads list, keeps form filled, and tells user to check',
      () async {
        final repo = FakeLeaveRepository()
          ..nextSubmitResult = const Result.error(ApiException.timeout());
        final vm = LeaveViewModel(
          leaveRepository: repo,
          serverClock: fixedClock(),
        );
        addTearDown(vm.dispose);

        await vm.openCutiForm();
        vm.setType('Izin');
        vm.setStartDate(DateTime(2026, 12, 21));
        vm.setEndDate(DateTime(2026, 12, 21));
        vm.setReason('Urusan bank');

        expect(await vm.submit(), isFalse);
        expect(repo.submitCalls, 1);
        expect(repo.listCalls, 1);
        expect(vm.step, LeaveStep.form);
        expect(vm.submitError, LeaveStrings.submitTimeoutCheck);
        expect(vm.selectedType, 'Izin');
        expect(vm.reason, 'Urusan bank');
      },
    );

    for (final code in [
      ApiErrorCode.leaveOverlap,
      ApiErrorCode.invalidInput,
      ApiErrorCode.sessionExpired,
      ApiErrorCode.leaveSchemaPending,
      ApiErrorCode.readOnly,
      ApiErrorCode.unavailable,
      ApiErrorCode.txDeadlock,
      ApiErrorCode.offline,
    ]) {
      test('maps $code via ErrorMessages and keeps form filled', () async {
        final repo = FakeLeaveRepository()
          ..nextSubmitResult = Result.error(
            ApiException(code: code, message: 'raw server message'),
          );
        final vm = LeaveViewModel(
          leaveRepository: repo,
          serverClock: fixedClock(),
        );
        addTearDown(vm.dispose);

        await vm.openCutiForm();
        vm.setType('Sakit');
        vm.setStartDate(DateTime(2026, 12, 22));
        vm.setEndDate(DateTime(2026, 12, 23));
        vm.setReason('Demam tinggi');

        expect(await vm.submit(), isFalse);
        expect(vm.submitError, ErrorMessages.forCode(code));
        expect(vm.selectedType, 'Sakit');
        expect(vm.reason, 'Demam tinggi');
      });
    }

    test(
      'filters history by year and handles cancel + LEAVE_NOT_PENDING',
      () async {
        final pending = _req(id: 10, startDate: '2026-12-19');
        final approved2025 = _req(
          id: 11,
          startDate: '2025-05-01',
          endDate: '2025-05-02',
          status: LeaveStatus.disetujui,
          statusText: 'Disetujui',
        );
        final repo = FakeLeaveRepository(
          initialRequests: [pending, approved2025],
        );
        final vm = LeaveViewModel(
          leaveRepository: repo,
          serverClock: fixedClock(),
        );
        addTearDown(vm.dispose);

        expect(vm.yearOptions, [2026, 2025, 2024, 2023, 2022, 2021, 2020]);
        await vm.openHistory();
        expect(vm.filteredRequests.map((r) => r.id), [10]);

        vm.setYear(2025);
        expect(vm.filteredRequests.map((r) => r.id), [11]);

        vm.setYear(2026);
        vm.openDetail(pending);
        expect(vm.step, LeaveStep.detail);

        // LEAVE_NOT_PENDING reloads list and sets ErrorMessages copy.
        repo.nextCancelResult = const Result.error(
          ApiException(code: ApiErrorCode.leaveNotPending, message: 'raw'),
        );
        expect(await vm.cancelSelected(), isFalse);
        expect(repo.listCalls, 2);
        expect(
          vm.cancelError,
          ErrorMessages.forCode(ApiErrorCode.leaveNotPending),
        );

        // Successful cancel removes request on list reload and returns to history.
        repo.nextCancelResult = null;
        repo.setRequests([approved2025]);
        expect(await vm.cancelSelected(), isTrue);
        expect(repo.cancelledIds, [10, 10]);
        expect(vm.step, LeaveStep.history);
        expect(vm.consumeToast(), LeaveStrings.cancelSuccessToast);
      },
    );
  });
}
