import '../../../domain/models/attendance.dart';
import '../../../utils/result.dart';
import '../../../utils/wib_time.dart';
import 'schedule_repository.dart';

/// In-memory [ScheduleRepository] for demo builds.
///
/// Generates weekday schedules (Mon–Thu Shift 1 `07:30–14:30`, Fri special
/// `07:30–16:30` with `shift == null`, Sat–Sun unscheduled).
class DemoScheduleRepository implements ScheduleRepository {
  const DemoScheduleRepository();

  @override
  Future<Result<List<ScheduleDay>>> month({
    required int year,
    required int month,
  }) async {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final days = <ScheduleDay>[];

    for (var day = 1; day <= daysInMonth; day++) {
      final dateWall = DateTime.utc(year, month, day);
      final iso =
          '${year.toString().padLeft(4, '0')}-'
          '${month.toString().padLeft(2, '0')}-'
          '${day.toString().padLeft(2, '0')}';

      if (dateWall.weekday == DateTime.saturday ||
          dateWall.weekday == DateTime.sunday) {
        days.add(ScheduleDay(date: iso, source: 'divisi', shifts: const []));
        continue;
      }

      final isFriday = dateWall.weekday == DateTime.friday;
      final start = DateTime.utc(
        year,
        month,
        day,
        7,
        30,
      ).subtract(WibTime.wibOffset);
      final end = DateTime.utc(
        year,
        month,
        day,
        isFriday ? 16 : 14,
        30,
      ).subtract(WibTime.wibOffset);

      days.add(
        ScheduleDay(
          date: iso,
          source: 'divisi',
          shifts: [
            ScheduleShift(shift: isFriday ? null : 1, start: start, end: end),
          ],
        ),
      );
    }

    return Result.ok(List<ScheduleDay>.unmodifiable(days));
  }
}
