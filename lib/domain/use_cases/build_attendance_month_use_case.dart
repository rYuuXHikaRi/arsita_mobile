import '../../data/repositories/holiday/holiday_repository.dart';
import '../../data/repositories/holiday/sitanala_config.dart';
import '../../data/repositories/schedule/schedule_repository.dart';
import '../../utils/wib_time.dart';
import '../models/attendance.dart';
import '../models/leave.dart';
import '../../utils/iso_date.dart';

/// Attendance status of a day that has at least one check-in session.
enum AttendanceDayStatus {
  complete,
  late,
  incomplete,
  incompleteLate,
  inProgress,
  inProgressLate;

  bool get isLate =>
      this == late || this == incompleteLate || this == inProgressLate;

  bool get isIncomplete => this == incomplete || this == incompleteLate;

  bool get isInProgress => this == inProgress || this == inProgressLate;
}

/// Primary visual classification of a day cell in the Riwayat calendar.
///
/// Ordered by web priority (`scan.html:L10450-10580`, `05-records.md:L27`).
enum CalendarCellKind {
  attendance,
  leave,
  holiday,
  sitanala,
  sunday,
  future,
  emptyPast,
}

/// A paired check-in / optional check-out session belonging to a check-in date.
final class AttendanceSession {
  const AttendanceSession({
    required this.checkIn,
    required this.checkOut,
    required this.matchedShift,
    required this.lateMinutes,
    required this.isMissingCheckOut,
    required this.isOpenToday,
    required this.isAutoClosed,
  });

  final AttendanceHistoryRecord checkIn;
  final AttendanceHistoryRecord? checkOut;
  final ScheduleShift? matchedShift;

  /// Minutes late in `1..240`, or `0` when on time, > 240, or unscheduled.
  final int lateMinutes;

  /// True when check-out is absent on a past day. An auto-closed check-out
  /// counts as a check-out (the web and the server's monthly totals do).
  final bool isMissingCheckOut;

  /// True when check-out is absent on today's server date (shift still open).
  final bool isOpenToday;

  /// True when the system closed the shift (`autoClosed: true`). Shown with a
  /// note, but still a check-out.
  final bool isAutoClosed;

  bool get isLate => lateMinutes > 0;
}

/// Complete state of a single day in a Riwayat calendar month.
final class AttendanceMonthDay {
  const AttendanceMonthDay({
    required this.date,
    required this.isoDate,
    required this.cellKind,
    required this.attendanceStatus,
    required this.sessions,
    required this.leave,
    required this.holiday,
    required this.sitanala,
    required this.schedule,
    required this.isSunday,
    required this.isToday,
    required this.isFuture,
    required this.isTappable,
  });

  final DateTime date;
  final String isoDate;
  final CalendarCellKind cellKind;
  final AttendanceDayStatus? attendanceStatus;
  final List<AttendanceSession> sessions;
  final LeaveRequest? leave;
  final HolidayEntry? holiday;
  final SitanalaSpecialDate? sitanala;
  final ScheduleDay? schedule;
  final bool isSunday;
  final bool isToday;
  final bool isFuture;
  final bool isTappable;

  /// Earliest check-in of the day, if any.
  DateTime? get firstCheckIn =>
      sessions.isEmpty ? null : sessions.first.checkIn.scannedAt;

  /// Latest check-out of the day, if any. An auto-closed one counts.
  DateTime? get lastCheckOut {
    for (var i = sessions.length - 1; i >= 0; i--) {
      final checkOut = sessions[i].checkOut;
      if (checkOut != null) return checkOut.scannedAt;
    }
    return null;
  }

  /// Whether a red date number marker applies (Sunday or national holiday).
  bool get isRedDate => isSunday || holiday != null;
}

/// Assembled Riwayat state for one calendar month.
final class AttendanceMonth {
  const AttendanceMonth({
    required this.year,
    required this.month,
    required this.days,
    required this.presentDaysCount,
    required this.legendLeaveTypes,
  });

  final int year;
  final int month;
  final List<AttendanceMonthDay> days;
  final int presentDaysCount;

  /// Distinct leave type names drawn on cells without check-in (`scan.html:L9922-9943`).
  final List<String> legendLeaveTypes;

