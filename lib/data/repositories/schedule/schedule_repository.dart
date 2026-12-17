import '../../../domain/models/attendance.dart';
import '../../../utils/result.dart';

/// Scheduled shifts for a single calendar date (`YYYY-MM-DD`).
final class ScheduleDay {
  const ScheduleDay({
    required this.date,
    required this.source,
    required this.shifts,
  });

  /// `YYYY-MM-DD`.
  final String date;

  /// `'individu'` or `'divisi'`.
  final String source;
  final List<ScheduleShift> shifts;
}

/// Source of truth for monthly employee work schedules (`GET /v1/schedule`).
abstract class ScheduleRepository {
  /// Returns every scheduled day in [year]/[month] (`month` 1 to 12).
  Future<Result<List<ScheduleDay>>> month({
    required int year,
    required int month,
  });
}
