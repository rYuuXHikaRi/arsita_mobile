/// Screen text of the Akun feature. The guard exempts this file.
///
/// Every string carries its web source as `web <file>:<lines> "<text>"`.
/// Strings that exist only in the app are marked `APP-ONLY` (or
/// `PENDING APPROVAL` for proposed pending-state copy).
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

  /// web js/account.js:189 "Perbarui data diri dan kepegawaian Anda."
  static const String editDialogDescription =
      'Perbarui data diri dan kepegawaian Anda.';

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

  /// web js/account.js:194 "Kembali ke atas"
  static const String scrollToTop = 'Kembali ke atas';

  /// web js/account.js:203 "Data Diri"
  static const String tabDataDiri = 'Data Diri';

  /// web js/account.js:207 "Foto Profil"
  static const String tabFotoProfil = 'Foto Profil';

  /// web js/account.js:993 "Memuat profil Anda..."
  static const String loadingProfile = 'Memuat profil Anda...';

  /// web js/account.js:1022 "Gagal memuat profil Anda."
  static const String loadProfileFailed = 'Gagal memuat profil Anda.';

  /// web js/account.js:262 "Muat Ulang"
  static const String reload = 'Muat Ulang';

  /// web js/account.js:347 "Kembali"
  static const String back = 'Kembali';

  /// web js/account.js:348 "Simpan Data"
  static const String saveData = 'Simpan Data';

  /// web js/account.js:883 "Menyimpan..."
  static const String savingData = 'Menyimpan...';

  /// web js/account.js:1054 "Menyimpan perubahan..."
  static const String savingChanges = 'Menyimpan perubahan...';

  /// web js/account.js:276 "Data Diri"
  static const String sectionPersonal = 'Data Diri';

  /// web js/account.js:277 "Data Kepegawaian"
  static const String sectionEmployment = 'Data Kepegawaian';

  /// web js/account.js:278 "SIP"
  static const String sectionSip = 'SIP';

  /// web js/account.js:5, 299 "Nama dengan Gelar *"
  static const String fieldName = 'Nama dengan Gelar *';

  /// web js/account.js:6 "Nama tanpa Gelar"
  static const String fieldRealName = 'Nama tanpa Gelar';

  /// web js/account.js:7 "Tanggal Lahir"
  static const String fieldBirthDate = 'Tanggal Lahir';

  /// web js/account.js:8 "Jenis Kelamin"
  static const String fieldGender = 'Jenis Kelamin';

  /// web js/account.js:8 "Laki-laki"
  static const String genderMale = 'Laki-laki';

  /// web js/account.js:8 "Perempuan"
  static const String genderFemale = 'Perempuan';

  /// API gender codes (`api-contract.md:32`).
  static const String genderCodeMale = 'L';
  static const String genderCodeFemale = 'P';

  /// APP-ONLY(D4 demo): demo SIMRS employee display name.
  static const String simrsDemoEmployeeName = 'Pegawai Simulasi';

  /// web js/account.js:9 "Email"
  static const String fieldEmail = 'Email';

  /// web js/account.js:10 "Telepon"
  static const String fieldPhone = 'Telepon';

  /// web js/account.js:11 "NIK"
  static const String fieldNik = 'NIK';

  /// web js/account.js:325 "Isi 16 digit angka atau kosongkan, lalu tekan Simpan Data."
  static const String nikHint =
      'Isi 16 digit angka atau kosongkan, lalu tekan Simpan Data.';

  /// web js/account.js:12 "Jabatan"
  static const String fieldPosition = 'Jabatan';

  /// web js/account.js:13 "NIP"
  static const String fieldNip = 'NIP';

  /// web js/account.js:14 "Divisi"
  static const String fieldDivision = 'Divisi';

  /// web js/account.js:15 "Status Pegawai"
  static const String fieldEmploymentStatus = 'Status Pegawai';

  /// web js/account.js:16 "Tipe Pegawai"
  static const String fieldEmployeeType = 'Tipe Pegawai';

  /// web js/account.js:372 "-- Pilih ... --"
  static String selectHint(String label) => '-- Pilih $label --';

  /// APP-ONLY(api-contract.md:32): shown when `options.employee_types` is empty.
  static const String employeeTypeUnavailableHint =
      'Daftar tipe pegawai belum tersedia di server.';

  /// web js/account.js:19 "Nomor SIP"
  static const String fieldSipNumber = 'Nomor SIP';

  /// web js/account.js:20 "Tanggal Kedaluwarsa"
  static const String fieldSipValidUntil = 'Tanggal Kedaluwarsa';

  /// web js/account.js:287 "Surat Izin Praktik"
  static const String sipDescription = 'Surat Izin Praktik';

  /// web js/account.js:801
  static const String sipDoctorDescription =
      'Nomor SIP terhubung ke SIMRS. Gunakan Simpan Nomor SIP untuk memperbaruinya. Tanggal kedaluwarsa disimpan melalui Simpan Data.';

  /// web js/account.js:335 "Simpan Nomor SIP"
  static const String saveSipNumber = 'Simpan Nomor SIP';

  /// web js/account.js:879 "Menyimpan Nomor SIP..."
  static const String savingSipNumber = 'Menyimpan Nomor SIP...';

  /// web js/account.js:338 "Muat Ulang Profil"
  static const String reloadProfile = 'Muat Ulang Profil';

  /// web js/account.js:859 "Nomor SIP berhasil disimpan."
  static const String sipSaved = 'Nomor SIP berhasil disimpan.';

  /// web js/account.js:864 "Nomor SIP belum dapat disimpan."
  static const String sipSaveFailed = 'Nomor SIP belum dapat disimpan.';

  /// web js/account.js:860 "Nomor SIP tersimpan"
  static const String sipSavedTitle = 'Nomor SIP tersimpan';

  /// web js/account.js:866 "Nomor SIP belum dikonfirmasi"
  static const String sipFailedTitle = 'Nomor SIP belum dikonfirmasi';

  /// web js/account.js:839-840
  static const String sipTooLongError =
      'Nomor SIP maksimal 60 karakter dan tidak boleh berisi karakter kontrol.';

  /// web js/account.js:1036 "Nama dengan gelar wajib diisi."
  static const String nameRequiredError = 'Nama dengan gelar wajib diisi.';

  /// Server limit (`api-contract.md:124`).
  static const String nameTooLongError =
      'Nama dengan gelar maksimal 200 karakter.';

  /// Server limit (`api-contract.md:124`).
  static const String realNameTooLongError =
      'Nama tanpa gelar maksimal 150 karakter.';

  /// Server limit (`api-contract.md:124`).
  static const String emailInvalidError = 'Format email belum sesuai.';

  /// Server limit (`api-contract.md:124`).
  static const String emailTooLongError = 'Email maksimal 50 karakter.';

  /// web js/account.js:1037
  static const String phoneInvalidError =
      'Telepon hanya boleh berisi angka, spasi, +, -, titik, dan tanda kurung.';

  /// Server limit (`api-contract.md:124`).
  static const String phoneTooLongError = 'Telepon maksimal 20 karakter.';

  /// Server limit (`api-contract.md:125`).
  static const String positionTooLongError = 'Jabatan maksimal 50 karakter.';

  /// Server limit (`api-contract.md:125`).
  static const String nipTooLongError = 'NIP maksimal 50 karakter.';

  /// web js/account.js:1039-1040
  static const String nikInvalidError =
      'NIK harus berisi tepat 16 angka dan tidak boleh seluruhnya nol, atau dikosongkan.';

  /// web js/account.js:1076 "Profil berhasil diperbarui."
  static const String profileSaved = 'Profil berhasil diperbarui.';

  /// web js/account.js:1077 "Berhasil"
  static const String successTitle = 'Berhasil';

  /// web js/account.js:1081 "Profil belum tersimpan"
  static const String profileSaveFailedTitle = 'Profil belum tersimpan';

  /// APP-ONLY(no-change): shown if user taps Simpan Data with no edits.
  static const String noProfileChanges = 'Belum ada perubahan data profil.';

  /// APP-ONLY(D9): app version label on Edit Profil.
  static String appVersion(String version) => 'Versi aplikasi $version';

  /// web js/account.js:232
  static const String photoHelp =
      'Unggah foto atau ambil selfie, atur crop, lalu tekan Simpan Foto. Foto disimpan terpisah dari data profil (maksimal 200 KB).';

  /// web js/account.js:241 "Unggah / Ambil Selfie"
  static const String photoPick = 'Unggah / Ambil Selfie';

  /// web js/account.js:244 "Simpan Foto"
  static const String photoSave = 'Simpan Foto';

  /// web js/account.js:250 "Hapus Foto"
  static const String photoRemove = 'Hapus Foto';

  /// web js/account.js:652
  static const String photoDraftNotice =
      'Foto belum disimpan. Tekan Simpan Foto untuk menyimpan.';

  /// web js/account.js:672 "Menyimpan foto..."
  static const String photoSaving = 'Menyimpan foto...';

  /// web js/account.js:678 "Foto profil berhasil disimpan."
  static const String photoSaved = 'Foto profil berhasil disimpan.';

  /// web js/account.js:685 "Foto belum tersimpan"
  static const String photoSaveFailedTitle = 'Foto belum tersimpan';

  /// web js/account.js:721 "Menghapus foto profil..."
  static const String photoRemoving = 'Menghapus foto profil...';

  /// web js/account.js:727 "Foto profil dihapus."
  static const String photoRemoved = 'Foto profil dihapus.';

  /// web js/account.js:732 "Foto belum dihapus"
  static const String photoRemoveFailedTitle = 'Foto belum dihapus';

  /// PENDING APPROVAL(CR-T4-4): shown if image_picker is not yet wired.
  static const String photoPickerPending =
      'Pemilih foto belum tersedia pada build ini.';

  /// APP-ONLY(D4, js/account.js:235-243): native source chooser for Foto Profil.
  static const String photoSourceTitle = 'Pilih Sumber Foto';

  /// web js/account.js:238 capture="user"
  static const String photoSourceCamera = 'Ambil Selfie';

  /// web js/account.js:235-241 file picker
  static const String photoSourceGallery = 'Pilih dari Galeri';

  /// APP-ONLY: shown if ImagePicker throws a PlatformException (camera/gallery denied).
  static const String photoPickFailed =
      'Foto tidak dapat diambil. Periksa izin kamera atau galeri lalu coba lagi.';

  /// web js/account.js:630
  static const String photoTooLarge =
      'Foto tidak dapat dikompres di bawah 200 KB. Coba foto lain.';

  /// web js/account.js:563
  static const String photoInvalid =
      'Foto tidak dapat dibaca. Pilih gambar lain.';

  /// web js/account.js:758 "OK"
  static const String ok = 'OK';

  // ---- Reset PIN (`scan.html:8759-8795, 10804-10909`) ----

  /// web scan.html:8769 "PIN Lama"
  static const String pinOldLabel = 'PIN Lama';

  /// web scan.html:8770 "Masukkan PIN saat ini"
  static const String pinOldHint = 'Masukkan PIN saat ini';

  /// web scan.html:8774 "PIN Baru"
  static const String pinNewLabel = 'PIN Baru';

  /// web scan.html:8775 "6 digit angka". The length follows the server.
  static String pinNewHint(int min, int max) =>
      min == max ? '$min digit angka' : '$min sampai $max digit angka';

  /// web scan.html:8779 "Konfirmasi PIN"
  static const String pinConfirmLabel = 'Konfirmasi PIN';

  /// web scan.html:8780 "Ulangi PIN"
  static const String pinConfirmHint = 'Ulangi PIN';

  /// web scan.html:8784 "PIN harus berupa angka minimal 6 digit". The length
  /// follows the server, which allows one length or a range.
  static String pinRuleNote(int min, int max) => min == max
      ? 'PIN harus berupa angka $min digit'
      : 'PIN harus berupa angka $min sampai $max digit';

  /// web scan.html:8788 "Simpan PIN"
  static const String pinSubmit = 'Simpan PIN';

  /// web scan.html:10814 "Oops"
  static const String pinOopsTitle = 'Oops';

  /// web scan.html:10815 "PIN lama, PIN baru, dan konfirmasi wajib diisi"
  static const String pinAllRequired =
      'PIN lama, PIN baru, dan konfirmasi wajib diisi';

  /// web scan.html:10823 "PIN Tidak Valid"
  static const String pinInvalidTitle = 'PIN Tidak Valid';

  /// web scan.html:10824 "PIN harus berupa angka"
  static const String pinDigitsOnly = 'PIN harus berupa angka';

  /// web scan.html:10832 "PIN Terlalu Pendek"
  static const String pinTooShortTitle = 'PIN Terlalu Pendek';

  /// web scan.html:10833 "PIN minimal 6 digit"
  static String pinMinLength(int min) => 'PIN minimal $min digit';

  /// Not in the web (approved 2026-12-18). A new PIN longer than the server
  /// allows (6 unless the web says otherwise) is refused before it is sent.
  static const String pinTooLongTitle = 'PIN Terlalu Panjang';
  static String pinMaxLength(int max) => 'PIN maksimal $max digit';

  /// web scan.html:10841 "Konfirmasi Salah"
  static const String pinMismatchTitle = 'Konfirmasi Salah';

  /// web scan.html:10842 "Konfirmasi PIN tidak sama"
  static const String pinMismatch = 'Konfirmasi PIN tidak sama';

  /// web scan.html:10884 "Gagal"
  static const String pinFailedTitle = 'Gagal';

  /// web scan.html:10894 "PIN berhasil diubah"
  static const String pinChangedDefault = 'PIN berhasil diubah';

  // ---- Akses SIMRS (`scan_simrs.html`, `js/scan_simrs.js`) ----

  /// web scan_simrs.html:33 "AKSES SIMRS"
  static const String simrsEyebrow = 'AKSES SIMRS';

  /// web scan_simrs.html:34 "Masuk ke SIMRS"
  static const String simrsHeading = 'Masuk ke SIMRS';

  /// web scan_simrs.html:35 "Pindai QR pada layar komputer untuk melanjutkan login."
  static const String simrsHeroDescription =
      'Pindai QR pada layar komputer untuk melanjutkan login.';

  /// web scan_simrs.html:36 / Design landing.md "Mulai Scan"
  static const String simrsStartScan = 'Mulai Scan';

  /// web Design landing.md "Scan Lagi"
  static const String simrsScanAgain = 'Scan Lagi';

  /// web scan_simrs.html:37 "Riwayat akses"
  static const String simrsHistory = 'Riwayat akses';

  /// web scan_simrs.html:39 "Memeriksa akses akun Anda…"
  static const String simrsChecking = 'Memeriksa akses akun Anda…';

  /// web scan_simrs.html:50 "Menyiapkan informasi akses SIMRS."
  static const String simrsPreparing = 'Menyiapkan informasi akses SIMRS.';

  /// web scan_simrs.html:52 "Muat ulang akses"
  static const String simrsReload = 'Muat ulang akses';

  /// web Design landing.md "Tekan Mulai Scan, lalu arahkan kamera ke QR Akses SIMRS."
  static const String simrsReadyNotice =
      'Tekan Mulai Scan, lalu arahkan kamera ke QR Akses SIMRS.';

  /// web scan_simrs.html:71 "ARSITA · RSUP Dr. Sitanala"
  static const String simrsFooter = 'ARSITA · RSUP Dr. Sitanala';

  /// web scan_simrs.html:88 "Riwayat akses SIMRS"
  static const String simrsHistoryTitle = 'Riwayat akses SIMRS';

  /// web scan_simrs.html:83 "Pindai QR SIMRS"
  static const String simrsScanTitle = 'Pindai QR SIMRS';

  /// web scan_simrs.html:59 "Pilih akses SIMRS"
  static const String simrsDoctorLoginTitle = 'Pilih akses SIMRS';

  /// web scan_simrs.html:56 "Akses SIMRS disetujui"
  static const String simrsApprovedTitle = 'Akses SIMRS disetujui';

  /// APPROVED 2026-12-17: honest pending message when server lacks SIMRS scan/history/doctor login.
  static const String simrsPendingNotice =
      'Fitur Akses SIMRS belum tersedia. Silakan hubungi Tim EDP.';

  /// APP-ONLY(D4 demo): simulated SIMRS failure text.
  static const String simrsDemoFailed =
      'Simulasi gagal: pemindaian QR SIMRS tidak dapat diproses.';

  /// APP-ONLY(D4 demo): simulated SIMRS approval text.
  static const String simrsDemoApproved =
      'Simulasi berhasil: akses SIMRS disetujui (mode demo).';
}
