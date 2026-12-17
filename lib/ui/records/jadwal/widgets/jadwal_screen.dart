import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/strings/app_strings.dart';
import '../../../core/themes/app_colors.dart';
import '../../../core/themes/app_radii.dart';
import '../../../core/themes/app_sizes.dart';
import '../../../core/themes/app_spacing.dart';
import '../../../core/themes/app_text.dart';
import '../../../core/widgets/arsita_dialog.dart';
import '../../../core/widgets/async_state_body.dart';
import '../../../core/widgets/calendar_month_bar.dart';
import '../../../core/widgets/leave_type_style.dart';
import '../../../core/widgets/legend_row.dart';
import '../../../core/widgets/month_calendar_grid.dart';
import '../../../core/widgets/period_picker_dialog.dart';
import '../../records_strings.dart';
import '../../widgets/dashed_cell_box.dart';
import '../view_models/jadwal_viewmodel.dart';
import 'jadwal_day_detail_dialog.dart';

/// Jadwal Kerja calendar overlay (`#popupJadwal`, `scan.html:L8372-8394`).
class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key, required this.viewModel});

  final JadwalViewModel viewModel;

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  static const LinearGradient _workGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.incompleteStart, AppColors.scheduleBlueEnd],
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
      title: AppStrings.pickPeriodJadwal,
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
          title: RecordsStrings.jadwalTitle,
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
              const SizedBox(height: AppSpacing.s10),
              AsyncStateBody(
                isLoading: vm.isLoading,
                errorMessage: vm.errorMessage,
                isEmpty: monthData == null,
                emptyMessage: RecordsStrings.jadwalEmptyMonth,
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

  Widget _buildLoadedContent(JadwalViewModel vm, JadwalMonth monthData) {
    final weekRows = MonthCalendarGrid.weekRows(vm.year, vm.month);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Web renders 4 items including unused "Libur"; omitted per ui-design.md:L21.
        const LegendRow(
          items: [
            LegendItem(
              label: RecordsStrings.jadwalLegendWork,
              gradient: _workGradient,
            ),
            LegendItem(
              label: RecordsStrings.jadwalLegendNone,
              color: AppColors.softFillAlt,
              borderColor: AppColors.legendEmptyBorder,
            ),
            LegendItem(
              label: RecordsStrings.jadwalLegendLeave,
              gradient: AppColors.leaveTahunan,
            ),
          ],
        ),
        if (vm.isEmptyMonth) ...[
          const SizedBox(height: AppSpacing.s8),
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
              RecordsStrings.jadwalEmptyMonth,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: AppColors.summaryMuted),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s8),
        // TODO(kit-request CR-T2-3): leading blanks render SizedBox.shrink()
        MonthCalendarGrid<JadwalCalendarDay>(
          year: vm.year,
          month: vm.month,
          dataFor: monthData.dayForDate,
          isDayTappable: (date) =>
              monthData.dayForDate(date)?.isTappable ?? false,
          onDayTap: (date) {
            final day = monthData.dayForDate(date);
            if (day == null) return;
            JadwalDayDetailDialog.show(context, day: day);
          },
          semanticLabelFor: _semanticLabelFor,
          cellBuilder: (context, date, day) => _buildCell(date, day, weekRows),
        ),
      ],
    );
  }

  String? _semanticLabelFor(DateTime date, JadwalCalendarDay? day) {
    if (day == null) return null;
    return switch (day.cellKind) {
      JadwalCellKind.leave =>
        '${RecordsStrings.jadwalLegendLeave}, ${day.approvedLeave!.type}',
      JadwalCellKind.work => RecordsStrings.jadwalLegendWork,
      JadwalCellKind.none => RecordsStrings.jadwalLegendNone,
    };
  }

  Widget _buildCell(DateTime date, JadwalCalendarDay? day, int weekRows) {
    if (day == null) return const SizedBox.shrink();
    final dayNumberStyle = AppText.calendarDay(weekRows);

    switch (day.cellKind) {
      case JadwalCellKind.leave:
        final leave = day.approvedLeave!;
        final style = LeaveTypeStyle.of(
          leave.type,
          surface: LeaveSurface.jadwal,
        );
        return Container(
          decoration: BoxDecoration(
            gradient: style.gradient,
            borderRadius: BorderRadius.circular(AppRadii.r12),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Text(
                  '${date.day}',
                  style: dayNumberStyle.copyWith(color: style.textColor),
                ),
              ),
              Positioned(
                right: AppSpacing.s2,
                bottom: AppSpacing.s2,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.tileIcon,
                  ),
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
                        style.code,
                        style: AppText.caption.copyWith(
                          color: style.textColor,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      case JadwalCellKind.work:
        return Container(
          decoration: BoxDecoration(
            gradient: _workGradient,
            borderRadius: BorderRadius.circular(AppRadii.r12),
          ),
          child: Center(
            child: Text(
              '${date.day}',
              style: dayNumberStyle.copyWith(color: AppColors.white),
            ),
          ),
        );
      case JadwalCellKind.none:
        // TODO(kit-request CR-T2-1): #d5c5b6 dashed border
        return DashedCellBox(
          borderColor: AppColors.calendarEmptyBorder,
          borderRadius: AppRadii.r12,
          backgroundColor: AppColors.softFillAlt,
          child: Center(
            child: Text(
              '${date.day}',
              style: dayNumberStyle.copyWith(
                color: AppColors.calendarFutureText,
              ),
            ),
          ),
        );
    }
  }
}
