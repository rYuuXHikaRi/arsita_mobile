import 'package:flutter/foundation.dart';

import '../../../../data/repositories/attendance/attendance_repository.dart';
import '../../../../data/repositories/holiday/holiday_repository.dart';
import '../../../../data/repositories/holiday/sitanala_config.dart';
import '../../../../data/repositories/leave/leave_repository.dart';
import '../../../../data/repositories/schedule/schedule_repository.dart';
import '../../../../data/services/api/api_exception.dart';
import '../../../../domain/models/attendance.dart';
import '../../../../domain/models/leave.dart';
import '../../../../domain/use_cases/build_attendance_month_use_case.dart';
import '../../../../utils/result.dart';
import '../../../../utils/wib_time.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/strings/error_messages.dart';

/// ViewModel driving the Riwayat Presensi calendar overlay.
class RiwayatViewModel extends ChangeNotifier {
  RiwayatViewModel({
    required AttendanceRepository attendanceRepository,
    required ScheduleRepository scheduleRepository,
    required LeaveRepository leaveRepository,
    required HolidayRepository holidayRepository,
    required BuildAttendanceMonthUseCase buildAttendanceMonthUseCase,
    required ServerClock serverClock,
    int? initialYear,
    int? initialMonth,
  }) : _attendanceRepository = attendanceRepository,
       _scheduleRepository = scheduleRepository,
       _leaveRepository = leaveRepository,
       _holidayRepository = holidayRepository,
       _buildAttendanceMonthUseCase = buildAttendanceMonthUseCase,
       _serverClock = serverClock {
    final nowWall = WibTime.toWibWall(_serverClock.now());
    _year = initialYear ?? nowWall.year;
    _month = initialMonth ?? nowWall.month;
  }

  final AttendanceRepository _attendanceRepository;
  final ScheduleRepository _scheduleRepository;
  final LeaveRepository _leaveRepository;
  final HolidayRepository _holidayRepository;
  final BuildAttendanceMonthUseCase _buildAttendanceMonthUseCase;
  final ServerClock _serverClock;

  late int _year;
  int get year => _year;

  late int _month;
  int get month => _month;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  AttendanceMonth? _monthData;
  AttendanceMonth? get monthData => _monthData;

  AttendanceSummary? _summary;
  AttendanceSummary? get summary => _summary;

  List<HolidayEntry> _holidays = const [];
  List<HolidayEntry> get holidays => _holidays;

  SitanalaSpecialDate? _sitanalaSpecial;
  SitanalaSpecialDate? get sitanalaSpecial => _sitanalaSpecial;

  int get daysPresent =>
      _summary?.daysPresent ?? _monthData?.presentDaysCount ?? 0;

  bool get hasNoAttendanceInMonth =>
      _monthData != null &&
      !_isLoading &&
      _errorMessage == null &&
      daysPresent == 0;

  int _requestToken = 0;
  bool _disposed = false;

