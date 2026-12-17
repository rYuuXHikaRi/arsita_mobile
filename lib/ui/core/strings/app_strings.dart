/// Shared Indonesian words used by more than one screen.
///
/// Text that belongs to one feature lives in that feature's strings file.
/// Text for API error codes lives in `error_messages.dart`.
abstract final class AppStrings {
  /// web scan.html:8350 "Tutup"
  static const String close = 'Tutup';

  /// web scan.html:14635 "Batal"
  static const String cancel = 'Batal';

  /// Retry button on error views. Existing app copy (kept).
  static const String retry = 'Coba lagi';

  /// Default loading message. Existing app copy (kept).
  static const String loading = 'Memuat...';

  /// Default empty-state message. Existing app copy (kept).
  static const String emptyDefault = 'Belum ada data.';

  /// Default error message when no code is known. Existing app copy (kept).
  static const String errorDefault = 'Terjadi kesalahan. Silakan coba lagi.';

  /// Badge shown while fake repositories are active. App-only, no web source.
  static const String demoBadge = 'DEMO';

  /// Text next to the demo badge. App-only, no web source.
  static const String demoMessage = 'Data simulasi aktif';

  /// Screen-reader name for a close button.
  static const String closeSemantics = close;

  /// Month names, January first.
  /// web scan.html:10407 "Januari", "Februari", "Maret", "April", "Mei", "Juni",
  static const List<String> monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  /// Short weekday names, Sunday first.
  /// web scan.html:8927 "Min", "Sen", "Sel", "Rab", "Kam", "Jum", "Sab"
  static const List<String> weekdayShort = [
    'Min',
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
  ];

  /// "14 Desember 2026" for screen readers and headings.
  static String fullDate(DateTime date) =>
      '${date.day} ${monthNames[date.month - 1]} ${date.year}';

  /// "Desember 2026".
  static String monthYear(int year, int month) =>
      '${monthNames[month - 1]} $year';

  /// Period picker labels.
  /// web scan.html:14613-14615 "Pilih Periode Riwayat"
  static const String pickPeriodRiwayat = 'Pilih Periode Riwayat';

  /// web scan.html:14613-14615 "Pilih Periode Jadwal"
  static const String pickPeriodJadwal = 'Pilih Periode Jadwal';

  /// web scan.html:14618-14631 "Bulan"
  static const String month = 'Bulan';

  /// web scan.html:14618-14631 "Tahun"
  static const String year = 'Tahun';

  /// web scan.html:14633-14642 "Tampilkan"
  static const String show = 'Tampilkan';

  /// Calendar bar button names for screen readers. Not in the web (it uses
  /// the characters "<" and ">").
  static const String previousMonth = 'Bulan sebelumnya';
  static const String nextMonth = 'Bulan berikutnya';
  static const String changePeriod = 'Ubah periode';

  /// PIN keypad names for screen readers. The web keys are unnamed divs.
  static const String pinBackspace = 'Hapus satu digit';
  static const String pinClear = 'Bersihkan PIN';
  static String pinDigit(String digit) => 'Angka $digit';

  /// Key faces. web index.html:199-212 "onclick"
  static const String pinBackspaceGlyph = '⌫';
  static const String pinClearGlyph = 'C';
  static String pinDigits(int entered, int total) =>
      'PIN $entered dari $total digit';
}
