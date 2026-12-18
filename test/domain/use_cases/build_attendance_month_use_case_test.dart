import 'package:arsita_mobile/data/repositories/holiday/holiday_repository.dart';
import 'package:arsita_mobile/data/repositories/holiday/sitanala_config.dart';
import 'package:arsita_mobile/data/repositories/schedule/schedule_repository.dart';
import 'package:arsita_mobile/domain/models/attendance.dart';
import 'package:arsita_mobile/domain/models/leave.dart';
import 'package:arsita_mobile/domain/use_cases/build_attendance_month_use_case.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime _wib(int year, int month, int day, [int hour = 0, int minute = 0]) =>
    DateTime.utc(year, month, day, hour, minute).subtract(WibTime.wibOffset);

String _iso(int year, int month, int day) =>
    '${year.toString().padLeft(4, '0')}-'
    '${month.toString().padLeft(2, '0')}-'
    '${day.toString().padLeft(2, '0')}';

ScheduleDay _scheduleDay(
  int year,
  int month,
  int day, {
  int? shift = 1,
  int startHour = 7,
  int startMinute = 30,
  int endHour = 14,
  int endMinute = 30,
  bool nextDayEnd = false,
}) {
  final start = _wib(year, month, day, startHour, startMinute);
  final endDay = nextDayEnd
      ? DateTime.utc(year, month, day).add(const Duration(days: 1))
      : DateTime.utc(year, month, day);
  final end = _wib(endDay.year, endDay.month, endDay.day, endHour, endMinute);
  return ScheduleDay(
    date: _iso(year, month, day),
    source: 'individu',
    shifts: [ScheduleShift(shift: shift, start: start, end: end)],
  );
}

AttendanceHistoryRecord _scan(
  int id,
  DateTime at,
  String status, {
  bool autoClosed = false,
}) => AttendanceHistoryRecord(
  id: id,
  scannedAt: at,
  status: status,
  type: 'qr',
  autoClosed: autoClosed,
);

LeaveRequest _leave(
  int id,
  String type,
  String startDate,
  String endDate,
  LeaveStatus status,
) => LeaveRequest(
  id: id,
  type: type,
  startDate: startDate,
  endDate: endDate,
  reason: 'Keperluan',
  status: status,
  statusText: switch (status) {
    LeaveStatus.menunggu => 'Menunggu',
    LeaveStatus.disetujui => 'Disetujui',
    LeaveStatus.ditolak => 'Ditolak',
    LeaveStatus.dibatalkan => 'Dibatalkan',
    LeaveStatus.unknown => 'Lainnya',
  },
  rejectionReason: status == LeaveStatus.ditolak ? 'Jadwal penuh' : null,
  createdAt: DateTime.utc(2026, 12, 1),
);

