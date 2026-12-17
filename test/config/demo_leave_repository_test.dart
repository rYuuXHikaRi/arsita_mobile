import 'package:arsita_mobile/config/demo_leave_repository.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/leave.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

T _ok<T>(Result<T> r) => (r as Ok<T>).value;
ApiException _err<T>(Result<T> r) => (r as Error<T>).error as ApiException;

void main() {
  test('types are the seven of the contract', () async {
    expect(_ok(await DemoLeaveRepository().types()), hasLength(7));
  });

  test('starts with three invented requests, newest first', () async {
    final list = _ok(await DemoLeaveRepository().list());
    expect(list.map((r) => r.id), [3, 2, 1]);
    expect(list.map((r) => r.status), [
      LeaveStatus.menunggu,
      LeaveStatus.disetujui,
      LeaveStatus.ditolak,
    ]);
    expect(list.last.rejectionReason, isNotNull);
  });

  test('submit adds a pending request at the top', () async {
    final repo = DemoLeaveRepository();
    final result = _ok(
      await repo.submit(
        const LeaveSubmission(
          type: 'Sakit',
          startDate: '2027-01-05',
          endDate: '2027-01-06',
          reason: 'Flu',
        ),
      ),
    );
    expect(result.status, LeaveStatus.menunggu);
    final list = _ok(await repo.list());
    expect(list.first.id, result.id);
    expect(list.first.reason, 'Flu');
  });

  test('an overlapping range is refused with LEAVE_OVERLAP', () async {
    final repo = DemoLeaveRepository();
    final error = _err(
      await repo.submit(
        const LeaveSubmission(
          type: 'Izin',
          startDate: '2026-12-20',
          endDate: '2026-12-22',
          reason: 'x',
        ),
      ),
    );
    expect(error.code, ApiErrorCode.leaveOverlap);
    expect(error.message, isNotEmpty);
  });

  test('a rejected range can be asked again', () async {
    final repo = DemoLeaveRepository();
    final result = await repo.submit(
      const LeaveSubmission(
        type: 'Tahunan',
        startDate: '2026-10-12',
        endDate: '2026-10-14',
        reason: 'Coba lagi',
      ),
    );
    expect(result, isA<Ok<LeaveSubmitResult>>());
  });

  test('cancel turns a pending request into Dibatalkan', () async {
    final repo = DemoLeaveRepository();
    expect(await repo.cancel(3), isA<Ok<void>>());
    final item = _ok(await repo.list()).firstWhere((r) => r.id == 3);
    expect(item.status, LeaveStatus.dibatalkan);
    expect(item.statusText, 'Dibatalkan');
  });

  test('cancel on a decided or missing request is LEAVE_NOT_PENDING', () async {
    final repo = DemoLeaveRepository();
    expect(_err(await repo.cancel(2)).code, ApiErrorCode.leaveNotPending);
    expect(_err(await repo.cancel(999)).code, ApiErrorCode.leaveNotPending);
  });

  test('a cancelled range no longer blocks a new request', () async {
    final repo = DemoLeaveRepository();
    await repo.cancel(3);
    final result = await repo.submit(
      const LeaveSubmission(
        type: 'Izin',
        startDate: '2026-12-19',
        endDate: '2026-12-20',
        reason: 'Lagi',
      ),
    );
    expect(result, isA<Ok<LeaveSubmitResult>>());
  });
}
