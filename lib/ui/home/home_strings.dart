/// Indonesian copy and configuration maps for the Beranda (`Home`) screen.
abstract final class HomeStrings {
  /// Picks the daily quote bucket for a shift number. Never shown on screen:
  /// the screens say "Shift 1", "Shift 2" and "Shift 3 (Malam)", like the web.
  static const Map<int, String> shiftNames = {1: 'Pagi', 2: 'Sore', 3: 'Malam'};

  /// Loading & error states
  static const String loadingAttendance = 'Memuat data kehadiran...';
  static const String loadAttendanceError = 'Gagal memuat data kehadiran.';

  /// App-only notice banners
  static const String sessionExpiringBanner =
      'Sesi login Anda akan berakhir kurang dari 24 jam. Silakan login ulang setelah keluar.';
  static const String offlineNoticeBanner =
      'Mode luring: sebagian data mungkin belum terbaru.';
  static const String locationCheckButton = 'Uji Integritas Lokasi';

  /// Scan button labels (`scan.html:8235`, `8099`, `14095`, `js/scan.js:788`)
  static const String startScan = 'Mulai Scan';
  static const String retryScan = 'Scan Lagi';
  static String cooldownScan(int seconds) => 'Scan Lagi ($seconds dtk)';
  static const String completeScan = 'Presensi Lengkap';

  /// Status card titles & hints (`scan.html:8242-8243`, `14208-14305`, `js/scan.js:765,793`)
  static const String statusIdleMessage = 'Silakan klik Mulai Scan untuk absen';
  static const String statusIdleHint =
      'Setelah kamera terbuka, arahkan ke barcode presensi di dalam bingkai';
  static const String statusProcessingMessage = 'Mengirim presensi';
  static const String statusProcessingHint =
      'Mohon tunggu, Sistem sedang mengirim absensi Anda.';
  static const String statusSuccessDefault = 'Presensi berhasil';
  static const String statusSuccessHint = 'Data presensi berhasil diproses';
  static const String statusAutoClosedDefault =
      'Shift lama telah ditutup. Silakan scan ulang untuk masuk.';
  static const String statusAutoClosedHint =
      'Silakan scan lagi untuk mencatat masuk shift baru.';
  static const String statusCooldownDefault = 'Scan terlalu cepat.';
  static String statusCooldownMessage(int seconds) =>
      'Tunggu $seconds detik sebelum bisa absen lagi.';
  static const String statusCooldownHint =
      'Scan kembali setelah hitung mundur selesai.';
  static const String statusStoppedMessage = 'Scan dihentikan';
  static const String statusStoppedHint =
      'Tekan Scan Lagi untuk mencoba presensi kembali.';
  static const String statusFailedDefault = 'Presensi gagal';
  static const String statusLocationErrorHint =
      'Mohon aktifkan lokasi/GPS Anda terlebih dahulu, lalu coba presensi kembali.';
  static const String statusDeviceErrorHint =
      'Silakan logout kemudian login kembali, lalu coba presensi kembali.';
  static const String statusOtherErrorHint =
      'Silakan periksa pesan di atas lalu coba kembali.';
  static const String statusUncertainMessage = 'Status presensi belum pasti';
  static const String statusUncertainHint =
      'Memeriksa data terbaru dari server...';

  /// Attendance tiles & night shift (`scan.html:8264,8274`, `js/scan.js:977,1038`)
  static const String jamMasukLabel = 'Jam Masuk';
  static const String jamPulangLabel = 'Jam Pulang';
  static const String notCheckedIn = 'Belum presensi';
  static String nightShiftFrom(String date) => 'Shift malam dari $date';
  static const String forgottenCheckOut =
      'Presensi pulang shift sebelumnya belum dilakukan';

  /// Daily quote greeting prefixes (`scan.html:13559-13572`)
  static const String greetingMorning = 'Selamat pagi';
  static const String greetingNoon = 'Selamat siang';
  static const String greetingAfternoon = 'Selamat sore';
  static const String greetingNight = 'Selamat malam';
  static const String defaultUserName = 'Pegawai';
  static const String shellFallbackUser = 'User';
  static const String openQuoteMark = '“';
  static const String closeQuoteMark = '”';
}