void main() {
  const useCase = BuildAttendanceMonthUseCase();

  group('BuildAttendanceMonthUseCase', () {
    final latenessCases = [
      (
        name: 'on time (07:30 vs 07:30)',
        checkIn: _wib(2026, 12, 1, 7, 30),
        expectedStatus: AttendanceDayStatus.complete,
        expectedLateMinutes: 0,
      ),
      (
        name: '59 seconds after shift start is not late',
        checkIn: _wib(2026, 12, 1, 7, 30).add(const Duration(seconds: 59)),
        expectedStatus: AttendanceDayStatus.complete,
        expectedLateMinutes: 0,
      ),
      (
        name: 'late by 1 minute (07:31)',
        checkIn: _wib(2026, 12, 1, 7, 31),
        expectedStatus: AttendanceDayStatus.late,
        expectedLateMinutes: 1,
      ),
      (
        name: 'late by 240 minutes (11:30)',
        checkIn: _wib(2026, 12, 1, 11, 30),
        expectedStatus: AttendanceDayStatus.late,
        expectedLateMinutes: 240,
      ),
      (
        name: 'late by 241 minutes (11:31) exceeds 240-min cap so not late',
        checkIn: _wib(2026, 12, 1, 11, 31),
        expectedStatus: AttendanceDayStatus.complete,
        expectedLateMinutes: 0,
      ),
    ];

    for (final tc in latenessCases) {
      test('lateness table: ${tc.name}', () {
        final month = useCase(
          year: 2026,
          month: 12,
          today: _wib(2026, 12, 15, 12, 0),
          schedule: [_scheduleDay(2026, 12, 1)],
          history: [
            _scan(1, tc.checkIn, 'masuk'),
            _scan(2, _wib(2026, 12, 1, 14, 30), 'pulang'),
          ],
          leaves: const [],
        );

        final day = month.dayForDate(DateTime(2026, 12, 1))!;
        expect(day.cellKind, CalendarCellKind.attendance);
        expect(day.attendanceStatus, tc.expectedStatus);
        expect(day.sessions.single.lateMinutes, tc.expectedLateMinutes);
      });
    }

    test(
      'night shift across months belongs to check-in date (Dec 31 -> Jan 1)',
      () {
        final month = useCase(
          year: 2026,
          month: 12,
          today: _wib(2027, 1, 2, 10, 0),
          schedule: [
            _scheduleDay(
              2026,
              12,
              31,
              shift: 3,
              startHour: 21,
              startMinute: 30,
              endHour: 7,
              endMinute: 30,
              nextDayEnd: true,
            ),
          ],
          history: [
            _scan(10, _wib(2026, 12, 31, 21, 28), 'masuk'),
            _scan(11, _wib(2027, 1, 1, 7, 32), 'pulang'),
          ],
          leaves: const [],
        );

        final dec31 = month.dayForDate(DateTime(2026, 12, 31))!;
        expect(dec31.cellKind, CalendarCellKind.attendance);
        expect(dec31.attendanceStatus, AttendanceDayStatus.complete);
        expect(dec31.sessions.single.isMissingCheckOut, isFalse);
        expect(WibTime.formatTime(dec31.lastCheckOut!), '07:32');
        expect(month.presentDaysCount, 1);
      },
    );

    test(
      'orphan checkout on Jan 1 from Dec 31 night shift is ignored in Jan',
      () {
        final jan = useCase(
          year: 2027,
          month: 1,
          today: _wib(2027, 1, 2, 10, 0),
          schedule: const [],
          history: [_scan(11, _wib(2027, 1, 1, 7, 32), 'pulang')],
          leaves: const [],
        );

        final jan1 = jan.dayForDate(DateTime(2027, 1, 1))!;
        expect(jan1.cellKind, CalendarCellKind.emptyPast);
        expect(jan1.sessions, isEmpty);
      },
    );

    test('missing check-out on past day marks incomplete / incompleteLate', () {
      final month = useCase(
        year: 2026,
        month: 12,
        today: _wib(2026, 12, 15, 12, 0),
        schedule: [_scheduleDay(2026, 12, 2), _scheduleDay(2026, 12, 3)],
        history: [
          // Day 2: on time, no check-out
          _scan(1, _wib(2026, 12, 2, 7, 25), 'masuk'),
          // Day 3: late 15 min, no check-out
          _scan(2, _wib(2026, 12, 3, 7, 45), 'masuk'),
        ],
        leaves: const [],
      );

      final day2 = month.dayForDate(DateTime(2026, 12, 2))!;
      expect(day2.attendanceStatus, AttendanceDayStatus.incomplete);
      expect(day2.sessions.single.isMissingCheckOut, isTrue);

      final day3 = month.dayForDate(DateTime(2026, 12, 3))!;
      expect(day3.attendanceStatus, AttendanceDayStatus.incompleteLate);
      expect(day3.sessions.single.lateMinutes, 15);
      expect(day3.sessions.single.isMissingCheckOut, isTrue);
    });

    group('with the server recap', () {
      AttendanceMonth build(
        MonthlyRecap? recap, {
        List<ScheduleDay>? schedule,
      }) => useCase(
        year: 2026,
        month: 12,
        today: _wib(2026, 12, 15, 12, 0),
        schedule: schedule ?? [_scheduleDay(2026, 12, 1)],
        history: [
          _scan(1, _wib(2026, 12, 1, 7, 40), 'masuk'),
          _scan(2, _wib(2026, 12, 1, 14, 30), 'pulang'),
          _scan(3, _wib(2026, 12, 1, 20, 0), 'masuk'),
          _scan(4, _wib(2026, 12, 1, 23, 0), 'pulang'),
        ],
        leaves: const [],
        recap: recap,
      );

      test('takes the server late minutes for the first check-in only', () {
        final day = build(
          const MonthlyRecap(lateMinutesByDate: {'2026-12-01': 12}),
        ).dayForDate(DateTime(2026, 12, 1))!;

        expect(day.sessions[0].lateMinutes, 12);
        expect(day.sessions[1].lateMinutes, 0);
        expect(day.attendanceStatus, AttendanceDayStatus.late);
      });

      test('a day the server counts as on time stays on time', () {
        // The app's own rule would say 10 minutes late (07:40 vs 07:30).
        final day = build(
          const MonthlyRecap(lateMinutesByDate: {'2026-12-01': 0}),
        ).dayForDate(DateTime(2026, 12, 1))!;

        expect(day.sessions.first.lateMinutes, 0);
        expect(day.attendanceStatus, AttendanceDayStatus.complete);
      });

      test('uses the app rule when there is no recap', () {
        final day = build(null).dayForDate(DateTime(2026, 12, 1))!;
        expect(day.sessions.first.lateMinutes, 10);
      });

      test('uses the app rule for a day the recap does not cover', () {
        final day = build(
          const MonthlyRecap(lateMinutesByDate: {'2026-12-02': 5}),
        ).dayForDate(DateTime(2026, 12, 1))!;
        expect(day.sessions.first.lateMinutes, 10);
      });
    });

    test('auto_closed check-out counts as a check-out and is marked', () {
      final month = useCase(
        year: 2026,
        month: 12,
        today: _wib(2026, 12, 15, 12, 0),
        schedule: [_scheduleDay(2026, 12, 2)],
        history: [
          _scan(1, _wib(2026, 12, 2, 7, 25), 'masuk'),
          _scan(2, _wib(2026, 12, 3, 7, 15), 'pulang', autoClosed: true),
        ],
        leaves: const [],
      );

      final day2 = month.dayForDate(DateTime(2026, 12, 2))!;
      expect(day2.attendanceStatus, AttendanceDayStatus.complete);
      expect(day2.sessions.single.isAutoClosed, isTrue);
      expect(day2.sessions.single.isMissingCheckOut, isFalse);
      expect(WibTime.formatTime(day2.lastCheckOut!), '07:15');
    });

    test('two shifts in a day stay one cell and list both sessions', () {
      final month = useCase(
        year: 2026,
        month: 12,
        today: _wib(2026, 12, 15, 12, 0),
        schedule: [
          ScheduleDay(
            date: '2026-12-03',
            source: 'individu',
            shifts: [
              ScheduleShift(
                shift: 1,
                start: _wib(2026, 12, 3, 7, 30),
                end: _wib(2026, 12, 3, 14, 30),
              ),
              ScheduleShift(
                shift: 2,
                start: _wib(2026, 12, 3, 14, 30),
                end: _wib(2026, 12, 3, 21, 30),
              ),
            ],
          ),
        ],
        history: [
          _scan(1, _wib(2026, 12, 3, 7, 28), 'masuk'),
          _scan(2, _wib(2026, 12, 3, 11, 30), 'pulang'),
          _scan(3, _wib(2026, 12, 3, 14, 40), 'masuk'),
          _scan(4, _wib(2026, 12, 3, 21, 30), 'pulang'),
        ],
        leaves: const [],
      );

      final day3 = month.dayForDate(DateTime(2026, 12, 3))!;
      expect(month.presentDaysCount, 1);
      expect(day3.sessions, hasLength(2));
      expect(day3.sessions[0].lateMinutes, 0);
      expect(day3.sessions[1].lateMinutes, 10);
      expect(day3.attendanceStatus, AttendanceDayStatus.late);
      expect(WibTime.formatTime(day3.firstCheckIn!), '07:28');
      expect(WibTime.formatTime(day3.lastCheckOut!), '21:30');
    });

    test(
      'each leave status is mapped and Disetujui > Menunggu > Ditolak > Dibatalkan',
      () {
        final month = useCase(
          year: 2026,
          month: 12,
          today: _wib(2026, 12, 15, 12, 0),
          schedule: const [],
          history: const [],
          leaves: [
            _leave(
              1,
              'Dinas Luar',
              '2026-12-08',
              '2026-12-08',
              LeaveStatus.dibatalkan,
            ),
            _leave(
              2,
              'Tahunan',
              '2026-12-08',
              '2026-12-09',
              LeaveStatus.ditolak,
            ),
            _leave(3, 'Izin', '2026-12-09', '2026-12-10', LeaveStatus.menunggu),
            _leave(
              4,
              'Sakit',
              '2026-12-10',
              '2026-12-11',
              LeaveStatus.disetujui,
            ),
            _leave(
              5,
              'Melahirkan',
              '2026-12-12',
              '2026-12-12',
              LeaveStatus.dibatalkan,
            ),
          ],
        );

        // Day 8: ditolak beats dibatalkan
        expect(
          month.dayForDate(DateTime(2026, 12, 8))!.leave!.status,
          LeaveStatus.ditolak,
        );
        // Day 9: menunggu beats ditolak
        expect(
          month.dayForDate(DateTime(2026, 12, 9))!.leave!.status,
          LeaveStatus.menunggu,
        );
        // Day 10: disetujui beats menunggu
        expect(
          month.dayForDate(DateTime(2026, 12, 10))!.leave!.status,
          LeaveStatus.disetujui,
        );
        // Day 11: disetujui
        expect(
          month.dayForDate(DateTime(2026, 12, 11))!.leave!.status,
          LeaveStatus.disetujui,
        );
        // Day 12: dibatalkan
        expect(
          month.dayForDate(DateTime(2026, 12, 12))!.leave!.status,
          LeaveStatus.dibatalkan,
        );
        expect(month.legendLeaveTypes, [
          'Tahunan',
          'Izin',
          'Sakit',
          'Melahirkan',
        ]);
      },
    );

    test(
      'today open shift is inProgress (or inProgressLate), not missing check-out',
      () {
        final month = useCase(
          year: 2026,
          month: 12,
          today: _wib(2026, 12, 14, 9, 0),
          schedule: [_scheduleDay(2026, 12, 14)],
          history: [_scan(1, _wib(2026, 12, 14, 7, 25), 'masuk')],
          leaves: const [],
        );

        final today = month.dayForDate(DateTime(2026, 12, 14))!;
        expect(today.isToday, isTrue);
        expect(today.attendanceStatus, AttendanceDayStatus.inProgress);
        expect(today.sessions.single.isOpenToday, isTrue);
        expect(today.sessions.single.isMissingCheckOut, isFalse);

        final lateTodayMonth = useCase(
          year: 2026,
          month: 12,
          today: _wib(2026, 12, 14, 9, 0),
          schedule: [_scheduleDay(2026, 12, 14)],
          history: [_scan(1, _wib(2026, 12, 14, 7, 45), 'masuk')],
          leaves: const [],
        );
        final lateToday = lateTodayMonth.dayForDate(DateTime(2026, 12, 14))!;
        expect(lateToday.attendanceStatus, AttendanceDayStatus.inProgressLate);
        expect(lateToday.sessions.single.isMissingCheckOut, isFalse);
      },
    );

    test('future, Sunday, holiday, sitanala, and cell priority', () {
      final month = useCase(
        year: 2026,
        month: 12,
        today: _wib(2026, 12, 14, 9, 0),
        schedule: const [],
        history: [
          // Attendance on Sunday Dec 6
          _scan(1, _wib(2026, 12, 6, 8, 0), 'masuk'),
          _scan(2, _wib(2026, 12, 6, 12, 0), 'pulang'),
        ],
        leaves: [
          // Leave overlapping Dec 24 holiday and Dec 6 attendance
          _leave(1, 'Sakit', '2026-12-06', '2026-12-06', LeaveStatus.disetujui),
          _leave(
            2,
            'Tahunan',
            '2026-12-24',
            '2026-12-24',
            LeaveStatus.disetujui,
          ),
        ],
        holidays: const [
          HolidayEntry(date: '2026-12-24', name: 'Cuti Bersama', isJoint: true),
          HolidayEntry(date: '2026-12-25', name: 'Natal', isJoint: false),
        ],
      );

      // Attendance beats leave and Sunday; red date preserved
      final dec6 = month.dayForDate(DateTime(2026, 12, 6))!;
      expect(dec6.cellKind, CalendarCellKind.attendance);
      expect(dec6.isRedDate, isTrue);
      // Leave on Dec 6 is NOT included in legendLeaveTypes because attendance took precedence
      expect(month.legendLeaveTypes, ['Tahunan']);

      // Empty Sunday (past)
      final dec13 = month.dayForDate(DateTime(2026, 12, 13))!;
      expect(dec13.cellKind, CalendarCellKind.sunday);
      expect(dec13.isTappable, isTrue);

      // Future Sunday (Dec 20)
      final dec20 = month.dayForDate(DateTime(2026, 12, 20))!;
      expect(dec20.cellKind, CalendarCellKind.sunday);
      expect(dec20.isFuture, isTrue);
      expect(dec20.isTappable, isFalse);

      // Future weekday (Dec 16)
      final dec16 = month.dayForDate(DateTime(2026, 12, 16))!;
      expect(dec16.cellKind, CalendarCellKind.future);
      expect(dec16.isTappable, isFalse);

      // Future leave (Dec 24) beats holiday and is tappable
      final dec24 = month.dayForDate(DateTime(2026, 12, 24))!;
      expect(dec24.cellKind, CalendarCellKind.leave);
      expect(dec24.holiday, isNotNull);
      expect(dec24.isTappable, isTrue);

      // Future holiday (Dec 25) is tappable
      final dec25 = month.dayForDate(DateTime(2026, 12, 25))!;
      expect(dec25.cellKind, CalendarCellKind.holiday);
      expect(dec25.isTappable, isTrue);

      // July Sitanala
      final july = useCase(
        year: 2026,
        month: 7,
        today: _wib(2026, 7, 1, 9, 0),
        schedule: const [],
        history: const [],
        leaves: const [],
        sitanalaSpecial: SitanalaConfig.forMonth(year: 2026, month: 7),
      );
      final jul28 = july.dayForDate(DateTime(2026, 7, 28))!;
      expect(jul28.cellKind, CalendarCellKind.sitanala);
      expect(jul28.isTappable, isTrue);
    });

    test('no schedule means never marked late', () {
      final month = useCase(
        year: 2026,
        month: 12,
        today: _wib(2026, 12, 15, 12, 0),
        schedule: const [],
        history: [
          _scan(1, _wib(2026, 12, 5, 10, 0), 'masuk'),
          _scan(2, _wib(2026, 12, 5, 16, 0), 'pulang'),
        ],
        leaves: const [],
      );

      final dec5 = month.dayForDate(DateTime(2026, 12, 5))!;
      expect(dec5.attendanceStatus, AttendanceDayStatus.complete);
      expect(dec5.sessions.single.matchedShift, isNull);
      expect(dec5.sessions.single.lateMinutes, 0);
    });
  });
}
