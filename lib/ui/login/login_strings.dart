/// Indonesian UI strings for sign-in, session restore, and root app config.
abstract final class LoginStrings {
  /// web index.html:7 "<title>ARSITA | RSUP Dr. Sitanala</title>"
  static const String appTitle = 'ARSITA';

  /// web index.html:187 "<span class="badge-arsita">ARSITA</span>"
  static const String appBadge = 'ARSITA';

  /// web index.html:188 "<div class="subtitle">Absensi Pegawai RSUP Dr. Sitanala</div>"
  static const String subtitle = 'Absensi Pegawai RSUP Dr. Sitanala';

  /// web index.html:191 "<h3>Masukkan PIN</h3>"
  static const String prompt = 'Masukkan PIN';

  /// web index.html:196 "<span>Memproses...</span>"
  static const String processing = 'Memproses...';

  /// web js/app.js:112-113 "Login Berhasil" / "Selamat datang"
  static const String loginSuccessToast = 'Login Berhasil — Selamat datang';

  /// web js/app.js:123 "title: \"Login Gagal\""
  static const String errorTitleDefault = 'Login Gagal';

  /// Server checker (approved 2026-12-18). Shown when `GET /health` fails.
  static const String serverUnreachableTitle = 'Server Tidak Terjangkau';
  static const String serverUnreachableMessage =
      'Tidak dapat terkoneksi dengan server';
  static const String serverReadOnlyTitle = 'Server Belum Siap';
  static const String serverRecheck = 'Periksa Ulang';

  static const String errorTitlePinLimit = 'Terlalu Banyak Percobaan';
  static const String errorTitleDeviceMismatch = 'Perangkat Tidak Cocok';
  static const String errorTitleSessionExpired = 'Sesi Berakhir';

  static const String restoringSession = 'Memeriksa sesi...';
  static const String invalidServerConfig = 'Konfigurasi server tidak valid.';

  static String boundDeviceId(String deviceId) => 'ID Perangkat: $deviceId';
}
