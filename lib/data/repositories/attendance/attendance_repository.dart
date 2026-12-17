import '../../../domain/models/attendance.dart';
import '../../../utils/result.dart';

/// Source of truth for attendance status, history, and QR scan submission.
abstract class AttendanceRepository {
  Future<Result<TodayScheduleStatus>> today();

  Future<Result<List<AttendanceHistoryRecord>>> history({
    required String from,
    required String to,
    int page = 1,
    int perPage = 20,
  });

  /// Every scan of one calendar month, newest first.
  ///
  /// [month] is 1 to 12. The repository reads all pages (`per_page` 100) and
  /// follows `has_more`, so the caller gets the whole month or an error, never
  /// a partial list.
  Future<Result<List<AttendanceHistoryRecord>>> monthHistory({
    required int year,
    required int month,
  });

  /// Days with attendance between [from] and [to] (`YYYY-MM-DD`, at most 366
  /// days apart).
  Future<Result<AttendanceSummary>> summary({
    required String from,
    required String to,
  });

  Future<Result<ScanResult>> submitScan(ScanSubmission submission);
}
