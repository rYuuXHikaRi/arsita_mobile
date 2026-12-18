import 'package:flutter/painting.dart';

import '../../domain/models/leave.dart';
import '../core/strings/app_strings.dart';
import '../core/strings/leave_types.dart';
import '../core/themes/app_colors.dart';

/// User-facing Indonesian strings for Riwayat Presensi and Jadwal Kerja.
///
/// Sources: `../Web/client_web/scan.html` (HTML L8285-8417, JS L9063-11600)
/// and `.agents/plan/05-records.md`.
abstract final class RecordsStrings {
  // Shared
  static const String dash = '-';
  static const String seeDetail = 'Lihat Detail';
  static const String colonIn = 'Masuk';
  static const String colonOut = 'Pulang';
  static const String statusPrefix = 'Status';

  // Riwayat Presensi
  static const String riwayatTitle = 'Riwayat Presensi';
  static const String rekapTitle = 'Rekap Kehadiran';
  static const String totalAttendanceLabel = 'TOTAL KEHADIRAN';
  static const String emptyMonthAttendance =
      'Belum ada data presensi pada bulan ini.';

  static String rekapMonthLabel(String monthYear) => 'Kehadiran $monthYear';

  // Riwayat legend (web scan.html:L8310-8315)
  static const String legendComplete = 'Lengkap';
  static const String legendLate = 'Telat masuk';
  static const String legendIncomplete = 'Belum absen pulang';
  static const String legendEmpty = 'Tidak ada absen';

  // Cell badges (web scan.html:L10259, L10283)
  static const String badgeLate = 'TL';
  static const String badgeIncomplete = 'BL';
  static const String badgeIncompleteLate = 'BL/TL';

  // Leave status icons on Riwayat cells (web scan.html:L9712-9719)
  static const String leaveIconPending = '⏳';
  static const String leaveIconRejected = '×';
  static const String leaveIconCancelled = '—';

  // Leave display labels (web scan.html:L9698-9710)
  static String leaveDisplayLabel(String type) {
    final value = type.trim();
    return switch (value) {
      LeaveTypes.tahunan => 'Cuti Tahunan',
      LeaveTypes.melahirkan => 'Cuti Melahirkan',
      LeaveTypes.sakit => 'Sakit',
      LeaveTypes.izin || LeaveTypes.izinOldSpelling => 'Izin',
      LeaveTypes.haji => 'Cuti Haji',
      LeaveTypes.umroh => 'Cuti Umroh',
      LeaveTypes.dinasLuar => 'Dinas Luar',
      _ => value.isEmpty ? 'Cuti / Izin' : value,
    };
  }

  static String leaveStatusLabel(LeaveStatus status, String rawText) {
    return switch (status) {
      LeaveStatus.disetujui => 'Disetujui',
      LeaveStatus.menunggu => 'Menunggu Persetujuan',
      LeaveStatus.ditolak => 'Ditolak',
      LeaveStatus.dibatalkan => 'Dibatalkan',
      LeaveStatus.unknown =>
        rawText.trim().isEmpty ? 'Menunggu Persetujuan' : rawText.trim(),
    };
  }

  // Day detail status labels (web scan.html:L10231-10303)
  static const String statusNoAttendance = 'Tidak ada absen';
  static const String statusIncomplete = 'Absen Belum Lengkap';
  static const String statusIncompleteLate = 'Belum Lengkap + Telat';
  static const String statusLate = 'Lengkap tapi Telat';
  static const String statusComplete = 'Lengkap & Tepat';
  static const String statusInProgress = 'Sedang Bertugas';
  static const String statusInProgressLate = 'Sedang Bertugas · Telat';

  // Day detail #popupKet titles (web scan.html:L10236-10308)
  static const String ketTitleNoAttendance = 'Tidak ada data presensi';
  static const String ketTitleIncomplete = 'Absen belum lengkap';
  static const String ketTitleIncompleteLate =
      'Absen belum lengkap, masuk telat';
  static const String ketTitleLate = 'Absen lengkap, tapi masuk telat';
  static const String ketTitleComplete = 'Absen lengkap dan tepat waktu';
  static const String ketTitleInProgress = 'Presensi masuk tercatat hari ini';
  static const String ketTitleInProgressLate =
      'Presensi masuk tercatat hari ini, telat';
  static const String autoClosedNote = 'Ditutup otomatis';

  static String sessionLabel(int index) => 'Sesi $index';
  static String lateMinutesNote(int minutes) => 'Telat $minutes menit';

  // Leave note card (web scan.html:L9828-9874)
  static const String leavePeriodLabel = 'Periode';
  static const String leaveReasonLabel = 'Alasan';
  static const String leaveRejectionLabel = 'Alasan Ditolak';
  static const String leavePresentOverrideNote =
      'Tanggal ini tetap dihitung sebagai hadir karena terdapat presensi masuk.';

  static String leavePeriodRange(String startDate, String endDate) =>
      '$startDate s/d $endDate';

  // National holiday banner & detail (web scan.html:L8320-8369, L9316-9474, L9788-9826)
  static const String holidayTitle = 'Hari Libur Nasional';
  static const String jointLeaveTitle = 'Cuti Bersama';
  static const String holidayEmpty =
      'Tidak ada hari libur nasional pada bulan ini.';
  static const String holidayFlagEmoji = '🇮🇩';
  static const String holidayOnDutyTitle = 'Bertugas di Hari Libur';
  static const String holidayNotePresent =
      'Pegawai tetap tercatat melakukan presensi pada tanggal merah ini. Status dan jam presensi tetap ditampilkan seperti biasa.';
  static const String holidayNoteAbsent =
      'Tanggal ini merupakan tanggal merah. Tidak ada data presensi yang perlu ditampilkan jika pegawai memang tidak bertugas.';

