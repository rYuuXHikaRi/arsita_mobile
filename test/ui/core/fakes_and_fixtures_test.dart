import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/attendance.dart';
import 'package:arsita_mobile/domain/models/leave.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_attendance_repository.dart';
import '../../../testing/fakes/fake_leave_repository.dart';
import '../../../testing/fixtures/domain_fixtures.dart';

void main() {
  group('FakeLeaveRepository', () {
    test('returns configured data and counts calls', () async {
      final fake = FakeLeaveRepository(
        initialRequests: DomainFixtures.leaveRequests,
      );
      expect((await fake.types() as Ok<List<String>>).value, isNotEmpty);
      final list = (await fake.list() as Ok<List<LeaveRequest>>).value;
      expect(list, hasLength(4));
      expect(fake.typesCalls, 1);
      expect(fake.listCalls, 1);
    });

    test('records submissions and cancellations', () async {
      final fake = FakeLeaveRepository();
      const submission = LeaveSubmission(
        type: 'Izin',
        startDate: '2026-12-21',
        endDate: '2026-12-21',
        reason: 'x',
      );
      final result = await fake.submit(submission);
      await fake.cancel(7);
      expect(
        (result as Ok<LeaveSubmitResult>).value.status,
        LeaveStatus.menunggu,
      );
      expect(fake.submissions.single, same(submission));
      expect(fake.cancelledIds, [7]);
    });

    test('a next result overrides the default', () async {
      final fake = FakeLeaveRepository()
        ..nextSubmitResult = const Result.error(
          ApiException(code: 'LEAVE_OVERLAP', message: 'Bentrok'),
        );
      expect(
        await fake.submit(
          const LeaveSubmission(
            type: 'Izin',
            startDate: 'a',
            endDate: 'b',
            reason: 'c',
          ),
        ),
        isA<Error<LeaveSubmitResult>>(),
      );
    });
  });

  group('FakeAttendanceRepository month methods', () {
    test('monthHistory and summary record what was asked', () async {
      final fake = FakeAttendanceRepository(
        initialHistory: DomainFixtures.attendanceMonth,
      )..setSummary(DomainFixtures.attendanceSummary);

      final history = await fake.monthHistory(year: 2026, month: 12);
      final summary = await fake.summary(from: '2026-12-01', to: '2026-12-31');

      expect(
        (history as Ok<List<AttendanceHistoryRecord>>).value,
        hasLength(7),
      );
      expect((summary as Ok<AttendanceSummary>).value.daysPresent, 3);
      expect(fake.monthHistoryRequests.single, (year: 2026, month: 12));
      expect(fake.summaryRequests.single, (
        from: '2026-12-01',
        to: '2026-12-31',
      ));
    });
  });

  group('DomainFixtures', () {
    test('leave fixtures cover all four statuses', () {
      expect(DomainFixtures.leaveRequests.map((r) => r.status).toSet(), {
        LeaveStatus.menunggu,
        LeaveStatus.disetujui,
        LeaveStatus.ditolak,
        LeaveStatus.dibatalkan,
      });
      final rejected = DomainFixtures.leaveRequests.firstWhere(
        (r) => r.status == LeaveStatus.ditolak,
      );
      expect(rejected.rejectionReason, isNotNull);
    });

    test('month history is newest first', () {
      final times = DomainFixtures.attendanceMonth.map((r) => r.scannedAt);
      final sorted = [...times]..sort((a, b) => b.compareTo(a));
      expect(times.toList(), sorted);
    });

    test('summary days match the days of the month history', () {
      final historyDays = {
        for (final r in DomainFixtures.attendanceMonth)
          r.scannedAt.add(const Duration(hours: 7)).day,
      };
      final summaryDays = {
        for (final d in DomainFixtures.attendanceSummary.days)
          int.parse(d.date.substring(8)),
      };
      expect(summaryDays, historyDays);
      expect(
        DomainFixtures.attendanceSummary.daysPresent,
        DomainFixtures.attendanceSummary.days.length,
      );
    });
  });
}
