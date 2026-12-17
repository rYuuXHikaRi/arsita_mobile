import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/leave.dart';
import '../../../../domain/use_cases/build_attendance_month_use_case.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/themes/app_colors.dart';
import '../../../core/themes/app_radii.dart';
import '../../../core/themes/app_sizes.dart';
import '../../../core/themes/app_spacing.dart';
import '../../../core/themes/app_text.dart';
import '../../../core/widgets/arsita_card.dart';
import '../../../core/widgets/arsita_dialog.dart';
import '../../../core/widgets/async_state_body.dart';
import '../../../core/widgets/calendar_month_bar.dart';
import '../../../core/widgets/leave_type_style.dart';
import '../../../core/widgets/legend_row.dart';
import '../../../core/widgets/month_calendar_grid.dart';
import '../../../core/widgets/period_picker_dialog.dart';
import '../../records_strings.dart';
import '../../widgets/dashed_cell_box.dart';
import '../view_models/riwayat_viewmodel.dart';
import 'riwayat_day_detail_dialog.dart';
import 'riwayat_holiday_detail_dialog.dart';

/// Riwayat Presensi calendar overlay (`#popupCalendar`, `scan.html:L8285-8352`).
class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key, required this.viewModel});

  final RiwayatViewModel viewModel;

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  static const LinearGradient _lateGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.lateStart, AppColors.lateEnd],
  );

  static const LinearGradient _incompleteGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.incompleteStart, AppColors.incompleteEnd],
  );

  static const LinearGradient _incompleteLateGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.incompleteStart,
      AppColors.incompleteEnd,
      AppColors.incompleteLateEnd,
    ],
    stops: [0.0, 0.52, 1.0],
  );

  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _pickPeriod() async {
    final picked = await PeriodPickerDialog.show(
      context,
      title: AppStrings.pickPeriodRiwayat,
      initialMonth: widget.viewModel.month,
      initialYear: widget.viewModel.year,
    );
    if (picked == null || !mounted) return;
    await widget.viewModel.selectPeriod(year: picked.year, month: picked.month);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final monthData = vm.monthData;

        return ArsitaDialog(
          title: RecordsStrings.riwayatTitle,
          style: ArsitaDialogStyle.plain,
          onClose: () => context.pop(),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              CalendarMonthBar(
                year: vm.year,
                month: vm.month,
                onPrevious: vm.isLoading ? null : vm.previousMonth,
                onNext: vm.isLoading ? null : vm.nextMonth,
                onPickPeriod: vm.isLoading ? null : _pickPeriod,
              ),
              const SizedBox(height: AppSpacing.s6),
              AsyncStateBody(
                isLoading: vm.isLoading,
                errorMessage: vm.errorMessage,
                isEmpty: monthData == null,
                emptyMessage: RecordsStrings.emptyMonthAttendance,
                onRetry: vm.load,
                child: monthData == null
                    ? const SizedBox.shrink()
                    : _buildLoadedContent(vm, monthData),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadedContent(RiwayatViewModel vm, AttendanceMonth monthData) {
    final weekRows = MonthCalendarGrid.weekRows(vm.year, vm.month);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _RekapCard(year: vm.year, month: vm.month, daysPresent: vm.daysPresent),
        const SizedBox(height: AppSpacing.s6),
        const LegendRow(
          items: [
            LegendItem(
              label: RecordsStrings.legendComplete,
              gradient: AppColors.successGradient,
            ),
            LegendItem(
              label: RecordsStrings.legendLate,
              gradient: _lateGradient,
            ),
            LegendItem(
              label: RecordsStrings.legendIncomplete,
              gradient: _incompleteGradient,
            ),
            LegendItem(
              label: RecordsStrings.legendEmpty,
              color: AppColors.softFillAlt,
              borderColor: AppColors.legendEmptyBorder,
            ),
          ],
        ),
        if (monthData.legendLeaveTypes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s6),
          _LeaveLegendGrid(leaveTypes: monthData.legendLeaveTypes),
        ],
        if (vm.hasNoAttendanceInMonth) ...[
          const SizedBox(height: AppSpacing.s6),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s10,
              vertical: AppSpacing.s6,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceWarm,
              borderRadius: BorderRadius.circular(AppRadii.r8),
              border: Border.all(color: AppColors.calendarEmptyBorder),
            ),
            child: Text(
              RecordsStrings.emptyMonthAttendance,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: AppColors.summaryMuted),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s6),
        // TODO(kit-request CR-T2-3): leading blanks render SizedBox.shrink()
        MonthCalendarGrid<AttendanceMonthDay>(
          year: vm.year,
          month: vm.month,
          dataFor: monthData.dayForDate,
          isDayTappable: (date) =>
              monthData.dayForDate(date)?.isTappable ?? false,
          onDayTap: (date) {
            final day = monthData.dayForDate(date);
            if (day == null) return;
            RiwayatDayDetailDialog.show(context, day: day);
          },
          semanticLabelFor: _semanticLabelFor,
          cellBuilder: (context, date, day) => _buildCell(date, day, weekRows),
        ),
        if (vm.holidays.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s8),
          _HolidaySummaryBanner(
            year: vm.year,
            month: vm.month,
            count: vm.holidays.length,
            onTap: () => RiwayatHolidayDetailDialog.show(
              context,
              year: vm.year,
              month: vm.month,
              holidays: vm.holidays,
            ),
          ),
        ],
        if (vm.sitanalaSpecial != null) ...[
          const SizedBox(height: AppSpacing.s6),
          _SitanalaSummaryBanner(
            year: vm.year,
            anniversary: vm.sitanalaSpecial!.anniversary,
            onTap: () {
              final day = monthData.dayForDate(
                DateTime.parse(vm.sitanalaSpecial!.date),
              );
              if (day == null) return;
              RiwayatDayDetailDialog.show(
                context,
                day: day,
                useFullDateHeading: true,
              );
            },
          ),
        ],
      ],
    );
  }

  String? _semanticLabelFor(DateTime date, AttendanceMonthDay? day) {
    if (day == null) return null;
    final parts = <String>[];
    switch (day.cellKind) {
      case CalendarCellKind.attendance:
        parts.add(switch (day.attendanceStatus!) {
          AttendanceDayStatus.complete => RecordsStrings.statusComplete,
          AttendanceDayStatus.late => RecordsStrings.statusLate,
          AttendanceDayStatus.incomplete => RecordsStrings.statusIncomplete,
          AttendanceDayStatus.incompleteLate =>
            RecordsStrings.statusIncompleteLate,
          AttendanceDayStatus.inProgress => RecordsStrings.statusInProgress,
          AttendanceDayStatus.inProgressLate =>
            RecordsStrings.statusInProgressLate,
        });
      case CalendarCellKind.leave:
        final leave = day.leave!;
        parts.add(
          '${RecordsStrings.leaveDisplayLabel(leave.type)}, '
          '${RecordsStrings.leaveStatusLabel(leave.status, leave.statusText)}',
        );
      case CalendarCellKind.holiday:
        parts.add(day.holiday!.name);
      case CalendarCellKind.sitanala:
        parts.add(RecordsStrings.sitanalaTitle(day.sitanala!.anniversary));
      case CalendarCellKind.sunday:
        parts.add(RecordsStrings.legendEmpty);
      case CalendarCellKind.future:
      case CalendarCellKind.emptyPast:
        parts.add(RecordsStrings.legendEmpty);
    }
    if (day.holiday != null && day.cellKind != CalendarCellKind.holiday) {
      parts.add(day.holiday!.name);
    }
    if (day.sitanala != null && day.cellKind != CalendarCellKind.sitanala) {
      parts.add(RecordsStrings.sitanalaTitle(day.sitanala!.anniversary));
    }
    return parts.join(', ');
  }

  Widget _buildCell(DateTime date, AttendanceMonthDay? day, int weekRows) {
    if (day == null) return const SizedBox.shrink();

    final dayNumberStyle = AppText.calendarDay(weekRows);
    final holiday = day.holiday;
    final sitanala = day.sitanala;

    // Determine background, border, text color, and bottom-right badge
    Gradient? gradient;
    Color? backgroundColor;
    Color? solidBorderColor;
    Color? dashedBorderColor;
    Color numberColor = AppColors.primaryDark;
    String? bottomBadge;
    Color bottomBadgeTextColor = AppColors.white;
    String? leaveStatusIcon;

    switch (day.cellKind) {
      case CalendarCellKind.attendance:
        numberColor = day.isRedDate ? AppColors.sundayRed : AppColors.white;
        switch (day.attendanceStatus!) {
          case AttendanceDayStatus.complete:
          case AttendanceDayStatus.inProgress:
            gradient = AppColors.successGradient;
          case AttendanceDayStatus.late:
          case AttendanceDayStatus.inProgressLate:
            gradient = _lateGradient;
            bottomBadge = RecordsStrings.badgeLate;
          case AttendanceDayStatus.incomplete:
            gradient = _incompleteGradient;
            bottomBadge = RecordsStrings.badgeIncomplete;
          case AttendanceDayStatus.incompleteLate:
            gradient = _incompleteLateGradient;
            bottomBadge = RecordsStrings.badgeIncompleteLate;
        }
      case CalendarCellKind.leave:
        final leave = day.leave!;
        final style = LeaveTypeStyle.of(
          leave.type,
          surface: LeaveSurface.riwayat,
        );
        gradient = style.gradient;
        numberColor = day.isRedDate ? AppColors.sundayRed : style.textColor;
        bottomBadge = style.code;
        bottomBadgeTextColor = style.textColor;
        leaveStatusIcon = switch (leave.status) {
          LeaveStatus.disetujui => null,
          LeaveStatus.ditolak => RecordsStrings.leaveIconRejected,
          LeaveStatus.dibatalkan => RecordsStrings.leaveIconCancelled,
          LeaveStatus.menunggu ||
          LeaveStatus.unknown => RecordsStrings.leaveIconPending,
        };
        switch (leave.status) {
          case LeaveStatus.menunggu:
          case LeaveStatus.unknown:
            dashedBorderColor = AppColors.warningEnd;
          case LeaveStatus.ditolak:
            // TODO(kit-request CR-T2-1): #7f1d1d border
            solidBorderColor = AppColors.destructiveStart;
          case LeaveStatus.dibatalkan:
            dashedBorderColor = AppColors.stoppedEnd;
          case LeaveStatus.disetujui:
            break;
        }
      case CalendarCellKind.holiday:
        // TODO(kit-request CR-T2-1): #fff1f2 -> #ffe4e6 & rose border
        backgroundColor = AppColors.chipRejectedBg;
        solidBorderColor = AppColors.chipRejectedBorder;
        numberColor = AppColors.holidayRose;
      case CalendarCellKind.sitanala:
        // web scan.html:L4491-4508: white card + #5a2d12 text
        backgroundColor = AppColors.white;
        solidBorderColor = AppColors.hairline;
        numberColor = AppColors.primaryDark;
      case CalendarCellKind.sunday:
        if (day.isFuture) {
          backgroundColor = AppColors.calendarSundayBg;
          // TODO(kit-request CR-T2-1): soft red border
          solidBorderColor = AppColors.chipRejectedBorder;
          numberColor = AppColors.sundayRed;
        } else {
          backgroundColor = AppColors.calendarSundayBg;
          solidBorderColor = AppColors.chipRejectedBorder;
          numberColor = AppColors.sundayRed;
        }
      case CalendarCellKind.future:
        // TODO(kit-request CR-T2-1): #d5c5b6 dashed border
        backgroundColor = AppColors.softFillAlt;
        dashedBorderColor = AppColors.calendarEmptyBorder;
        numberColor = AppColors.calendarFutureText;
      case CalendarCellKind.emptyPast:
        backgroundColor = AppColors.surfaceWarm;
        solidBorderColor = AppColors.calendarEmptyBorder;
        numberColor = AppColors.primary;
    }

    final moveLeaveIconBottomLeft =
        leaveStatusIcon != null && (holiday != null || sitanala != null);

    final cellContent = Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: Text(
            '${date.day}',
            style: dayNumberStyle.copyWith(color: numberColor),
          ),
        ),
        if (holiday != null)
          Positioned(
            top: AppSpacing.s2,
            right: AppSpacing.s2,
            child: _MiniCornerTag(
              text: RecordsStrings.holidayEmoji(
                holiday.name,
                isJoint: holiday.isJoint,
              ),
            ),
          ),
        if (sitanala != null)
          Positioned(
            top: AppSpacing.s2,
            right: holiday != null ? AppSpacing.s18 : AppSpacing.s2,
            child: const _MiniCornerTag(text: RecordsStrings.sitanalaEmoji),
          ),
        if (leaveStatusIcon != null)
          Positioned(
            top: moveLeaveIconBottomLeft ? null : AppSpacing.s2,
            bottom: moveLeaveIconBottomLeft ? AppSpacing.s2 : null,
            right: moveLeaveIconBottomLeft ? null : AppSpacing.s2,
            left: moveLeaveIconBottomLeft ? AppSpacing.s2 : null,
            child: _MiniCornerTag(
              text: leaveStatusIcon,
              textColor: AppColors.primaryDark,
            ),
          ),
        if (bottomBadge != null)
          Positioned(
            right: AppSpacing.s2,
            bottom: AppSpacing.s2,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.tileIcon),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.onDarkFill,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    bottomBadge,
                    style: AppText.caption.copyWith(
                      color: bottomBadgeTextColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    if (dashedBorderColor != null) {
      return DashedCellBox(
        borderColor: dashedBorderColor,
        borderRadius: AppRadii.r12,
        backgroundColor: backgroundColor,
        gradient: gradient,
        child: cellContent,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: gradient == null ? backgroundColor : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppRadii.r12),
        border: solidBorderColor == null
            ? null
            : Border.all(color: solidBorderColor),
      ),
      child: cellContent,
    );
  }
}