  static String holidaySummaryTitle(int count) =>
      'Terdapat $count Hari Libur Nasional';

  // HUT Sitanala (web scan.html:L8335-8348, L9533-9625)
  static const String sitanalaEmoji = '🎂';
  static const String sitanalaSubtitle = 'Hari Spesial Sitanala';
  static const String sitanalaNotePresent =
      'Pegawai tetap tercatat melakukan presensi pada Hari Ulang Tahun Sitanala. Tanggal ini bukan hari libur, sehingga status presensi tetap dihitung seperti hari kerja biasa.';
  static const String sitanalaNoteAbsent =
      '28 Juli merupakan Hari Ulang Tahun Sitanala. Tanggal ini bukan hari libur dan kegiatan kerja tetap berjalan seperti biasa.';

  static String sitanalaTitle(int anniversary) =>
      'HUT Sitanala ke-$anniversary';
  static String sitanalaBannerDate(int year) =>
      '28 Juli $year • $sitanalaSubtitle';

  // Jadwal Kerja (web scan.html:L8372-8405)
  static const String jadwalTitle = 'Jadwal Kerja';
  static const String jadwalLegendWork = 'Jadwal Kerja';
  static const String jadwalLegendNone = 'Tidak Ada Jadwal';
  static const String jadwalLegendLeave = 'Cuti / Izin';
  static const String jadwalEmptyMonth = 'Belum ada jadwal untuk bulan ini.';
  static const String shiftRowLabel = 'Shift';
  static const String shiftFriday = 'Jumat';
  static const String shiftSpecial = 'Khusus';

  /// Same names as the web: "Shift 1", "Shift 2", "Shift 3 (Malam)".
  static String shiftLabel(int? shiftNumber, {required bool isFriday}) {
    if (shiftNumber == 3) return 'Shift 3 (Malam)';
    if (shiftNumber != null) return 'Shift $shiftNumber';
    return isFriday ? shiftFriday : shiftSpecial;
  }

  /// Formats `d/m/yyyy` matching web `dateObj.toLocaleDateString("id-ID")`.
  static String shortNumericDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';

  /// Formats `Senin, 28 Juli 2026` for Sitanala / Holiday full date headings.
  static String fullIndonesianDate(DateTime date) {
    final weekday = const [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ][date.weekday - 1];
    final monthName = AppStrings.monthNames[date.month - 1];
    return '$weekday, ${date.day} $monthName ${date.year}';
  }

  /// Maps a national holiday name/type to its web fallback emoji (`scan.html:L9063-9096`).
  static String holidayEmoji(String name, {required bool isJoint}) {
    final value = name.toLowerCase();
    if (value.contains('yesus') ||
        value.contains('isa almasih') ||
        value.contains('isa al masih') ||
        value.contains('jumat agung') ||
        value.contains('kenaikan isa') ||
        value.contains('kenaikan yesus') ||
        value.contains('wafat isa') ||
        value.contains('wafat yesus') ||
        value.contains('paskah')) {
      return '✝️';
    }
    if (value.contains('natal')) return '🎄';
    if (value.contains('idul fitri') ||
        value.contains('idulfitri') ||
        value.contains('lebaran')) {
      return '🌙';
    }
    if (value.contains('idul adha') || value.contains('iduladha')) return '🐑';
    if (value.contains('maulid') ||
        value.contains('isra') ||
        value.contains('miraj') ||
        value.contains('mikraj') ||
        value.contains("mi'raj")) {
      return '🕌';
    }
    if (value.contains('muharam') || value.contains('hijriah')) return '🌙';
    if (value.contains('nyepi')) return '🕉️';
    if (value.contains('waisak')) return '☸️';
    if (value.contains('kemerdekaan')) return '🇮🇩';
    if (value.contains('pancasila')) return '🦅';
    if (value.contains('buruh')) return '🛠️';
    if (value.contains('imlek')) return '🏮';
    if (value.contains('tahun baru')) return '🎆';
    if (isJoint || value.contains('cuti bersama')) return '🧳';
    return '📅';
  }

  /// Theme icon backgrounds matching `scan.html:L9185-9222` & `L3766-3795`.
  static Color holidayThemeIconBg(String name, {required bool isJoint}) {
    final value = name.toLowerCase();
    if (value.contains('yesus') ||
        value.contains('isa almasih') ||
        value.contains('isa al masih') ||
        value.contains('jumat agung') ||
        value.contains('paskah') ||
        value.contains('natal')) {
      return AppColors.holidayIconChristian;
    }
    if (value.contains('idul') ||
        value.contains('lebaran') ||
        value.contains('maulid') ||
        value.contains('isra') ||
        value.contains('miraj') ||
        value.contains('mikraj') ||
        value.contains("mi'raj") ||
        value.contains('muharam') ||
        value.contains('hijriah')) {
      return AppColors.holidayIconIslam;
    }
    if (value.contains('nyepi')) return AppColors.holidayIconHindu;
    if (value.contains('waisak')) return AppColors.holidayIconBuddhist;
    if (value.contains('imlek')) return AppColors.holidayIconChinese;
    if (value.contains('kemerdekaan') ||
        value.contains('pancasila') ||
        value.contains('buruh')) {
      return AppColors.holidayIconNational;
    }
    if (value.contains('tahun baru')) return AppColors.holidayIconNewYear;
    if (isJoint || value.contains('cuti bersama')) {
      return AppColors.holidayIconJoint;
    }
    return AppColors.holidayIconNational;
  }
}
