/// Indonesian UI strings for the Pengajuan (leave & manual info) flow.
abstract final class LeaveStrings {
  // Chooser (scan.html:11623-11644; ui-design.md:20)
  static const String chooserTitle = 'Pilih Pengajuan';
  static const String chooseCuti = 'Cuti / Izin';
  static const String chooseManual = 'Manual';

  // Manual attendance info (scan.html:8448-8463)
  static const String manualTitle = 'Presensi Manual';
  static const String manualHeadline =
      'Pengajuan presensi manual tidak dilakukan melalui aplikasi ini.';
  static const String manualHelpPrefix = 'Silakan hubungi ';
  static const String manualHelpAdmin = 'Admin SDM';
  static const String manualHelpSuffix = ' untuk pengajuan.';

  // Leave form (scan.html:8466-8511, 10965-11118)
  static const String formTitle = 'Pengajuan Cuti / Izin / Sakit';
  static const String typeLabel = 'Jenis Pengajuan';
  static const String typeHint = '-- Pilih --';
  static const String startDateLabel = 'Tanggal Mulai';
  static const String endDateLabel = 'Tanggal Selesai';
  static const String dateHint = 'dd/mm/yyyy';
  static const String reasonLabel = 'Alasan Pengajuan';
  static const String reasonHint = 'Tuliskan alasan pengajuan...';
  static const String submitButton = 'Ajukan';
  static const String submittingLabel = 'Mengirim Pengajuan...';
  static const String viewHistoryButton = 'Lihat Riwayat Pengajuan';
  static const String loadingTypes = 'Memuat jenis pengajuan...';
  static const String noTypesAvailable =
      'Jenis pengajuan belum tersedia dari server.';

  // Form validation
  static const String validationTypeRequired =
      'Pilih jenis pengajuan terlebih dahulu.';
  static const String validationStartRequired =
      'Pilih tanggal mulai terlebih dahulu.';
  static const String validationEndRequired =
      'Pilih tanggal selesai terlebih dahulu.';
  static const String validationReasonRequired =
      'Alasan pengajuan wajib diisi.';
  static const String validationEndBeforeStart =
      'Tanggal selesai tidak boleh lebih awal dari tanggal mulai.';

  // Submit outcomes
  static const String submitSuccessToast = 'Pengajuan cuti berhasil dikirim.';
  static const String submitTimeoutCheck =
      'Koneksi melebihi batas waktu. Daftar pengajuan telah dimuat ulang—periksa apakah pengajuan Anda sudah masuk sebelum mencoba lagi.';

  // History (scan.html:8514-8543, 11186-11284)
  static const String historyTitle = 'Riwayat Pengajuan';
  static const String filterYearLabel = 'Filter Tahun:';
  static const String backToFormButton = 'Kembali ke Form';
  static const String loadingHistory = 'Memuat riwayat pengajuan...';
  static const String emptyAll = 'Belum ada pengajuan pada periode ini.';
  static String emptyForYear(int year) =>
      'Tidak ada pengajuan untuk tahun $year.';
  static const String colType = 'Jenis';
  static const String colStart = 'Mulai';
  static const String colEnd = 'Selesai';
  static const String colStatus = 'Status';
  static const String colAction = 'Aksi';
  static const String detailButton = 'Detail';
  static const String statusPendingLabel = 'Menunggu Persetujuan';

  // Detail & cancel (scan.html:8733-8756, 11354-11391)
  static const String detailTitle = 'Detail Pengajuan';
  static const String detailDateLabel = 'Tanggal';
  static const String detailReasonLabel = 'Alasan';
  static const String rejectionReasonLabel = 'Alasan Ditolak';
  static const String cancelRequestButton = 'Batalkan Pengajuan';
  static const String cancelConfirmTitle = 'Batalkan Pengajuan?';
  static const String cancelConfirmMessage =
      'Pengajuan yang dibatalkan tidak bisa dikembalikan';
  static const String cancelConfirmAction = 'Ya, Batalkan';
  static const String cancelSuccessToast = 'Pengajuan berhasil dibatalkan';

  static String dateRange(String start, String end) => '$start s/d $end';

  static const List<String> shortMonthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Formats `YYYY-MM-DD` as `dd MMM yyyy` (matching `toLocaleDateString('id-ID', {day:'2-digit', month:'short', year:'numeric'})`).
  static String formatShortDate(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length != 3) return isoDate;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null ||
        month == null ||
        day == null ||
        month < 1 ||
        month > 12) {
      return isoDate;
    }
    final dd = day.toString().padLeft(2, '0');
    return '$dd ${shortMonthNames[month - 1]} $year';
  }
}
