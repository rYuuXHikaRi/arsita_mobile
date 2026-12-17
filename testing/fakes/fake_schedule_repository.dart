import 'package:arsita_mobile/data/repositories/schedule/schedule_repository.dart';
import 'package:arsita_mobile/utils/result.dart';

/// Configurable in-memory fake [ScheduleRepository] for unit and widget tests.
class FakeScheduleRepository implements ScheduleRepository {
  FakeScheduleRepository({Map<String, List<ScheduleDay>>? initialMonths})
    : _months = Map.of(initialMonths ?? const {});

  final Map<String, List<ScheduleDay>> _months;
  final List<({int year, int month})> requestedMonths = [];

  Result<List<ScheduleDay>>? nextMonthResult;
  int monthCalls = 0;

  String _key(int year, int month) =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';

  void setMonth(int year, int month, List<ScheduleDay> days) {
    _months[_key(year, month)] = List.unmodifiable(days);
  }

  @override
  Future<Result<List<ScheduleDay>>> month({
    required int year,
    required int month,
  }) async {
    monthCalls++;
    requestedMonths.add((year: year, month: month));
    if (nextMonthResult != null) {
      final result = nextMonthResult!;
      nextMonthResult = null;
      return result;
    }
    return Result.ok(_months[_key(year, month)] ?? const []);
  }
}
