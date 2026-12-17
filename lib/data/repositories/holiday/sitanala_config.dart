/// Computed HUT Sitanala anniversary entry for a calendar month.
final class SitanalaSpecialDate {
  const SitanalaSpecialDate({required this.date, required this.anniversary});

  /// `YYYY-MM-DD`.
  final String date;
  final int anniversary;
}

/// Single configuration source for the RSUP Dr. Sitanala founding date (D2).
///
/// Web source: `scan.html:L9533-9547` (`month === 7`, `28 Juli`, `year - 1951`).
abstract final class SitanalaConfig {
  /// Founding date of RSUP Dr. Sitanala (28 July 1951).
  static final DateTime foundingDate = DateTime(1951, 7, 28);

  /// Returns the HUT Sitanala special date if [month] matches the founding
  /// month and [year] is strictly after the founding year, else `null`.
  static SitanalaSpecialDate? forMonth({
    required int year,
    required int month,
  }) {
    if (month != foundingDate.month) return null;
    final anniversary = year - foundingDate.year;
    if (anniversary < 1) return null;

    final iso =
        '${year.toString().padLeft(4, '0')}-'
        '${foundingDate.month.toString().padLeft(2, '0')}-'
        '${foundingDate.day.toString().padLeft(2, '0')}';
    return SitanalaSpecialDate(date: iso, anniversary: anniversary);
  }
}
