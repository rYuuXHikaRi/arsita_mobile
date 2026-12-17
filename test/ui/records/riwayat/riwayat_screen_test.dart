import 'package:arsita_mobile/data/repositories/holiday/holiday_repository.dart';
import 'package:arsita_mobile/data/repositories/schedule/schedule_repository.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/attendance.dart';
import 'package:arsita_mobile/domain/use_cases/build_attendance_month_use_case.dart';
import 'package:arsita_mobile/ui/core/strings/app_strings.dart';
import 'package:arsita_mobile/ui/records/records_strings.dart';
import 'package:arsita_mobile/ui/records/riwayat/view_models/riwayat_viewmodel.dart';
import 'package:arsita_mobile/ui/records/riwayat/widgets/riwayat_screen.dart';
import 'package:arsita_mobile/ui/records/widgets/dashed_cell_box.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/fake_attendance_repository.dart';
import '../../../../testing/fakes/fake_holiday_repository.dart';
import '../../../../testing/fakes/fake_leave_repository.dart';
import '../../../../testing/fakes/fake_schedule_repository.dart';
import '../../../../testing/fixtures/domain_fixtures.dart';
import '../../core/kit_test_helpers.dart';

RiwayatViewModel _makeVm({
  FakeAttendanceRepository? attendanceRepo,
  FakeScheduleRepository? scheduleRepo,
  FakeLeaveRepository? leaveRepo,
  FakeHolidayRepository? holidayRepo,
  int year = 2026,
  int month = 12,
}) {
  final clock = ServerClock(
    fallbackWallClock: () => DateTime.utc(2026, 12, 14, 1, 0),
  );
  return RiwayatViewModel(
    attendanceRepository: attendanceRepo ?? FakeAttendanceRepository(),
    scheduleRepository: scheduleRepo ?? FakeScheduleRepository(),
    leaveRepository: leaveRepo ?? FakeLeaveRepository(),
    holidayRepository: holidayRepo ?? FakeHolidayRepository(),
    buildAttendanceMonthUseCase: const BuildAttendanceMonthUseCase(),
    serverClock: clock,
    initialYear: year,
    initialMonth: month,
  );
}

void main() {
  group('RiwayatScreen', () {
    testWidgets(
      'renders summary, legends, badges, leave chips, holiday banner, and day detail without overflow at 320x568 textScale 1.3',
      (tester) async {
        final attendanceRepo = FakeAttendanceRepository(
          initialHistory: DomainFixtures.attendanceMonth,
        )..setSummary(DomainFixtures.attendanceSummary);
        final scheduleRepo = FakeScheduleRepository()
          ..setMonth(2026, 12, [
            ScheduleDay(
              date: '2026-12-01',
              source: 'individu',
              shifts: [
                ScheduleShift(
                  shift: 1,
                  start: DateTime.utc(2026, 12, 1, 0, 30),
                  end: DateTime.utc(2026, 12, 1, 7, 30),
                ),
              ],
            ),
            ScheduleDay(
              date: '2026-12-02',
              source: 'individu',
              shifts: [
                ScheduleShift(
                  shift: 1,
                  start: DateTime.utc(2026, 12, 2, 0, 30),
                  end: DateTime.utc(2026, 12, 2, 7, 30),
                ),
              ],
            ),
          ]);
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
            ],
          },
        );

        final vm = _makeVm(
          attendanceRepo: attendanceRepo,
          scheduleRepo: scheduleRepo,
          leaveRepo: leaveRepo,
          holidayRepo: holidayRepo,
        );

        await pumpKitSmall(tester, RiwayatScreen(viewModel: vm));
        await tester.pumpAndSettle();

        expect(find.text(RecordsStrings.riwayatTitle), findsOneWidget);
        expect(find.text('DESEMBER 2026'), findsOneWidget);
        expect(find.text(RecordsStrings.rekapTitle), findsOneWidget);
        expect(find.text('3'), findsAtLeastNWidgets(1)); // daysPresent & day 3
        expect(find.text(RecordsStrings.legendComplete), findsOneWidget);
        expect(find.text(RecordsStrings.legendLate), findsOneWidget);
        expect(find.text(RecordsStrings.legendIncomplete), findsOneWidget);
        expect(find.text(RecordsStrings.legendEmpty), findsOneWidget);
        expect(find.text('CS = Sakit'), findsOneWidget);
        expect(find.text('CI = Izin'), findsOneWidget);
        expect(find.text(RecordsStrings.badgeIncompleteLate), findsOneWidget);
        expect(
          find.text(RecordsStrings.holidaySummaryTitle(1)),
          findsOneWidget,
        );
        expect(find.byType(CalendarGrayBlankCell), findsNWidgets(2));
        expect(tester.takeException(), isNull);

        // Open holiday detail modal
        await tester.ensureVisible(
          find.text(RecordsStrings.holidaySummaryTitle(1)),
        );
        await tester.tap(find.text(RecordsStrings.holidaySummaryTitle(1)));
        await tester.pumpAndSettle();
        expect(find.text('Kelahiran Yesus Kristus (Natal)'), findsOneWidget);
        await tester.tap(find.text(AppStrings.close).last);
        await tester.pumpAndSettle();

        // Tap day 3 (two shifts) -> opens Day Detail showing both sessions
        await tester.ensureVisible(find.text('3').last);
        await tester.tap(find.text('3').last);
        await tester.pumpAndSettle();
        expect(find.text('3/12/2026'), findsOneWidget);
        expect(find.text(RecordsStrings.sessionLabel(1)), findsOneWidget);
        expect(find.text(RecordsStrings.sessionLabel(2)), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('renders HUT Sitanala banner in July and opens detail', (
      tester,
    ) async {
      final vm = _makeVm(year: 2026, month: 7);
      await pumpKitSmall(tester, RiwayatScreen(viewModel: vm));
      await tester.pumpAndSettle();

      expect(find.text(RecordsStrings.sitanalaTitle(75)), findsOneWidget);
      await tester.ensureVisible(find.text(RecordsStrings.sitanalaTitle(75)));
      await tester.tap(find.text(RecordsStrings.sitanalaTitle(75)));
      await tester.pumpAndSettle();

      expect(find.text('Selasa, 28 Juli 2026'), findsOneWidget);
      expect(find.text(RecordsStrings.sitanalaNoteAbsent), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows error with retry and empty-month notice', (
      tester,
    ) async {
      final attendanceRepo = FakeAttendanceRepository()
        ..nextMonthHistoryResult = const Result.error(
          ApiException(code: ApiErrorCode.unavailable, message: 'Sibuk'),
        );
      final vm = _makeVm(attendanceRepo: attendanceRepo);

      await pumpKitSmall(tester, RiwayatScreen(viewModel: vm));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.retry), findsOneWidget);
      attendanceRepo.nextMonthHistoryResult = null;
      await tester.ensureVisible(find.text(AppStrings.retry));
      await tester.tap(find.text(AppStrings.retry));
      await tester.pumpAndSettle();

      expect(find.text(RecordsStrings.emptyMonthAttendance), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('period picker loads newly chosen month', (tester) async {
      final vm = _makeVm(year: 2026, month: 12);
      await pumpKit(tester, RiwayatScreen(viewModel: vm));
      await tester.pumpAndSettle();

      await tester.tap(find.text('DESEMBER 2026'));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.pickPeriodRiwayat), findsOneWidget);

      await tester.tap(find.text('Desember'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Juli').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.show));
      await tester.pumpAndSettle();

      expect(find.text('JULI 2026'), findsOneWidget);
      expect(find.text(RecordsStrings.sitanalaTitle(75)), findsOneWidget);
    });
  });
}
