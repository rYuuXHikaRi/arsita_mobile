import 'dart:async';

import '../../../data/repositories/holiday/holiday_repository.dart';
import '../../../utils/result.dart';
import '../../../utils/wib_time.dart';

/// Answers synchronously whether a day is a national holiday or joint leave.
///
/// The Home screen picks its daily quote while building, so it cannot wait for
/// the asynchronous [HolidayRepository]. The first question about a year starts
/// loading that year; until it arrives the answer is "no", then it is
/// right. A year that fails to load stays "no", as in the web, which falls back
/// to an empty list (`scan.html:13868-13894`).
///
/// Any row for the day counts, joint leave included (`scan.html:13890`).
class HolidayDayLookup {
  HolidayDayLookup(this._repository);

  final HolidayRepository _repository;
  final Set<String> _dates = <String>{};
  final Set<int> _requestedYears = <int>{};

  /// True when [instant], read as a WIB date, has a holiday row.
  bool contains(DateTime instant) {
    final year = WibTime.toWibWall(instant).year;
    if (_requestedYears.add(year)) unawaited(_load(year));
    return _dates.contains(WibTime.formatIsoDate(instant));
  }

  Future<void> _load(int year) async {
    final result = await _repository.holidaysForYear(year);
    if (result is Ok<List<HolidayEntry>>) {
      _dates.addAll(result.value.map((entry) => entry.date));
    }
  }
}
