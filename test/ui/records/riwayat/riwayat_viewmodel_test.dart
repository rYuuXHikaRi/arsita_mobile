import 'dart:async';

import 'package:arsita_mobile/data/repositories/holiday/holiday_repository.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/attendance.dart';
import 'package:arsita_mobile/domain/use_cases/build_attendance_month_use_case.dart';
import 'package:arsita_mobile/ui/records/riwayat/view_models/riwayat_viewmodel.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/fake_attendance_repository.dart';
import '../../../../testing/fakes/fake_holiday_repository.dart';
import '../../../../testing/fakes/fake_leave_repository.dart';
import '../../../../testing/fakes/fake_schedule_repository.dart';
import '../../../../testing/fixtures/domain_fixtures.dart';

/// Attendance repository fake that lets tests control async completion per month.
class _DelayedAttendanceRepo extends FakeAttendanceRepository {
  final Map<String, Completer<Result<List<AttendanceHistoryRecord>>>>
  completers = {};

  @override
  Future<Result<List<AttendanceHistoryRecord>>> monthHistory({
    required int year,
    required int month,
  }) {
    monthHistoryCalls++;
    monthHistoryRequests.add((year: year, month: month));
    final key = '$year-$month';
    final completer = Completer<Result<List<AttendanceHistoryRecord>>>();
    completers[key] = completer;
    return completer.future;
  }
}

