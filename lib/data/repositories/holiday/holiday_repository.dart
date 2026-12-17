import '../../../utils/result.dart';

/// A single national holiday or joint leave ("cuti bersama") row.
final class HolidayEntry {
  const HolidayEntry({
    required this.date,
    required this.name,
    required this.isJoint,
  });

  /// `YYYY-MM-DD`.
  final String date;
  final String name;
  final bool isJoint;
}

/// Source of truth for Indonesian national holidays (D2 hybrid).
///
/// Takes a calendar [year] so a future remote implementation backed by
/// `GET /v1/holidays` can replace or wrap the bundled asset implementation
/// without changing callers.
abstract class HolidayRepository {
  /// Returns all known holidays in [year], sorted chronologically.
  /// Years with no known data return an empty list.
  Future<Result<List<HolidayEntry>>> holidaysForYear(int year);
}
