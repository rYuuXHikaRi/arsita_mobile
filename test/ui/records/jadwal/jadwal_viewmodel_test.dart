import 'dart:async';

import 'package:arsita_mobile/data/repositories/schedule/schedule_repository.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/attendance.dart';
import 'package:arsita_mobile/ui/records/jadwal/view_models/jadwal_viewmodel.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/fake_leave_repository.dart';
import '../../../../testing/fakes/fake_schedule_repository.dart';
import '../../../../testing/fixtures/domain_fixtures.dart';

class _DelayedScheduleRepo extends FakeScheduleRepository {
  final Map<String, Completer<Result<List<ScheduleDay>>>> completers = {};

  @override
  Future<Result<List<ScheduleDay>>> month({
    required int year,
    required int month,
  }) {
    monthCalls++;
    requestedMonths.add((year: year, month: month));
    final completer = Completer<Result<List<ScheduleDay>>>();
    completers['$year-$month'] = completer;
    return completer.future;
  }
}

void main() {
  ServerClock fixedClock([DateTime? utc]) => ServerClock(
    fallbackWallClock: () => utc ?? DateTime.utc(2026, 12, 14, 1, 0),
  );

  group('JadwalViewModel', () {
    test('overlays only approved leave over scheduled work days', () async {
      final scheduleRepo = FakeScheduleRepository()
        ..setMonth(2026, 12, [
          ScheduleDay(
            date: '2026-12-08',
            source: 'individu',
            shifts: [
              ScheduleShift(
                shift: 1,
                start: DateTime.utc(2026, 12, 8, 0, 30),
                end: DateTime.utc(2026, 12, 8, 7, 30),
              ),
            ],
          ),
          ScheduleDay(
            date: '2026-12-21',
            source: 'individu',
            shifts: [
              ScheduleShift(
                shift: 1,
                start: DateTime.utc(2026, 12, 21, 0, 30),
                end: DateTime.utc(2026, 12, 21, 7, 30),
              ),
            ],
          ),
        ]);
      // DomainFixtures: Dec 8-9 is Disetujui (Sakit), Dec 21-22 is Menunggu (Izin)
      final leaveRepo = FakeLeaveRepository(
        initialRequests: DomainFixtures.leaveRequests,
      );

      final vm = JadwalViewModel(
        scheduleRepository: scheduleRepo,
        leaveRepository: leaveRepo,
        serverClock: fixedClock(),
      );

      await vm.load();
      expect(vm.errorMessage, isNull);

      final dec8 = vm.monthData!.dayForDate(DateTime(2026, 12, 8))!;
      expect(dec8.cellKind, JadwalCellKind.leave);
      expect(dec8.approvedLeave!.type, 'Sakit');
      expect(dec8.isTappable, isTrue);

      // Pending leave on Dec 21 must NOT override work schedule in Jadwal
      final dec21 = vm.monthData!.dayForDate(DateTime(2026, 12, 21))!;
      expect(dec21.cellKind, JadwalCellKind.work);
      expect(dec21.approvedLeave, isNull);
      expect(dec21.isTappable, isTrue);

      // Day with neither schedule nor approved leave
      final dec15 = vm.monthData!.dayForDate(DateTime(2026, 12, 15))!;
      expect(dec15.cellKind, JadwalCellKind.none);
      expect(dec15.isTappable, isFalse);
    });

    test('wraps year boundaries on previousMonth and nextMonth', () async {
      final vm = JadwalViewModel(
        scheduleRepository: FakeScheduleRepository(),
        leaveRepository: FakeLeaveRepository(),
        serverClock: fixedClock(DateTime.utc(2026, 1, 5, 1, 0)),
      );

      await vm.previousMonth();
      expect(vm.year, 2025);
      expect(vm.month, 12);

      await vm.nextMonth();
      expect(vm.year, 2026);
      expect(vm.month, 1);
    });

    test('ignores stale schedule response when user changes month', () async {
      final scheduleRepo = _DelayedScheduleRepo();
      final vm = JadwalViewModel(
        scheduleRepository: scheduleRepo,
        leaveRepository: FakeLeaveRepository(),
        serverClock: fixedClock(),
      );

      final decFuture = vm.load();
      final novFuture = vm.previousMonth();

      scheduleRepo.completers['2026-11']!.complete(
        Result.ok([
          ScheduleDay(
            date: '2026-11-05',
            source: 'individu',
            shifts: [
              ScheduleShift(
                shift: 2,
                start: DateTime.utc(2026, 11, 5, 7, 30),
                end: DateTime.utc(2026, 11, 5, 14, 30),
              ),
            ],
          ),
        ]),
      );
      await novFuture;
      expect(vm.month, 11);
      expect(vm.monthData!.hasAnyEntry, isTrue);

      // Complete stale December (empty) -> ignored
      scheduleRepo.completers['2026-12']!.complete(const Result.ok([]));
      await decFuture;
      expect(vm.month, 11);
      expect(vm.monthData!.month, 11);
      expect(vm.monthData!.hasAnyEntry, isTrue);
    });

    test('surfaces schedule error and ignores non-fatal leave error', () async {
      final scheduleRepo = FakeScheduleRepository()
        ..nextMonthResult = const Result.error(
          ApiException(code: ApiErrorCode.unavailable, message: 'Sibuk'),
        );
      final leaveRepo = FakeLeaveRepository()
        ..nextListResult = const Result.error(
          ApiException(code: ApiErrorCode.leaveSchemaPending, message: 'Wait'),
        );

      final vm = JadwalViewModel(
        scheduleRepository: scheduleRepo,
        leaveRepository: leaveRepo,
        serverClock: fixedClock(),
      );

      await vm.load();
      expect(vm.errorMessage, isNotNull);

      await vm.load();
      expect(vm.errorMessage, isNull);
      expect(vm.isEmptyMonth, isTrue);
    });
  });
}