class _MiniCornerTag extends StatelessWidget {
  const _MiniCornerTag({required this.text, this.textColor});

  final String text;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.r3),
      ),
      child: Text(
        text,
        style: AppText.caption.copyWith(
          color: textColor ?? AppColors.primaryDark,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _RekapCard extends StatelessWidget {
  const _RekapCard({
    required this.year,
    required this.month,
    required this.daysPresent,
  });

  final int year;
  final int month;
  final int daysPresent;

  @override
  Widget build(BuildContext context) {
    return ArsitaCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s6,
      ),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.summaryStart, AppColors.summaryEnd],
      ),
      borderColor: AppColors.summaryBorder,
      radius: AppRadii.r12,
      child: Row(
        children: [
          Container(
            width: AppSizes.tileIcon,
            height: AppSizes.tileIcon,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppRadii.r10),
            ),
            child: const Center(
              child: FaIcon(
                FontAwesomeIcons.userCheck,
                color: AppColors.white,
                size: AppSizes.buttonIcon,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  RecordsStrings.rekapTitle,
                  style: AppText.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  RecordsStrings.rekapMonthLabel(
                    AppStrings.monthYear(year, month),
                  ),
                  style: AppText.caption.copyWith(
                    color: AppColors.summaryMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Flexible(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s8,
                vertical: AppSpacing.s4,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadii.r10),
                border: Border.all(color: AppColors.summaryBorder),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$daysPresent',
                    style: AppText.number.copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    RecordsStrings.totalAttendanceLabel,
                    textAlign: TextAlign.center,
                    style: AppText.caption.copyWith(
                      color: AppColors.summaryMuted,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaveLegendGrid extends StatelessWidget {
  const _LeaveLegendGrid({required this.leaveTypes});

  final List<String> leaveTypes;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < leaveTypes.length; i += 2) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpacing.s4));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _chip(leaveTypes[i])),
              const SizedBox(width: AppSpacing.s4),
              Expanded(
                child: i + 1 < leaveTypes.length
                    ? _chip(leaveTypes[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }

  Widget _chip(String type) {
    final style = LeaveTypeStyle.of(type, surface: LeaveSurface.riwayat);
    final label = RecordsStrings.leaveDisplayLabel(type);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s6,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        gradient: style.gradient,
        borderRadius: BorderRadius.circular(AppRadii.r8),
      ),
      child: Text(
        '${style.code} = $label',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.caption.copyWith(
          color: style.textColor,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _HolidaySummaryBanner extends StatelessWidget {
  const _HolidaySummaryBanner({
    required this.year,
    required this.month,
    required this.count,
    required this.onTap,
  });

  final int year;
  final int month;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // TODO(kit-request CR-T2-1): #fff7f7 end & #7f1d1d title tokens
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.r12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s10,
            vertical: AppSpacing.s8,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.white, AppColors.chipRejectedBg],
            ),
            borderRadius: BorderRadius.circular(AppRadii.r12),
            border: Border.all(color: AppColors.chipRejectedBorder),
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.tileIcon,
                height: AppSizes.tileIcon,
                decoration: BoxDecoration(
                  color: AppColors.chipRejectedBg,
                  borderRadius: BorderRadius.circular(AppRadii.r10),
                  border: Border.all(color: AppColors.chipRejectedBorder),
                ),
                alignment: Alignment.center,
                child: Text(
                  RecordsStrings.holidayFlagEmoji,
                  style: AppText.heading,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      RecordsStrings.holidaySummaryTitle(count),
                      style: AppText.caption.copyWith(
                        color: AppColors.destructiveStart,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      AppStrings.monthYear(year, month),
                      style: AppText.caption.copyWith(
                        color: AppColors.summaryMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    RecordsStrings.seeDetail,
                    style: AppText.caption.copyWith(
                      color: AppColors.holidayRose,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s4),
                  const FaIcon(
                    FontAwesomeIcons.chevronRight,
                    color: AppColors.holidayRose,
                    size: AppText.captionSize,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SitanalaSummaryBanner extends StatelessWidget {
  const _SitanalaSummaryBanner({
    required this.year,
    required this.anniversary,
    required this.onTap,
  });

  final int year;
  final int anniversary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // TODO(kit-request CR-T2-1): #fff8ee & orange border tokens
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.r12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s10,
            vertical: AppSpacing.s8,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.white, AppColors.summaryStart],
            ),
            borderRadius: BorderRadius.circular(AppRadii.r12),
            border: Border.all(color: AppColors.summaryBorder),
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.tileIcon,
                height: AppSizes.tileIcon,
                decoration: BoxDecoration(
                  color: AppColors.summaryStart,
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
                      RecordsStrings.sitanalaBannerDate(year),
                      style: AppText.caption.copyWith(
                        color: AppColors.summaryMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    RecordsStrings.seeDetail,
                    style: AppText.caption.copyWith(
                      color: AppColors.lateStart,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s4),
                  const FaIcon(
                    FontAwesomeIcons.chevronRight,
                    color: AppColors.lateStart,
                    size: AppText.captionSize,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
