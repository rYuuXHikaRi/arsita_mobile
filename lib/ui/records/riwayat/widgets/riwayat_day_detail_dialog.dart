import 'package:flutter/material.dart';

import '../../../../domain/models/leave.dart';
import '../../../../domain/use_cases/build_attendance_month_use_case.dart';
import '../../../../utils/wib_time.dart';
import '../../../core/themes/app_colors.dart';
import '../../../core/themes/app_radii.dart';
import '../../../core/themes/app_sizes.dart';
import '../../../core/themes/app_spacing.dart';
import '../../../core/themes/app_text.dart';
import '../../../core/themes/app_theme.dart';
import '../../../core/widgets/arsita_dialog.dart';
import '../../../core/widgets/labeled_value_row.dart';
import '../../../core/widgets/leave_type_style.dart';
import '../../../core/widgets/status_badge.dart';
import '../../records_strings.dart';

/// Day detail dialog for Riwayat (`#popupTime`, `scan.html:L8408-8417, L10585-10684`).
class RiwayatDayDetailDialog extends StatelessWidget {
  const RiwayatDayDetailDialog({
    super.key,
    required this.day,
    this.useFullDateHeading = false,
  });

  final AttendanceMonthDay day;
  final bool useFullDateHeading;

  static Future<void> show(
    BuildContext context, {
    required AttendanceMonthDay day,
    bool useFullDateHeading = false,
  }) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
    return showDialog<void>(
      context: context,
      barrierColor: ext.scrimColor,
      builder: (_) => RiwayatDayDetailDialog(
        day: day,
        useFullDateHeading: useFullDateHeading,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final heading = useFullDateHeading
        ? RecordsStrings.fullIndonesianDate(day.date)
        : RecordsStrings.shortNumericDate(day.date);

    final hasAttendance = day.sessions.isNotEmpty;
    final masukText = day.firstCheckIn != null
        ? WibTime.formatTime(day.firstCheckIn!)
        : RecordsStrings.dash;
    final pulangText = day.lastCheckOut != null
        ? WibTime.formatTime(day.lastCheckOut!)
        : RecordsStrings.dash;

    final sitanalaOnly =
        !hasAttendance &&
        day.sitanala != null &&
        day.leave == null &&
        day.holiday == null;
    final holidayOnly =
        !hasAttendance && day.holiday != null && day.leave == null;
    final leaveOnly = !hasAttendance && day.leave != null;

    return ArsitaDialog(
      title: heading,
      style: ArsitaDialogStyle.plain,
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s6,
            children: [
              Text(
                '${RecordsStrings.statusPrefix}:',
                style: AppText.bodyLarge.copyWith(color: AppColors.primaryDark),
              ),
              _buildStatusBadge(
                hasAttendance: hasAttendance,
                sitanalaOnly: sitanalaOnly,
                holidayOnly: holidayOnly,
                leaveOnly: leaveOnly,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Center(
            child: Text(
              '${RecordsStrings.colonIn}: $masukText',
              style: AppText.bodyLarge.copyWith(color: AppColors.primaryDark),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Center(
            child: Text(
              '${RecordsStrings.colonOut}: $pulangText',
              style: AppText.bodyLarge.copyWith(color: AppColors.primaryDark),
            ),
          ),
          if (!sitanalaOnly && !holidayOnly && !leaveOnly) ...[
            const SizedBox(height: AppSpacing.s12),
            _AttendanceKetBox(day: day),
          ],
          if (day.holiday != null) ...[
            const SizedBox(height: AppSpacing.s10),
            _HolidayNoteCard(
              holidayName: day.holiday!.name,
              isJoint: day.holiday!.isJoint,
              hasAttendance: hasAttendance,
            ),
          ],
          if (day.sitanala != null) ...[
            const SizedBox(height: AppSpacing.s10),
            _SitanalaNoteCard(
              anniversary: day.sitanala!.anniversary,
              hasAttendance: hasAttendance,
            ),
          ],
          if (day.leave != null) ...[
            const SizedBox(height: AppSpacing.s10),
            _LeaveNoteCard(leave: day.leave!, hasAttendance: hasAttendance),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusBadge({
    required bool hasAttendance,
    required bool sitanalaOnly,
    required bool holidayOnly,
    required bool leaveOnly,
  }) {
    if (sitanalaOnly) {
      return StatusBadge.attendance(
        AttendanceBadgeKind.late,
        label: RecordsStrings.sitanalaTitle(day.sitanala!.anniversary),
      );
    }
    if (holidayOnly) {
      // TODO(kit-request CR-T2-2): web uses .status-belum (#dbeafe / #1e40af)
      return StatusBadge(
        label: day.holiday!.isJoint
            ? RecordsStrings.jointLeaveTitle
            : RecordsStrings.holidayTitle,
        background: AppColors.pulangTileBg,
        foreground: AppColors.incompleteStart,
        style: AppText.statusLabel,
      );
    }
    if (leaveOnly) {
      final leave = day.leave!;
      final label =
          '${RecordsStrings.leaveDisplayLabel(leave.type)} · ${RecordsStrings.leaveStatusLabel(leave.status, leave.statusText)}';
      return _leaveStatusBadge(leave.status, label);
    }
    if (!hasAttendance) {
      return StatusBadge.attendance(
        AttendanceBadgeKind.empty,
        label: RecordsStrings.statusNoAttendance,
      );
    }

    return switch (day.attendanceStatus!) {
      AttendanceDayStatus.complete => StatusBadge.attendance(
        AttendanceBadgeKind.complete,
        label: RecordsStrings.statusComplete,
      ),
      AttendanceDayStatus.late => StatusBadge.attendance(
        AttendanceBadgeKind.late,
        label: RecordsStrings.statusLate,
      ),
      AttendanceDayStatus.incomplete => StatusBadge(
        // TODO(kit-request CR-T2-2): #dbeafe / #1e40af from scan.html:L3751-3754
        label: RecordsStrings.statusIncomplete,
        background: AppColors.pulangTileBg,
        foreground: AppColors.incompleteStart,
        style: AppText.statusLabel,
      ),
      AttendanceDayStatus.incompleteLate => StatusBadge.attendance(
        AttendanceBadgeKind.late,
        label: RecordsStrings.statusIncompleteLate,
      ),
      AttendanceDayStatus.inProgress => StatusBadge.attendance(
        AttendanceBadgeKind.complete,
        label: RecordsStrings.statusInProgress,
      ),
      AttendanceDayStatus.inProgressLate => StatusBadge.attendance(
        AttendanceBadgeKind.late,
        label: RecordsStrings.statusInProgressLate,
      ),
    };
  }

  StatusBadge _leaveStatusBadge(LeaveStatus status, String label) {
    return switch (status) {
      LeaveStatus.disetujui => StatusBadge.leave(
        LeaveBadgeKind.approved,
        label: label,
      ),
      LeaveStatus.menunggu || LeaveStatus.unknown => StatusBadge.leave(
        LeaveBadgeKind.pending,
        label: label,
      ),
      LeaveStatus.ditolak => StatusBadge.leave(
        LeaveBadgeKind.rejected,
        label: label,
      ),
      LeaveStatus.dibatalkan => StatusBadge.leave(
        LeaveBadgeKind.cancelled,
        label: label,
      ),
    };
  }
}

class _AttendanceKetBox extends StatelessWidget {
  const _AttendanceKetBox({required this.day});

  final AttendanceMonthDay day;

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
    final sessions = day.sessions;

    final title = switch (day.attendanceStatus) {
      AttendanceDayStatus.complete => RecordsStrings.ketTitleComplete,
      AttendanceDayStatus.late => RecordsStrings.ketTitleLate,
      AttendanceDayStatus.incomplete => RecordsStrings.ketTitleIncomplete,
      AttendanceDayStatus.incompleteLate =>
        RecordsStrings.ketTitleIncompleteLate,
      AttendanceDayStatus.inProgress => RecordsStrings.ketTitleInProgress,
      AttendanceDayStatus.inProgressLate =>
        RecordsStrings.ketTitleInProgressLate,
      null => RecordsStrings.ketTitleNoAttendance,
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.r14),
        border: Border.all(color: AppColors.hairline),
        boxShadow: ext.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppText.label.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.s6),
          if (sessions.isEmpty) ...[
            const LabeledValueRow(
              label: RecordsStrings.colonIn,
              value: RecordsStrings.dash,
              showTopDivider: false,
            ),
            const LabeledValueRow(
              label: RecordsStrings.colonOut,
              value: RecordsStrings.dash,
            ),
          ] else if (sessions.length == 1) ...[
            ..._sessionRows(sessions.single, showFirstDivider: false),
          ] else ...[
            for (var i = 0; i < sessions.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.s4),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s4),
                child: Text(
                  RecordsStrings.sessionLabel(i + 1),
                  style: AppText.caption.copyWith(
                    color: AppColors.summaryMuted,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              ..._sessionRows(sessions[i], showFirstDivider: false),
            ],
          ],
        ],
      ),
    );
  }

  List<Widget> _sessionRows(
    AttendanceSession session, {
    required bool showFirstDivider,
  }) {
    final inTime = WibTime.formatTime(session.checkIn.scannedAt);
    final inValue = session.isLate
        ? '$inTime (${RecordsStrings.lateMinutesNote(session.lateMinutes)})'
        : inTime;

    final String outValue;
    if (session.isAutoClosed) {
      outValue = RecordsStrings.autoClosedNote;
    } else if (session.checkOut != null) {
      outValue = WibTime.formatTime(session.checkOut!.scannedAt);
    } else {
      outValue = RecordsStrings.dash;
    }

    return [
      LabeledValueRow(
        label: RecordsStrings.colonIn,
        value: inValue,
        showTopDivider: showFirstDivider,
      ),
      LabeledValueRow(label: RecordsStrings.colonOut, value: outValue),
    ];
  }
}

class _HolidayNoteCard extends StatelessWidget {
  const _HolidayNoteCard({
    required this.holidayName,
    required this.isJoint,
    required this.hasAttendance,
  });

  final String holidayName;
  final bool isJoint;
  final bool hasAttendance;

  @override
  Widget build(BuildContext context) {
    final emoji = RecordsStrings.holidayEmoji(holidayName, isJoint: isJoint);
    final title = hasAttendance
        ? RecordsStrings.holidayOnDutyTitle
        : (isJoint
              ? RecordsStrings.jointLeaveTitle
              : RecordsStrings.holidayTitle);
    final message = hasAttendance
        ? RecordsStrings.holidayNotePresent
        : RecordsStrings.holidayNoteAbsent;

    // TODO(kit-request CR-T2-1): holiday note gradient & border tokens
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: hasAttendance
              ? const [AppColors.summaryStart, AppColors.surfaceWarm]
              : const [AppColors.chipRejectedBg, AppColors.surfaceWarm],
        ),
        borderRadius: BorderRadius.circular(AppRadii.r14),
        border: Border.all(
          color: hasAttendance
              ? AppColors.summaryBorder
              : AppColors.chipRejectedBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.tileIcon,
                height: AppSizes.tileIcon,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadii.r10),
                  border: Border.all(color: AppColors.hairline),
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: AppText.heading),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.caption.copyWith(
                        color: hasAttendance
                            ? AppColors.statusLateText
                            : AppColors.destructiveStart,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      holidayName,
                      style: AppText.caption.copyWith(
                        color: AppColors.summaryMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.s6),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.detailDivider)),
            ),
            child: Text(
              message,
              style: AppText.caption.copyWith(
                color: AppColors.periodCancelText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SitanalaNoteCard extends StatelessWidget {
  const _SitanalaNoteCard({
    required this.anniversary,
    required this.hasAttendance,
  });

  final int anniversary;
  final bool hasAttendance;

  @override
  Widget build(BuildContext context) {
    final message = hasAttendance
        ? RecordsStrings.sitanalaNotePresent
        : RecordsStrings.sitanalaNoteAbsent;

    // TODO(kit-request CR-T2-1): sitanala note tokens
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.summaryStart, AppColors.surfaceWarm],
        ),
        borderRadius: BorderRadius.circular(AppRadii.r14),
        border: Border.all(color: AppColors.summaryBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.tileIcon,
                height: AppSizes.tileIcon,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadii.r10),
                  border: Border.all(color: AppColors.summaryBorder),
                ),
                alignment: Alignment.center,
                child: Text(
                  RecordsStrings.sitanalaEmoji,
                  style: AppText.heading,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      RecordsStrings.sitanalaTitle(anniversary),
                      style: AppText.caption.copyWith(
                        color: AppColors.statusLateText,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      RecordsStrings.sitanalaSubtitle,
                      style: AppText.caption.copyWith(
                        color: AppColors.summaryMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.s6),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.detailDivider)),
            ),
            child: Text(
              message,
              style: AppText.caption.copyWith(
                color: AppColors.periodCancelText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaveNoteCard extends StatelessWidget {
  const _LeaveNoteCard({required this.leave, required this.hasAttendance});

  final LeaveRequest leave;
  final bool hasAttendance;

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
    final style = LeaveTypeStyle.of(leave.type);
    final label = RecordsStrings.leaveDisplayLabel(leave.type);
    final statusLabel = RecordsStrings.leaveStatusLabel(
      leave.status,
      leave.statusText,
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.r14),
        border: Border.all(color: AppColors.hairline),
        boxShadow: ext.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${style.code} · $label',
                  style: AppText.label.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Flexible(
                child: Text(
                  statusLabel,
                  textAlign: TextAlign.end,
                  style: AppText.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s6),
          LabeledValueRow(
            label: RecordsStrings.leavePeriodLabel,
            value: RecordsStrings.leavePeriodRange(
              leave.startDate,
              leave.endDate,
            ),
            showTopDivider: false,
          ),
          LabeledValueRow(
            label: RecordsStrings.leaveReasonLabel,
            value: leave.reason.trim().isEmpty
                ? RecordsStrings.dash
                : leave.reason.trim(),
          ),
          if (leave.status == LeaveStatus.ditolak &&
              (leave.rejectionReason ?? '').trim().isNotEmpty)
            LabeledValueRow(
              label: RecordsStrings.leaveRejectionLabel,
              value: leave.rejectionReason!.trim(),
            ),
          if (hasAttendance) ...[
            const SizedBox(height: AppSpacing.s8),
            Container(
              padding: const EdgeInsets.all(AppSpacing.s8),
              decoration: BoxDecoration(
                color: AppColors.statusCompleteBg,
                borderRadius: BorderRadius.circular(AppRadii.r10),
              ),
              child: Text(
                RecordsStrings.leavePresentOverrideNote,
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(
                  color: AppColors.statusCompleteText,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
