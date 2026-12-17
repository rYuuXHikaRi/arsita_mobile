import 'package:flutter/material.dart';

import '../strings/leave_types.dart';
import '../themes/app_colors.dart';

/// Which calendar a leave colour is for. Riwayat and Jadwal draw the same
/// four common types alike and the other four differently.
enum LeaveSurface { riwayat, jadwal }

/// Colour and short code of a leave type, so no screen types them by hand.
///
/// Look a type up by the name the API sends (`GET /v1/leave/types`,
/// "Tahunan", "Melahirkan", "Sakit", "Izin", "Haji", "Umroh", "Dinas Luar").
/// An unknown type falls back to the "other" style with code `CK`.
///
/// Codes come from web scan.html:11568-11582 `kodeCuti`, the style keys from
/// scan.html:11584-11598 `classCuti`, the colours from scan.html:2546-2600
/// (Riwayat) and 1835-1856 plus 4226-4252 (Jadwal).
///
/// ```dart
/// final style = LeaveTypeStyle.of('Sakit');
/// Container(decoration: BoxDecoration(gradient: style.gradient),
///     child: Text(style.code, style: TextStyle(color: style.textColor)));
/// ```
class LeaveTypeStyle {
  const LeaveTypeStyle._({
    required this.type,
    required this.code,
    required this.gradient,
    required this.textColor,
  });

  /// The type name this style was looked up with, trimmed.
  final String type;

  /// Two-letter badge code (CT, CM, CS, CI, CH, CU, DL) or CK for others.
  final String code;
  final Gradient gradient;

  /// Colour for text drawn on [gradient].
  final Color textColor;

  /// True when [type] is not one of the seven known types.
  bool get isFallback => code == _otherCode;

  static const String _otherCode = LeaveTypes.codeOther;

  /// Style for [type] on [surface].
  static LeaveTypeStyle of(
    String type, {
    LeaveSurface surface = LeaveSurface.riwayat,
  }) {
    final name = type.trim();
    final jadwal = surface == LeaveSurface.jadwal;
    switch (name) {
      case LeaveTypes.tahunan:
        return LeaveTypeStyle._(
          type: name,
          code: LeaveTypes.codeTahunan,
          gradient: AppColors.leaveTahunan,
          textColor: AppColors.leaveTahunanText,
        );
      case LeaveTypes.melahirkan:
        return LeaveTypeStyle._(
          type: name,
          code: LeaveTypes.codeMelahirkan,
          gradient: AppColors.leaveMelahirkan,
          textColor: AppColors.white,
        );
      case LeaveTypes.sakit:
        return LeaveTypeStyle._(
          type: name,
          code: LeaveTypes.codeSakit,
          gradient: AppColors.leaveSakit,
          textColor: AppColors.white,
        );
      case LeaveTypes.izin:
      case LeaveTypes.izinOldSpelling:
        return LeaveTypeStyle._(
          type: name,
          code: LeaveTypes.codeIzin,
          gradient: AppColors.leaveIzin,
          textColor: AppColors.white,
        );
      case LeaveTypes.haji:
        return LeaveTypeStyle._(
          type: name,
          code: LeaveTypes.codeHaji,
          gradient: jadwal ? AppColors.leaveJadwalHaji : AppColors.leaveHaji,
          textColor: jadwal ? AppColors.leaveJadwalHajiText : AppColors.white,
        );
      case LeaveTypes.umroh:
        return LeaveTypeStyle._(
          type: name,
          code: LeaveTypes.codeUmroh,
          gradient: jadwal ? AppColors.leaveJadwalUmroh : AppColors.leaveUmroh,
          textColor: jadwal ? AppColors.leaveJadwalUmrohText : AppColors.white,
        );
      case LeaveTypes.dinasLuar:
        return LeaveTypeStyle._(
          type: name,
          code: LeaveTypes.codeDinasLuar,
          gradient: jadwal
              ? AppColors.leaveJadwalDinasLuar
              : AppColors.leaveDinasLuar,
          textColor: jadwal
              ? AppColors.leaveJadwalDinasLuarText
              : AppColors.white,
        );
      default:
        return LeaveTypeStyle._(
          type: name,
          code: _otherCode,
          gradient: jadwal ? AppColors.leaveJadwalOther : AppColors.leaveOther,
          textColor: jadwal ? AppColors.leaveJadwalOtherText : AppColors.white,
        );
    }
  }
}