  AttendanceMonthDay? dayForDate(DateTime date) {
    if (date.year != year || date.month != month) return null;
    final index = date.day - 1;
    if (index < 0 || index >= days.length) return null;
    return days[index];
  }
}

/// Pure function combining attendance history, schedule, leave, holidays,
/// HUT Sitanala, and server date into per-day Riwayat calendar states.
///
/// Follows `scan.html:L9690-10580` and `.agents/plan/05-records.md`:
/// - Chronological pairing of `masuk` with the next `pulang`.
/// - Each session belongs to its WIB check-in date (night shifts crossing
///   midnight stay on the check-in date).
/// - Late comes from the server's [MonthlyRecap] when there is one (first
///   check-in of the day only). Without it the app falls back to its own rule:
///   `1..240` minutes after the scheduled shift start, never on days without
///   a scheduled shift.
/// - Missing check-out (`pulang == null` on a past day) marks the session
///   incomplete. An auto-closed check-out counts as a check-out. An open shift
///   on `today` is in progress, not missing yet.
class BuildAttendanceMonthUseCase {
  const BuildAttendanceMonthUseCase();

  /// Maximum lateness in minutes counted as `Telat` (`scan.html:L10036`).
  static const int maxLateMinutes = 240;

  /// Early check-in window before shift start (`scan.html:L10035`).
  static const int earlyToleranceMinutes = 120;

  AttendanceMonth call({
    required int year,
    required int month,
    required List<AttendanceHistoryRecord> history,
    required List<ScheduleDay> schedule,
    required List<LeaveRequest> leaves,
    required DateTime today,
    List<HolidayEntry> holidays = const [],
    SitanalaSpecialDate? sitanalaSpecial,
    MonthlyRecap? recap,
  }) {
    final todayIso = WibTime.formatIsoDate(today);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final monthPrefix =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';

    final scheduleByDate = <String, ScheduleDay>{
      for (final day in schedule) day.date: day,
    };

    final holidayByDate = <String, HolidayEntry>{
      for (final h in holidays)
        if (h.date.startsWith(monthPrefix)) h.date: h,
    };

    final leaveByDate = _buildLeaveMap(
      leaves: leaves,
      year: year,
      month: month,
      daysInMonth: daysInMonth,
    );

    final rawSessionsByDate = _groupSessionsByCheckInDate(
      history: history,
      monthPrefix: monthPrefix,
    );

    final days = <AttendanceMonthDay>[];
    final legendLeaveTypes = <String>[];
    final seenLeaveCodes = <String>{};
    var presentDaysCount = 0;

    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final isoDate = IsoDate.of(date);
      final isToday = isoDate == todayIso;
      final isFuture = isoDate.compareTo(todayIso) > 0;
      final isSunday = date.weekday == DateTime.sunday;

      final daySchedule = scheduleByDate[isoDate];
      final rawSessions = rawSessionsByDate[isoDate] ?? const [];
      final evaluatedSessions = _evaluateSessions(
        rawSessions: rawSessions,
        shifts: daySchedule?.shifts ?? const [],
        isToday: isToday,
        serverLateMinutes: recap?.lateMinutesByDate[isoDate],
      );

      if (evaluatedSessions.isNotEmpty) {
        presentDaysCount++;
      }

      final attendanceStatus = _aggregateAttendanceStatus(evaluatedSessions);
      final leave = leaveByDate[isoDate];
      final holiday = holidayByDate[isoDate];
      final sitanala =
          (sitanalaSpecial != null && sitanalaSpecial.date == isoDate)
          ? sitanalaSpecial
          : null;

      final CalendarCellKind cellKind;
      if (evaluatedSessions.isNotEmpty) {
        cellKind = CalendarCellKind.attendance;
      } else if (leave != null) {
        cellKind = CalendarCellKind.leave;
        if (seenLeaveCodes.add(leave.type)) {
          legendLeaveTypes.add(leave.type);
        }
      } else if (holiday != null) {
        cellKind = CalendarCellKind.holiday;
      } else if (sitanala != null) {
        cellKind = CalendarCellKind.sitanala;
      } else if (isSunday) {
        cellKind = CalendarCellKind.sunday;
      } else if (isFuture) {
        cellKind = CalendarCellKind.future;
      } else {
        cellKind = CalendarCellKind.emptyPast;
      }

      final isTappable =
          !isFuture ||
          evaluatedSessions.isNotEmpty ||
          leave != null ||
          holiday != null ||
          sitanala != null;

      days.add(
        AttendanceMonthDay(
          date: date,
          isoDate: isoDate,
          cellKind: cellKind,
          attendanceStatus: attendanceStatus,
          sessions: List<AttendanceSession>.unmodifiable(evaluatedSessions),
          leave: leave,
          holiday: holiday,
          sitanala: sitanala,
          schedule: daySchedule,
          isSunday: isSunday,
          isToday: isToday,
          isFuture: isFuture,
          isTappable: isTappable,
        ),
      );
    }

