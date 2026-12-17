/// Screen text of the Akun feature. The guard exempts this file.
///
/// Every string carries its web source as `web <file>:<lines> "<text>"`.
/// Strings that exist only in the app are marked `APP-ONLY`.
abstract final class AccountStrings {
  /// Title of the account menu.
  /// web js/account.js:167 "Pengaturan Akun"
  static const String menuTitle = 'Pengaturan Akun';

  /// Line under the title.
  /// web js/account.js:167 "Kelola profil dan keamanan akun Anda."
  static const String menuDescription = 'Kelola profil dan keamanan akun Anda.';

  /// Shown while the name is unknown.
  /// web js/account.js:900 "Akun Pegawai"
  static const String fallbackName = 'Akun Pegawai';

  /// web js/account.js:170 "Edit Profil"
  static const String editTitle = 'Edit Profil';

  /// web js/account.js:170 "Perbarui data diri dan kepegawaian"
  static const String editDescription = 'Perbarui data diri dan kepegawaian';

  /// web js/account.js:172 "Reset PIN"
  static const String resetTitle = 'Reset PIN';

  /// web js/account.js:172 "Ubah PIN untuk masuk ke aplikasi"
  static const String resetDescription = 'Ubah PIN untuk masuk ke aplikasi';

  /// web js/account.js:174 "Akses SIMRS"
  static const String simrsTitle = 'Akses SIMRS';

  /// web js/account.js:174 "Pindai QR untuk masuk ke SIMRS"
  static const String simrsDescription = 'Pindai QR untuk masuk ke SIMRS';

  /// web js/account.js:178 "Logout"
  static const String logoutTitle = 'Logout';

  /// web js/account.js:178 "Keluar dari akun Anda"
  static const String logoutDescription = 'Keluar dari akun Anda';

  /// Logout confirmation.
  /// web js/app.js:29 "Konfirmasi Logout"
  static const String logoutConfirmTitle = 'Konfirmasi Logout';

  /// web js/app.js:30 "Anda akan keluar dari akun ini."
  static const String logoutConfirmMessage = 'Anda akan keluar dari akun ini.';

  /// web js/app.js:34 "Ya, Logout"
  static const String logoutConfirmYes = 'Ya, Logout';

  /// Screen-reader name of the close button.
  /// web js/account.js:84 "Tutup "
  static String closeDialog(String title) => 'Tutup $title';

  /// Temporary text for an entry whose screen is not built yet (T4.3, T4.4).
  /// APP-ONLY(temporary): delete with the placeholder dialog in `account_overlay.dart`.
  static const String notBuiltYet = 'Segera hadir';
}
