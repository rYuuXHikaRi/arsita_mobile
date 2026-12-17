/// Indonesian copy for the startup location integrity gate screens.
abstract final class LocationGateStrings {
  static const String permissionTitle = 'Izin Lokasi Diperlukan';
  static const String permissionBody =
      'ARSITA memerlukan izin akses lokasi presisi untuk memverifikasi perangkat dan memastikan presensi dilakukan tanpa aplikasi lokasi tiruan.';
  static const String permissionContinue = 'Lanjutkan';
  static const String checkingDevice = 'Memeriksa perangkat...';

  static const String blockedTitle = 'Lokasi tiruan terdeteksi';
  static const String blockedBody =
      'Jangan gunakan aplikasi Fake GPS atau lokasi tiruan apa pun. Matikan aplikasi tersebut, lalu tekan Periksa ulang.';
  static const String blockedAndroid5Hint =
      'Pada Android 5.x, buka Pengaturan > Opsi pengembang lalu matikan opsi "Izinkan lokasi tiruan".';
  static const String recheckingButton = 'Memeriksa...';
  static const String recheckButton = 'Periksa ulang';
}