void main() {
  ServerClock fixedClock([DateTime? utc]) => ServerClock(
    fallbackWallClock: () => utc ?? DateTime.utc(2026, 12, 14, 1, 0),
  );

  group('RiwayatViewModel', () {
    test(
      'loads month data, summary daysPresent, holidays, and Sitanala',
      () async {
        final attendanceRepo = FakeAttendanceRepository(
          initialHistory: DomainFixtures.attendanceMonth,
        )..setSummary(DomainFixtures.attendanceSummary);
        final scheduleRepo = FakeScheduleRepository();
        final leaveRepo = FakeLeaveRepository(
          initialRequests: DomainFixtures.leaveRequests,
        );
        final holidayRepo = FakeHolidayRepository(
          initialByYear: {
            2026: const [
              HolidayEntry(
                date: '2026-12-25',
                name: 'Kelahiran Yesus Kristus (Natal)',
                isJoint: false,
              ),
              HolidayEntry(
                date: '2026-07-01',
                name: 'Other month',
                isJoint: false,
              ),
            ],
          },
        );

        final vm = RiwayatViewModel(
          attendanceRepository: attendanceRepo,
          scheduleRepository: scheduleRepo,
          leaveRepository: leaveRepo,
          holidayRepository: holidayRepo,
          buildAttendanceMonthUseCase: const BuildAttendanceMonthUseCase(),
          serverClock: fixedClock(),
        );

        await vm.load();
        expect(vm.year, 2026);
        expect(vm.month, 12);
        expect(vm.daysPresent, 3);
        expect(vm.holidays, hasLength(1));
        expect(vm.holidays.single.date, '2026-12-25');
        expect(vm.sitanalaSpecial, isNull);
        expect(vm.errorMessage, isNull);

        // Navigate to July 2026 -> HUT Sitanala ke-75 appears
        await vm.selectPeriod(year: 2026, month: 7);
        expect(vm.sitanalaSpecial, isNotNull);
        expect(vm.sitanalaSpecial!.anniversary, 75);
      },
    );

    group('server recap', () {
      RiwayatViewModel build(FakeAttendanceRepository attendanceRepo) =>
          RiwayatViewModel(
            attendanceRepository: attendanceRepo,
            scheduleRepository: FakeScheduleRepository(),
            leaveRepository: FakeLeaveRepository(),
            holidayRepository: FakeHolidayRepository(),
            buildAttendanceMonthUseCase: const BuildAttendanceMonthUseCase(),
            serverClock: fixedClock(),
          );

      test('shows the lateness the server reports', () async {
        final attendanceRepo =
            FakeAttendanceRepository(
                initialHistory: DomainFixtures.attendanceMonth,
              )
              ..monthlyRecapValue = const MonthlyRecap(
                lateMinutesByDate: {'2026-12-01': 25},
              );
        final vm = build(attendanceRepo);

        await vm.load();

        final day = vm.monthData!.dayForDate(DateTime(2026, 12, 1))!;
        expect(attendanceRepo.monthlyRecapCalls, 1);
        expect(day.sessions.single.lateMinutes, 25);
      });

      test('still loads when the recap is not available', () async {
        final attendanceRepo = FakeAttendanceRepository(
          initialHistory: DomainFixtures.attendanceMonth,
        );
        final vm = build(attendanceRepo);

        await vm.load();

        final day = vm.monthData!.dayForDate(DateTime(2026, 12, 1))!;
        expect(vm.errorMessage, isNull);
        expect(day.sessions.single.lateMinutes, 0);
        expect(vm.daysPresent, 0);
      });
    });

    test('wraps year boundaries on previousMonth and nextMonth', () async {
      final vm = RiwayatViewModel(
        attendanceRepository: FakeAttendanceRepository(),
        scheduleRepository: FakeScheduleRepository(),
        leaveRepository: FakeLeaveRepository(),
        holidayRepository: FakeHolidayRepository(),
        buildAttendanceMonthUseCase: const BuildAttendanceMonthUseCase(),
        serverClock: fixedClock(DateTime.utc(2026, 1, 10, 1, 0)),
      );

      await vm.previousMonth();
      expect(vm.year, 2025);
      expect(vm.month, 12);

      await vm.nextMonth();
      expect(vm.year, 2026);
      expect(vm.month, 1);
    });

    test(
      'ignores stale responses when user switches months mid-flight',
      () async {
        final attendanceRepo = _DelayedAttendanceRepo();
        final vm = RiwayatViewModel(
          attendanceRepository: attendanceRepo,
          scheduleRepository: FakeScheduleRepository(),
          leaveRepository: FakeLeaveRepository(),
          holidayRepository: FakeHolidayRepository(),
          buildAttendanceMonthUseCase: const BuildAttendanceMonthUseCase(),
          serverClock: fixedClock(DateTime.utc(2026, 12, 14, 1, 0)),
        );

        final decFuture = vm.load();
        final novFuture = vm.previousMonth();

        // Complete November (the newer request) first
        attendanceRepo.completers['2026-11']!.complete(
          Result.ok([
            AttendanceHistoryRecord(
              id: 99,
              scannedAt: DateTime.utc(2026, 11, 5, 1, 0),
              status: 'masuk',
              type: 'qr',
              autoClosed: false,
            ),
          ]),
        );
        await novFuture;
        expect(vm.year, 2026);
        expect(vm.month, 11);
        expect(vm.monthData!.presentDaysCount, 1);

        // Now complete stale December response -> must be ignored
        attendanceRepo.completers['2026-12']!.complete(
          Result.ok([
            AttendanceHistoryRecord(
              id: 1,
              scannedAt: DateTime.utc(2026, 12, 1, 1, 0),
              status: 'masuk',
              type: 'qr',
              autoClosed: false,
            ),
            AttendanceHistoryRecord(
              id: 2,
              scannedAt: DateTime.utc(2026, 12, 2, 1, 0),
              status: 'masuk',
              type: 'qr',
              autoClosed: false,
            ),
          ]),
        );
        await decFuture;
        expect(vm.year, 2026);
        expect(vm.month, 11);
        expect(vm.monthData!.year, 2026);
        expect(vm.monthData!.month, 11);
        expect(vm.monthData!.presentDaysCount, 1);
      },
    );

    test(
      'surfaces API errors and degrades gracefully when leave/schedule fail',
      () async {
        final attendanceRepo = FakeAttendanceRepository()
          ..nextMonthHistoryResult = const Result.error(
            ApiException(
              code: ApiErrorCode.unavailable,
              message: 'Server sibuk',
            ),
          );
        final scheduleRepo = FakeScheduleRepository()
          ..nextMonthResult = const Result.error(
            ApiException(
              code: ApiErrorCode.unavailable,
              message: 'Jadwal gagal',
            ),
          );
        final leaveRepo = FakeLeaveRepository()
          ..nextListResult = const Result.error(
            ApiException(
              code: ApiErrorCode.leaveSchemaPending,
              message: 'Pending',
            ),
          );

        final vm = RiwayatViewModel(
          attendanceRepository: attendanceRepo,
          scheduleRepository: scheduleRepo,
          leaveRepository: leaveRepo,
          holidayRepository: FakeHolidayRepository(),
          buildAttendanceMonthUseCase: const BuildAttendanceMonthUseCase(),
          serverClock: fixedClock(),
        );

        await vm.load();
        expect(vm.errorMessage, isNotNull);
        expect(vm.isLoading, isFalse);

        // Retry succeeds even though schedule/leave failed earlier
        attendanceRepo.nextMonthHistoryResult = null;
        await vm.load();
        expect(vm.errorMessage, isNull);
        expect(vm.monthData, isNotNull);
      },
    );

    test('fetches next-month day 1 checkout for Dec 31 night shift', () async {
      final attendanceRepo = _NightShiftAttendanceRepo();
      final vm = RiwayatViewModel(
        attendanceRepository: attendanceRepo,
        scheduleRepository: FakeScheduleRepository(),
        leaveRepository: FakeLeaveRepository(),
        holidayRepository: FakeHolidayRepository(),
        buildAttendanceMonthUseCase: const BuildAttendanceMonthUseCase(),
        serverClock: fixedClock(DateTime.utc(2027, 1, 2, 1, 0)),
        initialYear: 2026,
        initialMonth: 12,
      );

      await vm.load();
      final dec31 = vm.monthData!.dayForDate(DateTime(2026, 12, 31))!;
      expect(dec31.attendanceStatus, AttendanceDayStatus.complete);
      expect(WibTime.formatTime(dec31.lastCheckOut!), '07:15');
    });
  });
}

class _NightShiftAttendanceRepo extends FakeAttendanceRepository {
  @override
  Future<Result<List<AttendanceHistoryRecord>>> monthHistory({
    required int year,
    required int month,
  }) async {
    return Result.ok([
      AttendanceHistoryRecord(
        id: 1,
        scannedAt: DateTime.utc(2026, 12, 31, 14, 30), // 21:30 WIB
        status: 'masuk',
        type: 'qr',
        autoClosed: false,
      ),
    ]);
  }

  @override
  Future<Result<List<AttendanceHistoryRecord>>> history({
    required String from,
    required String to,
    int page = 1,
    int perPage = 20,
  }) async {
    if (from == '2027-01-01' && to == '2027-01-01') {
      return Result.ok([
        AttendanceHistoryRecord(
          id: 2,
          scannedAt: DateTime.utc(2027, 1, 1, 0, 15), // 07:15 WIB Jan 1
          status: 'pulang',
          type: 'qr',
          autoClosed: false,
        ),
      ]);
    }
    return const Result.ok([]);
  }
}
