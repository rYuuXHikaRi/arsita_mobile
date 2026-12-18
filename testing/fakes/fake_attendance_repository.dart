import 'dart:async';

import 'package:arsita_mobile/data/repositories/attendance/attendance_repository.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/attendance.dart';
import 'package:arsita_mobile/utils/result.dart';

/// Configurable in-memory fake [AttendanceRepository] for unit and widget tests.
class FakeAttendanceRepository implements AttendanceRepository {
  FakeAttendanceRepository({
    TodayScheduleStatus? initialToday,
    List<AttendanceHistoryRecord>? initialHistory,
  }) : _today =
           initialToday ??
           TodayScheduleStatus(
             status: TodayAttendanceStatus.belum,
             openSince: null,
             lastScan: null,
             earliestCheckout: null,
             scheduleDate: '2026-12-14',
             scheduleSource: 'individu',
             shifts: [
               ScheduleShift(
                 shift: 1,
                 start: DateTime.utc(2026, 12, 14, 1, 0),
                 end: DateTime.utc(2026, 12, 14, 10, 0),
               ),
             ],
           ),
       _history = List.of(initialHistory ?? const []);

  TodayScheduleStatus _today;
  final List<AttendanceHistoryRecord> _history;
  final List<ScanSubmission> submissions = [];

  Result<TodayScheduleStatus>? nextTodayResult;
  Result<List<AttendanceHistoryRecord>>? nextHistoryResult;
  Result<List<AttendanceHistoryRecord>>? nextMonthHistoryResult;
  Result<AttendanceSummary>? nextSummaryResult;
  Result<ScanResult>? nextScanResult;
  FutureOr<Result<ScanResult>> Function(ScanSubmission submission, int attempt)?
  onSubmitScan;

  int todayCalls = 0;
  int historyCalls = 0;
  int monthHistoryCalls = 0;
  int summaryCalls = 0;
  final List<({int year, int month})> monthHistoryRequests = [];
  final List<({String from, String to})> summaryRequests = [];
  AttendanceSummary _summary = const AttendanceSummary(
    days: [],
    daysPresent: 0,
  );
  int submitCalls = 0;

  void setToday(TodayScheduleStatus today) {
    _today = today;
  }

  void setSummary(AttendanceSummary summary) {
    _summary = summary;
  }

  void setHistory(List<AttendanceHistoryRecord> records) {
    _history
      ..clear()
      ..addAll(records);
  }

  @override
  Future<Result<TodayScheduleStatus>> today() async {
    todayCalls++;
    return nextTodayResult ?? Result.ok(_today);
  }

  @override
  Future<Result<List<AttendanceHistoryRecord>>> history({
    required String from,
    required String to,
    int page = 1,
    int perPage = 20,
  }) async {
    historyCalls++;
    if (page > 1) return const Result.ok([]);
    return nextHistoryResult ??
        Result.ok(List<AttendanceHistoryRecord>.unmodifiable(_history));
  }

  @override
  Future<Result<List<AttendanceHistoryRecord>>> monthHistory({
    required int year,
    required int month,
  }) async {
    monthHistoryCalls++;
    monthHistoryRequests.add((year: year, month: month));
    return nextMonthHistoryResult ??
        Result.ok(List<AttendanceHistoryRecord>.unmodifiable(_history));
  }

  /// Scriptable server recap. `null` answers "not available".
  MonthlyRecap? monthlyRecapValue;
  int monthlyRecapCalls = 0;

  @override
  Future<Result<MonthlyRecap>> monthlyRecap({
    required int year,
    required int month,
  }) async {
    monthlyRecapCalls++;
    final recap = monthlyRecapValue;
    if (recap == null) {
      return const Result.error(
        ApiException(code: ApiErrorCode.notFound, message: 'Tidak ditemukan'),
      );
    }
    return Result.ok(recap);
  }

  @override
  Future<Result<AttendanceSummary>> summary({
    required String from,
    required String to,
  }) async {
    summaryCalls++;
    summaryRequests.add((from: from, to: to));
    return nextSummaryResult ?? Result.ok(_summary);
  }

  @override
  Future<Result<ScanResult>> submitScan(ScanSubmission submission) async {
    submitCalls++;
    submissions.add(submission);
    final handler = onSubmitScan;
    if (handler != null) {
      return handler(submission, submitCalls);
    }
    if (nextScanResult != null) {
      return nextScanResult!;
    }
    final now = DateTime.utc(2026, 12, 14, 1, 2);
    return Result.ok(
      ScanResult(
        attendanceId: submitCalls,
        status: 'masuk',
        scannedAt: now,
        autoClosed: false,
        message: 'Masuk berhasil',
        retryAfterSeconds: 30,
      ),
    );
  }
}
