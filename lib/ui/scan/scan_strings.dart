/// Indonesian copy for the fullscreen QR scanner (`ScanScreen`) and `ScanViewModel`.
abstract final class ScanStrings {
  /// Top instruction card (`scan.html:8205-8206`, `04-attendance.md:29`)
  static const String scanningTitle = 'Arahkan ke barcode presensi';
  static const String preparingTitle = 'Menyiapkan kamera...';
  static const String topSubtitle = 'Posisikan barcode di dalam bingkai';
  static const String simulasiBadge = 'SIMULASI';

  /// Bottom controls (`scan.html:8194-8196, 8231`)
  static const String backButton = 'Kembali';
  static const String backSemantics = 'Kembali tanpa scan';
  static const String bottomHint =
      'Pastikan barcode terlihat jelas dan tidak terpotong';

  /// Feedback overlay states (`scan.html:16046-16220`, `04-attendance.md:43-53`)
  static const String sendingTitle = 'Mengirim presensi...';
  static const String sendingMessage = 'Mohon tunggu, data sedang diproses';
  static const String successTitle = 'Presensi berhasil';
  static const String autoClosedTitle = 'Shift Lama Ditutup';
  static const String autoClosedMessage =
      'Shift sebelumnya telah ditutup otomatis. Silakan scan lagi untuk mencatat masuk shift baru.';
  static const String uncertainTitle = 'Status presensi belum pasti';
  static const String uncertainMessage =
      'Koneksi terputus saat mengirim. Silakan cek riwayat pada beranda.';
  static const String qrInactiveTitle = 'QR Tidak Aktif';
  static const String invalidQrTitle = 'QR Tidak Sah';
  static const String invalidQrDefault = 'QR bukan kode ARSITA.';
  static const String cooldownTitle = 'Scan terlalu cepat';
  static const String minWorkTitle = 'Belum Waktu Pulang';
  static String minWorkRemaining(String hoursMinutes) =>
      ' Sisa waktu kerja: $hoursMinutes.';
  static const String locationRejectedTitle = 'Lokasi Ditolak';
  static const String locationMissingTitle = 'Lokasi tidak ditemukan';
  static const String locationReadErrorMessage =
      'Gagal memeriksa lokasi perangkat. Silakan coba lagi.';
  static const String locationIssueTitle = 'Presensi Belum Dapat Dikirim';
  static const String locationIssueFallback =
      'Lokasi belum dapat diverifikasi.';
  static const String deviceInvalidTitle = 'Device tidak sah';
  static const String failedTitle = 'Presensi gagal';

  /// Camera & cancellation states (`js/scan.js:726`)
  static const String cameraDeniedTitle = 'Izin Kamera Ditolak';
  static const String cameraDeniedMessage =
      'Kamera ditolak atau tidak tersedia. Aktifkan izin kamera di Pengaturan.';
  static const String cameraUnavailableTitle = 'Kamera Tidak Tersedia';
  static const String cameraUnavailableMessage =
      'Kamera ditolak atau tidak tersedia. Pastikan tidak dipakai aplikasi lain.';
  static const String cancelledTitle = 'Pemindaian Dibatalkan';
  static const String cancelledMessage =
      'Pemindaian dihentikan sebelum QR selesai diproses.';

  /// Action buttons
  static const String openLocationSettings = 'Buka Pengaturan Lokasi';
  static const String openAppSettings = 'Buka Pengaturan Aplikasi';
  static const String retryButton = 'Coba Lagi';
  static const String rescanButton = 'Pindai Ulang';
}
