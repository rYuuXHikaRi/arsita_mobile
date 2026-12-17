import 'package:arsita_mobile/data/repositories/holiday/holiday_repository.dart';
import 'package:arsita_mobile/utils/result.dart';

/// Configurable in-memory fake [HolidayRepository] for unit and widget tests.
class FakeHolidayRepository implements HolidayRepository {
  FakeHolidayRepository({Map<int, List<HolidayEntry>>? initialByYear})
    : _byYear = Map.of(initialByYear ?? const {});

  final Map<int, List<HolidayEntry>> _byYear;
  final List<int> requestedYears = [];

  Result<List<HolidayEntry>>? nextResult;
  int calls = 0;

  void setYear(int year, List<HolidayEntry> entries) {
    _byYear[year] = List.unmodifiable(entries);
  }

  @override
  Future<Result<List<HolidayEntry>>> holidaysForYear(int year) async {
    calls++;
    requestedYears.add(year);
    if (nextResult != null) {
      final result = nextResult!;
      nextResult = null;
      return result;
    }
    return Result.ok(_byYear[year] ?? const []);
  }
}
