import 'package:flutter/material.dart';

import '../../../domain/models/leave.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/leave_type_style.dart';
import '../../core/widgets/status_badge.dart';
import '../leave_strings.dart';

/// Maps a [LeaveRequest] status to the kit's [StatusBadge.leave].
StatusBadge buildLeaveStatusBadge(LeaveRequest request) {
  return switch (request.status) {
    LeaveStatus.menunggu => StatusBadge.leave(
      LeaveBadgeKind.pending,
      label: LeaveStrings.statusPendingLabel,
    ),
    LeaveStatus.disetujui => StatusBadge.leave(
      LeaveBadgeKind.approved,
      label: request.statusText,
    ),
    LeaveStatus.ditolak => StatusBadge.leave(
      LeaveBadgeKind.rejected,
      label: request.statusText,
    ),
    LeaveStatus.dibatalkan || LeaveStatus.unknown => StatusBadge.leave(
      LeaveBadgeKind.cancelled,
      label: request.statusText,
    ),
  };
}

/// Displays the leave type name together with its [LeaveTypeStyle] code pill.
class LeaveTypeTag extends StatelessWidget {
  const LeaveTypeTag({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final style = LeaveTypeStyle.of(type);
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.s6,
      runSpacing: AppSpacing.s4,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s6,
            vertical: AppSpacing.s2,
          ),
          decoration: BoxDecoration(
            gradient: style.gradient,
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          child: Text(
            style.code,
            style: AppText.caption.copyWith(color: style.textColor),
          ),
        ),
        Text(type, textAlign: TextAlign.end, style: AppText.label),
      ],
    );
  }
}
