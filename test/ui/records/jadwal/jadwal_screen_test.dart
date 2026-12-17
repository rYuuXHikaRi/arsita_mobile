import 'package:arsita_mobile/data/repositories/schedule/schedule_repository.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/attendance.dart';
import 'package:arsita_mobile/ui/core/strings/app_strings.dart';
import 'package:arsita_mobile/ui/records/jadwal/view_models/jadwal_viewmodel.dart';
import 'package:arsita_mobile/ui/records/jadwal/widgets/jadwal_screen.dart';
import 'package:arsita_mobile/ui/records/records_strings.dart';
import 'package:arsita_mobile/ui/records/widgets/dashed_cell_box.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/fake_leave_repository.dart';
import '../../../../testing/fakes/fake_schedule_repository.dart';
import '../../../../testing/fixtures/domain_fixtures.dart';
import '../../core/kit_test_helpers.dart';

JadwalViewModel _makeVm({
  FakeScheduleRepository? scheduleRepo,
  FakeLeaveRepository? leaveRepo,
  int year = 2026,
  int month = 12,
}) {
  final clock = ServerClock(
    fallbackWallClock: () => DateTime.utc(2026, 12, 14, 1, 0),
  );
  return JadwalViewModel(
    scheduleRepository: scheduleRepo ?? FakeScheduleRepository(),
    leaveRepository: leaveRepo ?? FakeLeaveRepository(),
    serverClock: clock,
    initialYear: year,
    initialMonth: month,
  );
}

void main() {
  group('JadwalScreen', () {
    testWidgets(
      'renders legend without Libur, work/leave cells, and day detail at 320x568 textScale 1.3',
      (tester) async {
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
            // Friday null shift -> "Jumat"
            ScheduleDay(
              date: '2026-12-04',
              source: 'divisi',
              shifts: [
                ScheduleShift(
                  shift: null,
                  start: DateTime.utc(2026, 12, 4, 0, 30),
                  end: DateTime.utc(2026, 12, 4, 9, 30),
                ),
              ],
            ),
          ]);
        final leaveRepo = FakeLeaveRepository(
          initialRequests: DomainFixtures.leaveRequests,
        );

        final vm = _makeVm(scheduleRepo: scheduleRepo, leaveRepo: leaveRepo);

        await pumpKitSmall(tester, JadwalScreen(viewModel: vm));
        await tester.pumpAndSettle();

        expect(find.text(RecordsStrings.jadwalTitle), findsNWidgets(2));
        expect(find.text('DESEMBER 2026'), findsOneWidget);
        expect(find.text(RecordsStrings.jadwalLegendNone), findsOneWidget);
        expect(find.text(RecordsStrings.jadwalLegendLeave), findsOneWidget);
        expect(find.text('Libur'), findsNothing);
        expect(
          find.text('CS'),
          findsNWidgets(2),
        ); // Dec 8 & Dec 9 approved Sakit
        expect(find.byType(CalendarGrayBlankCell), findsNWidgets(2));
        expect(tester.takeException(), isNull);

        // Tap day 1 -> Shift 1 07:30 - 14:30
        await tester.ensureVisible(find.text('1'));
        await tester.tap(find.text('1'));
        await tester.pumpAndSettle();
        expect(find.text('1/12/2026'), findsOneWidget);
        expect(find.text('Shift 1'), findsOneWidget);
        expect(find.text('07:30'), findsOneWidget);
        expect(find.text('14:30'), findsOneWidget);
        await tester.tap(find.text(AppStrings.close).last);
        await tester.pumpAndSettle();

        // Tap day 4 (Friday null shift) -> "Jumat"
        await tester.ensureVisible(find.text('4'));
        await tester.tap(find.text('4'));
        await tester.pumpAndSettle();
        expect(find.text('4/12/2026'), findsOneWidget);
        expect(find.text(RecordsStrings.shiftFriday), findsOneWidget);
        expect(find.text('16:30'), findsOneWidget);
        await tester.tap(find.text(AppStrings.close).last);
        await tester.pumpAndSettle();

        // Tap day 8 (Approved leave) -> Sakit, -, -
        await tester.ensureVisible(find.text('8'));
        await tester.tap(find.text('8'));
        await tester.pumpAndSettle();
        expect(find.text('8/12/2026'), findsOneWidget);
        expect(find.text('Sakit'), findsOneWidget);
        expect(find.text(RecordsStrings.dash), findsNWidgets(2));
        await tester.tap(find.text(AppStrings.close).last);
        await tester.pumpAndSettle();

        // Tap day 15 (no schedule) -> does not open dialog
        await tester.ensureVisible(find.text('15'));
        await tester.tap(find.text('15'));
        await tester.pumpAndSettle();
        expect(find.text('15/12/2026'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('shows error with retry and empty month notice', (
      tester,
    ) async {
      final scheduleRepo = FakeScheduleRepository()
        ..nextMonthResult = const Result.error(
          ApiException(code: ApiErrorCode.unavailable, message: 'Sibuk'),
        );
      final vm = _makeVm(scheduleRepo: scheduleRepo);

      await pumpKitSmall(tester, JadwalScreen(viewModel: vm));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.retry), findsOneWidget);
      await tester.ensureVisible(find.text(AppStrings.retry));
      await tester.tap(find.text(AppStrings.retry));
      await tester.pumpAndSettle();

      expect(find.text(RecordsStrings.jadwalEmptyMonth), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
