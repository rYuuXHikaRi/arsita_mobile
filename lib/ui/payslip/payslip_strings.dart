import '../../utils/iso_date.dart';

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

  // ---- Payslip preview (plan 06b, Design/07-slip-gaji/preview.md). The wording
  // is the web's where it has one and the plan's otherwise; the human reads it.

  /// Design/07-slip-gaji/preview.md "Periode Desember 2026"
  static String previewPeriod(String monthName, int year) =>
      'Periode $monthName $year';

  /// Plan 06b "hint ... Cubit 2 jari atau gunakan + / - jika tulisan kurang terlihat"
  static const String zoomHint =
      'Cubit 2 jari atau gunakan + / - jika tulisan kurang terlihat';

  /// APP-ONLY: screen-reader names of the zoom and header buttons.
  static const String zoomInLabel = 'Perbesar';
  static const String zoomOutLabel = 'Perkecil';
  static String zoomResetLabel(int percent) =>
      'Zoom $percent persen. Ketuk untuk kembali ke 100 persen';
  static const String fullscreenLabel = 'Layar penuh';
  static const String exitFullscreenLabel = 'Keluar dari layar penuh';

  /// Plan 06b "Download Slip Gaji"
  static const String downloadLabel = 'Download Slip Gaji';

  /// Plan 06b "Memuat slip gaji..."
  static const String previewLoading = 'Memuat slip gaji...';

  /// Design/07-slip-gaji/preview.md "Slip gaji tidak ditemukan"
  static const String notFoundTitle = 'Slip gaji tidak ditemukan';

  /// APP-ONLY: the short reason line under [notFoundTitle].
  static const String notFoundReason = 'Berkas slip gaji tidak dapat dibuka.';

  /// Plan 06b "Halaman N dari M"
  static String pageOf(int page, int total) => 'Halaman $page dari $total';

  /// APP-ONLY: a page that could not be drawn.
  static const String pageFailed = 'Halaman ini tidak dapat ditampilkan.';

  /// Plan 06b "Slip gaji disimpan."
  static const String saved = 'Slip gaji disimpan.';

  /// APP-ONLY: the file picker or the write failed.
  static const String saveFailed =
      'Slip gaji tidak dapat disimpan. Silakan coba lagi.';

  /// Plan 06b "slip-gaji-YYYY-MM.pdf"
  static String fileName(String period) => 'slip-gaji-$period.pdf';

  /// Formats `YYYY-MM` period payload (`api-contract.md:51`).
  static String formatPeriodCode(int year, int month) =>
      IsoDate.month(year, month);

  /// Formats a PIN lockout countdown next to an error message.
  static String errorWithCountdown(String message, int seconds) =>
      '$message (${seconds}s)';
}
