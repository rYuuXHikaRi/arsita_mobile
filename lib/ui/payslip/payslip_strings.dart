/// Screen text of the Slip Gaji feature. The guard exempts this file.
///
/// Every string carries its web source as `web <file>:<lines> "<text>"`.
/// Proposed pending-state text is marked `PENDING APPROVAL`.
abstract final class PayslipStrings {
  /// web scan.html:8558 "Slip Gaji"
  static const String title = 'Slip Gaji';

  /// web scan.html:8561 "Pilih periode slip gaji yang ingin diunduh"
  static const String periodSubtitle =
      'Pilih periode slip gaji yang ingin diunduh';

  /// web scan.html:8569 "NIP"
  static const String nipLabel = 'NIP';

  /// web scan.html:8580 "Bulan & Tahun"
  static const String periodLabel = 'Bulan & Tahun';

  /// APP-ONLY: title passed to shared `PeriodPickerDialog`.
  static const String pickPeriodTitle = 'Pilih Periode Slip Gaji';

  /// web scan.html:8607 "Lihat Slip Gaji"
  static const String viewPayslip = 'Lihat Slip Gaji';

  /// web scan.html:8623 "Masukkan PIN"
  static const String pinTitle = 'Masukkan PIN';

  /// web scan.html:12698-12699
  static String pinInfo(String monthName, int year) =>
      'Masukkan PIN untuk melihat slip gaji $monthName $year';

  /// web scan.html:8647 "Kembali"
  static const String backLabel = 'Kembali';

  /// web scan.html:12738 "Slip Gaji Tidak Dapat Dibuka"
  static const String errorTitle = 'Slip Gaji Tidak Dapat Dibuka';

  /// web js/account.js:758 "OK"
  static const String ok = 'OK';

  /// PENDING APPROVAL(D5): reserved preview title when ticket succeeds.
  static const String previewReservedTitle = 'Pratinjau Belum Tersedia';

  /// PENDING APPROVAL(D5): reserved preview message (no PHP host call).
  static String previewReservedMessage(String monthName, int year) =>
      'Tiket slip gaji periode $monthName $year telah terverifikasi, tetapi pratinjau dan unduh PDF belum diaktifkan pada versi ini.';

  /// Formats `YYYY-MM` period payload (`api-contract.md:51`).
  static String formatPeriodCode(int year, int month) =>
      '$year-${month.toString().padLeft(2, '0')}';

  /// Formats a PIN lockout countdown next to an error message.
  static String errorWithCountdown(String message, int seconds) =>
      '$message (${seconds}s)';
}
