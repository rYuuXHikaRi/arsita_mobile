import 'package:flutter/material.dart';

import '../themes/app_colors.dart';
import '../themes/app_radii.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';

/// Kinds of day status on the attendance detail (`.status-label`).
enum AttendanceBadgeKind { complete, late, incomplete, empty }

/// Kinds of leave request status (`.arsita-cuti-status`).
enum LeaveBadgeKind { pending, approved, rejected, cancelled }

/// A pill that names a status: "Lengkap & Tepat", "Menunggu", "Disetujui".
///
/// Colours are fixed per kind, so a screen never picks them. Use the named
/// constructors; the default constructor takes explicit colours for a status
/// the kit does not know.
///
/// The label is the semantic text; colour alone never carries the meaning.
///
/// ```dart
/// StatusBadge.leave(LeaveBadgeKind.pending, label: 'Menunggu')
/// StatusBadge.attendance(AttendanceBadgeKind.late, label: 'Lengkap tapi Telat')
/// ```
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.borderColor,
    this.style,
  });

  /// Day status on the attendance detail.
  /// web scan.html:1482-1508 ".status-label"
  factory StatusBadge.attendance(
    AttendanceBadgeKind kind, {
    Key? key,
    required String label,
  }) {
    final (bg, fg) = switch (kind) {
      AttendanceBadgeKind.complete => (
        AppColors.statusCompleteBg,
        AppColors.statusCompleteText,
      ),
      AttendanceBadgeKind.late => (
        AppColors.statusLateBg,
        AppColors.statusLateText,
      ),
      AttendanceBadgeKind.incomplete => (
        AppColors.statusIncompleteBg,
        AppColors.statusIncompleteText,
      ),
      AttendanceBadgeKind.empty => (
        AppColors.statusEmptyBg,
        AppColors.statusEmptyText,
      ),
    };
    return StatusBadge(
      key: key,
      label: label,
      background: bg,
      foreground: fg,
      style: AppText.statusLabel,
    );
  }

  /// Leave request status.
  /// web css/account.css:1008-1045 ".arsita-cuti-status"
  factory StatusBadge.leave(
    LeaveBadgeKind kind, {
    Key? key,
    required String label,
  }) {
    final (bg, fg, border) = switch (kind) {
      LeaveBadgeKind.pending => (
        AppColors.chipPendingBg,
        AppColors.chipPendingText,
        AppColors.chipBorder,
      ),
      LeaveBadgeKind.approved => (
        AppColors.chipApprovedBg,
        AppColors.chipApprovedText,
        AppColors.chipApprovedBorder,
      ),
      LeaveBadgeKind.rejected => (
        AppColors.chipRejectedBg,
        AppColors.chipRejectedText,
        AppColors.chipRejectedBorder,
      ),
      LeaveBadgeKind.cancelled => (
        AppColors.softFill,
        AppColors.chipNeutralText,
        AppColors.chipBorder,
      ),
    };
    return StatusBadge(
      key: key,
      label: label,
      background: bg,
      foreground: fg,
      borderColor: border,
      style: AppText.chip,
    );
  }

  final String label;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s10,
        vertical: AppSpacing.s6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: (style ?? AppText.chip).copyWith(color: foreground),
      ),
    );
  }
}