    return AttendanceMonth(
      year: year,
      month: month,
      days: List<AttendanceMonthDay>.unmodifiable(days),
      presentDaysCount: presentDaysCount,
      legendLeaveTypes: List<String>.unmodifiable(legendLeaveTypes),
    );
  }

  Map<String, List<_RawSession>> _groupSessionsByCheckInDate({
    required List<AttendanceHistoryRecord> history,
    required String monthPrefix,
  }) {
    final sorted = List<AttendanceHistoryRecord>.of(history)
      ..sort((a, b) {
        final cmp = a.scannedAt.compareTo(b.scannedAt);
        return cmp != 0 ? cmp : a.id.compareTo(b.id);
      });

    final sessions = <_RawSession>[];
    _RawSession? open;

    for (final record in sorted) {
      if (record.isCheckIn) {
        open = _RawSession(checkIn: record);
        sessions.add(open);
      } else if (record.isCheckOut) {
        if (open != null && open.checkOut == null) {
          open.checkOut = record;
          open = null;
        }
      }
    }

    final byDate = <String, List<_RawSession>>{};
    for (final session in sessions) {
      final dateKey = WibTime.formatIsoDate(session.checkIn.scannedAt);
      if (!dateKey.startsWith(monthPrefix)) continue;
      byDate.putIfAbsent(dateKey, () => []).add(session);
    }
    return byDate;
  }

  List<AttendanceSession> _evaluateSessions({
    required List<_RawSession> rawSessions,
    required List<ScheduleShift> shifts,
    required bool isToday,
    required int? serverLateMinutes,
  }) {
    if (rawSessions.isEmpty) return const [];

    return [
      for (var i = 0; i < rawSessions.length; i++)
        _evaluateSingleSession(
          checkIn: rawSessions[i].checkIn,
          checkOut: rawSessions[i].checkOut,
          shifts: shifts,
          isToday: isToday,
          // The server counts lateness for the first check-in of the day only.
          lateMinutesOverride: serverLateMinutes == null
              ? null
              : (i == 0 ? serverLateMinutes : 0),
        ),
    ];
  }

  AttendanceSession _evaluateSingleSession({
    required AttendanceHistoryRecord checkIn,
    required AttendanceHistoryRecord? checkOut,
    required List<ScheduleShift> shifts,
    required bool isToday,
    required int? lateMinutesOverride,
  }) {
    final matchedShift = _matchShift(checkIn.scannedAt, shifts);
    final lateMinutes =
        lateMinutesOverride ??
        (matchedShift == null
            ? 0
            : _computeLateMinutes(checkIn.scannedAt, matchedShift.start));

    final isAutoClosed = checkOut != null && checkOut.autoClosed;
    final isOpenToday = isToday && checkOut == null;
    final isMissingCheckOut = checkOut == null && !isToday;

    return AttendanceSession(
      checkIn: checkIn,
      checkOut: checkOut,
      matchedShift: matchedShift,
      lateMinutes: lateMinutes,
      isMissingCheckOut: isMissingCheckOut,
      isOpenToday: isOpenToday,
      isAutoClosed: isAutoClosed,
    );
  }

  ScheduleShift? _matchShift(DateTime checkInAt, List<ScheduleShift> shifts) {
    if (shifts.isEmpty) return null;
    if (shifts.length == 1) return shifts.single;

    ScheduleShift? bestCandidate;
    int? bestDiffMs;
    for (final shift in shifts) {
      final earlyStart = shift.start.subtract(
        const Duration(minutes: earlyToleranceMinutes),
      );
      if (!checkInAt.isBefore(earlyStart) && !checkInAt.isAfter(shift.end)) {
        final diff = (checkInAt.difference(shift.start)).inMilliseconds.abs();
        if (bestDiffMs == null || diff < bestDiffMs) {
          bestDiffMs = diff;
          bestCandidate = shift;
        }
      }
    }
    if (bestCandidate != null) return bestCandidate;

    // Fallback among scheduled shifts when scanning outside nominal windows.
    ScheduleShift closest = shifts.first;
    var minDiff = (checkInAt.difference(closest.start)).inMilliseconds.abs();
    for (final shift in shifts.skip(1)) {
      final diff = (checkInAt.difference(shift.start)).inMilliseconds.abs();
      if (diff < minDiff) {
        minDiff = diff;
        closest = shift;
      }
    }
    return closest;
  }

  int _computeLateMinutes(DateTime checkInAt, DateTime scheduledStart) {
    final diffSeconds = checkInAt.difference(scheduledStart).inSeconds;
    if (diffSeconds < 60) return 0;
    final diffMinutes = diffSeconds ~/ 60;
    if (diffMinutes >= 1 && diffMinutes <= maxLateMinutes) {
      return diffMinutes;
    }
    return 0;
  }

  AttendanceDayStatus? _aggregateAttendanceStatus(
    List<AttendanceSession> sessions,
  ) {
    if (sessions.isEmpty) return null;

    final hasMissing = sessions.any((s) => s.isMissingCheckOut);
    final hasOpenToday = sessions.any((s) => s.isOpenToday);
    final isLate = sessions.any((s) => s.isLate);

    if (hasMissing) {
      return isLate
          ? AttendanceDayStatus.incompleteLate
          : AttendanceDayStatus.incomplete;
    }
    if (hasOpenToday) {
      return isLate
          ? AttendanceDayStatus.inProgressLate
          : AttendanceDayStatus.inProgress;
    }
    return isLate ? AttendanceDayStatus.late : AttendanceDayStatus.complete;
  }

  Map<String, LeaveRequest> _buildLeaveMap({
    required List<LeaveRequest> leaves,
    required int year,
    required int month,
    required int daysInMonth,
  }) {
    final monthStart = DateTime.utc(year, month, 1);
    final monthEnd = DateTime.utc(year, month, daysInMonth);
    final map = <String, LeaveRequest>{};

    for (final request in leaves) {
      final start = _parseDateOnlyUtc(request.startDate);
      final end = _parseDateOnlyUtc(request.endDate);
      if (start == null || end == null || end.isBefore(start)) continue;

      final clampedStart = start.isBefore(monthStart) ? monthStart : start;
      final clampedEnd = end.isAfter(monthEnd) ? monthEnd : end;
      if (clampedEnd.isBefore(clampedStart)) continue;

      var cursor = clampedStart;
      while (!cursor.isAfter(clampedEnd)) {
        final key =
            '${cursor.year.toString().padLeft(4, '0')}-'
            '${cursor.month.toString().padLeft(2, '0')}-'
            '${cursor.day.toString().padLeft(2, '0')}';
        final existing = map[key];
        if (existing == null ||
            _leavePriority(request.status) > _leavePriority(existing.status)) {
          map[key] = request;
        }
        cursor = cursor.add(const Duration(days: 1));
      }
    }

    return map;
  }

  static int _leavePriority(LeaveStatus status) => switch (status) {
    LeaveStatus.disetujui => 4,
    LeaveStatus.menunggu => 3,
    LeaveStatus.ditolak => 2,
    LeaveStatus.dibatalkan => 1,
    LeaveStatus.unknown => 0,
  };

  static DateTime? _parseDateOnlyUtc(String raw) {
    final clean = raw.trim();
    if (clean.length < 10) return null;
    final parts = clean.substring(0, 10).split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    return DateTime.utc(year, month, day);
  }
}

final class _RawSession {
  _RawSession({required this.checkIn});

  final AttendanceHistoryRecord checkIn;
  AttendanceHistoryRecord? checkOut;
}
