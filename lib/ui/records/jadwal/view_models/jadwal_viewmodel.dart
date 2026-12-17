import 'package:flutter/foundation.dart';

import '../../../../data/repositories/leave/leave_repository.dart';
import '../../../../data/repositories/schedule/schedule_repository.dart';
import '../../../../data/services/api/api_exception.dart';
import '../../../../domain/models/attendance.dart';
import '../../../../domain/models/leave.dart';
import '../../../../utils/result.dart';
import '../../../../utils/wib_time.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/strings/error_messages.dart';

/// Visual kind of a single day cell on the Jadwal calendar.
enum JadwalCellKind { leave, work, none }

/// Combined schedule + approved leave state for one day in a Jadwal month.
final class JadwalCalendarDay {
  const JadwalCalendarDay({
    required this.date,
    required this.isoDate,
    required this.shifts,
    required this.approvedLeave,
  });

  final DateTime date;
  final String isoDate;
  final List<ScheduleShift> shifts;
  final LeaveRequest? approvedLeave;

  JadwalCellKind get cellKind {
    if (approvedLeave != null) return JadwalCellKind.leave;
    if (shifts.isNotEmpty) return JadwalCellKind.work;
    return JadwalCellKind.none;
  }

  bool get isTappable => cellKind != JadwalCellKind.none;
}

/// Assembled Jadwal state for one calendar month.
final class JadwalMonth {
  const JadwalMonth({
    required this.year,
    required this.month,
    required this.days,
    required this.hasAnyEntry,
  });

  final int year;
  final int month;
  final List<JadwalCalendarDay> days;
  final bool hasAnyEntry;

  JadwalCalendarDay? dayForDate(DateTime date) {
    if (date.year != year || date.month != month) return null;
    final index = date.day - 1;
    if (index < 0 || index >= days.length) return null;
    return days[index];
  }
}

/// ViewModel driving the Jadwal Kerja calendar overlay.
class JadwalViewModel extends ChangeNotifier {
  JadwalViewModel({
    required ScheduleRepository scheduleRepository,
    required LeaveRepository leaveRepository,
    required ServerClock serverClock,
    int? initialYear,
    int? initialMonth,
  }) : _scheduleRepository = scheduleRepository,
       _leaveRepository = leaveRepository,
       _serverClock = serverClock {
    final nowWall = WibTime.toWibWall(_serverClock.now());
    _year = initialYear ?? nowWall.year;
    _month = initialMonth ?? nowWall.month;
  }

  final ScheduleRepository _scheduleRepository;
  final LeaveRepository _leaveRepository;
  final ServerClock _serverClock;

  late int _year;
  int get year => _year;

  late int _month;
  int get month => _month;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  JadwalMonth? _monthData;
  JadwalMonth? get monthData => _monthData;

  bool get isEmptyMonth =>
      _monthData != null &&
      !_isLoading &&
      _errorMessage == null &&
      !_monthData!.hasAnyEntry;

  int _requestToken = 0;
  bool _disposed = false;

  Future<void> load() async {
    final token = ++_requestToken;
    final reqYear = _year;
    final reqMonth = _month;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final scheduleFuture = _scheduleRepository.month(
      year: reqYear,
      month: reqMonth,
    );
    final leaveFuture = _leaveRepository.list();

    final scheduleResult = await scheduleFuture;
    final leaveResult = await leaveFuture;

    if (_disposed || token != _requestToken) return;

    if (scheduleResult case Error<List<ScheduleDay>>(:final error)) {
      _errorMessage = _messageFor(error);
      _isLoading = false;
      notifyListeners();
      return;
    }

    final scheduleDays = (scheduleResult as Ok<List<ScheduleDay>>).value;
    final leaves = switch (leaveResult) {
      Ok<List<LeaveRequest>>(:final value) => value,
      Error<List<LeaveRequest>>() => const <LeaveRequest>[],
    };

    _monthData = _assembleMonth(
      year: reqYear,
      month: reqMonth,
      scheduleDays: scheduleDays,
      leaves: leaves,
    );
    _isLoading = false;
    notifyListeners();
  }

  Future<void> previousMonth() {
    if (_month == 1) {
      _month = 12;
      _year--;
    } else {
      _month--;
    }
    return load();
  }

  Future<void> nextMonth() {
    if (_month == 12) {
      _month = 1;
      _year++;
    } else {
      _month++;
    }
    return load();
  }

  Future<void> selectPeriod({required int year, required int month}) {
    _year = year;
    _month = month;
    return load();
  }

  JadwalMonth _assembleMonth({
    required int year,
    required int month,
    required List<ScheduleDay> scheduleDays,
    required List<LeaveRequest> leaves,
  }) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final monthPrefix = '$y-$m';

    final scheduleByDate = <String, List<ScheduleShift>>{
      for (final day in scheduleDays) day.date: day.shifts,
    };
    final approvedLeaveByDate = _buildApprovedLeaveMap(
      leaves: leaves,
      year: year,
      month: month,
      daysInMonth: daysInMonth,
    );

    final days = <JadwalCalendarDay>[];
    var hasAnyEntry = false;

    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final d = day.toString().padLeft(2, '0');
      final iso = '$monthPrefix-$d';
      final shifts = scheduleByDate[iso] ?? const <ScheduleShift>[];
      final approvedLeave = approvedLeaveByDate[iso];
      if (approvedLeave != null || shifts.isNotEmpty) {
        hasAnyEntry = true;
      }
      days.add(
        JadwalCalendarDay(
          date: date,
          isoDate: iso,
          shifts: shifts,
          approvedLeave: approvedLeave,
        ),
      );
    }

    return JadwalMonth(
      year: year,
      month: month,
      days: List<JadwalCalendarDay>.unmodifiable(days),
      hasAnyEntry: hasAnyEntry,
    );
  }

  Map<String, LeaveRequest> _buildApprovedLeaveMap({
    required List<LeaveRequest> leaves,
    required int year,
    required int month,
    required int daysInMonth,
  }) {
    final monthStart = DateTime.utc(year, month, 1);
    final monthEnd = DateTime.utc(year, month, daysInMonth);
    final map = <String, LeaveRequest>{};

    for (final request in leaves) {
      if (request.status != LeaveStatus.disetujui) continue;
      final start = _parseDateOnlyUtc(request.startDate);
      final end = _parseDateOnlyUtc(request.endDate);
      if (start == null || end == null || end.isBefore(start)) continue;

      final clampedStart = start.isBefore(monthStart) ? monthStart : start;
      final clampedEnd = end.isAfter(monthEnd) ? monthEnd : end;
      if (clampedEnd.isBefore(clampedStart)) continue;

      var cursor = clampedStart;
      while (!cursor.isAfter(clampedEnd)) {
        final cy = cursor.year.toString().padLeft(4, '0');
        final cm = cursor.month.toString().padLeft(2, '0');
        final cd = cursor.day.toString().padLeft(2, '0');
        final key = '$cy-$cm-$cd';
        map.putIfAbsent(key, () => request);
        cursor = cursor.add(const Duration(days: 1));
      }
    }

    return map;
  }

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

  String _messageFor(Exception error) {
    if (error is ApiException) {
      return ErrorMessages.forException(error);
    }
    return AppStrings.errorDefault;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
