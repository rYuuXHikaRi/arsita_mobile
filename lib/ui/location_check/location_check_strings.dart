/// Indonesian copy for the debug/demo location integrity diagnostic screen.
abstract final class LocationCheckStrings {
  static const String appBarTitle = 'Uji Integritas Lokasi';
  static const String loadingChecking =
      'Memeriksa lokasi dan sinyal perangkat...';
  static const String checkFailed = 'Gagal memeriksa integritas lokasi.';
  static const String loadingPreparing = 'Menyiapkan pemeriksaan...';
  static const String recheckButton = 'Periksa Ulang';

  static const String verdictAcceptedTitle = 'Lokasi Diterima';
  static const String verdictRejectedTitle = 'Lokasi Ditolak';
  static const String openLocationSettings = 'Buka Pengaturan Lokasi';
  static const String openAppSettings = 'Buka Pengaturan Aplikasi';

  static const String fixCardTitle = 'Detail Titik Lokasi';
  static const String coordinatesLabel = 'Koordinat';
  static const String accuracyLabel = 'Akurasi';
  static const String samplesLabel = 'Sampel segar';
  static const String isMockedLabel = 'Lokasi tiruan (isMocked)';
  static const String fixTimeLabel = 'Waktu titik';
  static const String yes = 'Ya';
  static const String no = 'Tidak';

  static const String signalsCardTitle = 'Sinyal Perangkat';
  static const String developerOptionsLabel = 'Opsi pengembang';
  static const String adbLabel = 'USB debugging (ADB)';
  static const String mockSwitchLabel = 'Sakelar lokasi tiruan (API 21-22)';
  static const String sdkVersionLabel = 'Versi SDK Android';
  static const String unknown = 'Tidak diketahui';
  static const String active = 'Aktif';
  static const String inactive = 'Nonaktif';

  static String accuracyMeters(double meters) =>
      '${meters.toStringAsFixed(1)} m';
  static String coordinatesValue(double lat, double lng) =>
      '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
  static String androidApi(int sdkInt) => 'API $sdkInt';
}
