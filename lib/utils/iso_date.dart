/// `YYYY-MM-DD` and `YYYY-MM` strings for plain calendar dates.
///
/// The API sends and expects dates in this form (`api-contract.md`). These helpers
/// read the fields of the [DateTime] as they are, with no time zone conversion.
/// To read an *instant* as a WIB date, use `WibTime.formatIsoDate`.
abstract final class IsoDate {
  /// `2026-12-05` for 5 December 2026.
  static String of(DateTime date) =>
      '${month(date.year, date.month)}-${_two(date.day)}';

  /// `2026-12` for December 2026.
  static String month(int year, int month) =>
      '${year.toString().padLeft(4, '0')}-${_two(month)}';

  static String _two(int value) => value.toString().padLeft(2, '0');
}