  Future<void> load() async {
    final token = ++_requestToken;
    final reqYear = _year;
    final reqMonth = _month;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final lastDay = DateTime(reqYear, reqMonth + 1, 0).day;
    final y = reqYear.toString().padLeft(4, '0');
    final m = reqMonth.toString().padLeft(2, '0');
    final dEnd = lastDay.toString().padLeft(2, '0');
    final monthPrefix = '$y-$m';
    final fromIso = '$monthPrefix-01';
    final toIso = '$monthPrefix-$dEnd';

    final nextMonthDate = reqMonth == 12
        ? DateTime(reqYear + 1, 1, 1)
        : DateTime(reqYear, reqMonth + 1, 1);
    final ny = nextMonthDate.year.toString().padLeft(4, '0');
    final nm = nextMonthDate.month.toString().padLeft(2, '0');
    final nextFirstIso = '$ny-$nm-01';

    final monthHistoryFuture = _attendanceRepository.monthHistory(
      year: reqYear,
      month: reqMonth,
    );
    final nextDayHistoryFuture = _fetchNextDayRecords(nextFirstIso);
    final recapFuture = _attendanceRepository.monthlyRecap(
      year: reqYear,
      month: reqMonth,
    );
    final summaryFuture = _attendanceRepository.summary(
      from: fromIso,
      to: toIso,
    );
    final scheduleFuture = _scheduleRepository.month(
      year: reqYear,
      month: reqMonth,
    );
    final leaveFuture = _leaveRepository.list();
    final holidayFuture = _holidayRepository.holidaysForYear(reqYear);

    final monthHistoryResult = await monthHistoryFuture;
    final nextDayRecords = await nextDayHistoryFuture;
    final summaryResult = await summaryFuture;
    final recapResult = await recapFuture;
    final scheduleResult = await scheduleFuture;
    final leaveResult = await leaveFuture;
    final holidayResult = await holidayFuture;

    if (_disposed || token != _requestToken) return;

    if (monthHistoryResult case Error<List<AttendanceHistoryRecord>>(
      :final error,
    )) {
      _errorMessage = _messageFor(error);
      _isLoading = false;
      notifyListeners();
      return;
    }
    if (summaryResult case Error<AttendanceSummary>(:final error)) {
      _errorMessage = _messageFor(error);
      _isLoading = false;
      notifyListeners();
      return;
    }

    final monthRecords =
        (monthHistoryResult as Ok<List<AttendanceHistoryRecord>>).value;
    final summaryValue = (summaryResult as Ok<AttendanceSummary>).value;

    final scheduleDays = switch (scheduleResult) {
      Ok<List<ScheduleDay>>(:final value) => value,
      Error<List<ScheduleDay>>() => const <ScheduleDay>[],
    };
    final leaveList = switch (leaveResult) {
      Ok<List<LeaveRequest>>(:final value) => value,
      Error<List<LeaveRequest>>() => const <LeaveRequest>[],
    };
    // Without the server's recap the month uses the app's own lateness rule.
    final recap = switch (recapResult) {
      Ok<MonthlyRecap>(:final value) => value,
      Error<MonthlyRecap>() => null,
    };
    final yearHolidays = switch (holidayResult) {
      Ok<List<HolidayEntry>>(:final value) => value,
      Error<List<HolidayEntry>>() => const <HolidayEntry>[],
    };

    final monthHolidays = List<HolidayEntry>.unmodifiable(
      yearHolidays.where((h) => h.date.startsWith(monthPrefix)),
    );
    final sitanala = SitanalaConfig.forMonth(year: reqYear, month: reqMonth);

    final combinedHistory = _mergeHistory(monthRecords, nextDayRecords);
    final assembled = _buildAttendanceMonthUseCase(
      year: reqYear,
      month: reqMonth,
      history: combinedHistory,
      schedule: scheduleDays,
      leaves: leaveList,
      today: _serverClock.now(),
      holidays: monthHolidays,
      sitanalaSpecial: sitanala,
      recap: recap,
    );

    _monthData = assembled;
    _summary = summaryValue;
    _holidays = monthHolidays;
    _sitanalaSpecial = sitanala;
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

  Future<List<AttendanceHistoryRecord>> _fetchNextDayRecords(
    String nextFirstIso,
  ) async {
    final result = await _attendanceRepository.history(
      from: nextFirstIso,
      to: nextFirstIso,
      perPage: 100,
    );
    return switch (result) {
      Ok<List<AttendanceHistoryRecord>>(:final value) =>
        value
            .where((r) => WibTime.formatIsoDate(r.scannedAt) == nextFirstIso)
            .toList(growable: false),
      Error<List<AttendanceHistoryRecord>>() => const [],
    };
  }

  List<AttendanceHistoryRecord> _mergeHistory(
    List<AttendanceHistoryRecord> monthRecords,
    List<AttendanceHistoryRecord> nextDayRecords,
  ) {
    if (nextDayRecords.isEmpty) return monthRecords;
    final seenIds = <int>{for (final r in monthRecords) r.id};
    return [
      ...monthRecords,
      for (final r in nextDayRecords)
        if (seenIds.add(r.id)) r,
    ];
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
