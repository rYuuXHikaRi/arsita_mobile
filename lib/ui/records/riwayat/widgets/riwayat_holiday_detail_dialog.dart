import 'package:flutter/material.dart';

import '../../../../data/repositories/holiday/holiday_repository.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/themes/app_colors.dart';
import '../../../core/themes/app_radii.dart';
import '../../../core/themes/app_sizes.dart';
import '../../../core/themes/app_spacing.dart';
import '../../../core/themes/app_text.dart';
import '../../../core/themes/app_theme.dart';
import '../../../core/widgets/arsita_dialog.dart';
import '../../../core/widgets/empty_view.dart';
import '../../records_strings.dart';

/// Modal listing national holidays and joint leave days in the active month.
///
/// Web source: `#popupDetailLibur` (`scan.html:L8355-8369, L3405-3550, L9407-9474`).
class RiwayatHolidayDetailDialog extends StatelessWidget {
  const RiwayatHolidayDetailDialog({
    super.key,
    required this.year,
    required this.month,
    required this.holidays,
  });

  final int year;
  final int month;
  final List<HolidayEntry> holidays;

  static Future<void> show(
    BuildContext context, {
    required int year,
    required int month,
    required List<HolidayEntry> holidays,
  }) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
    return showDialog<void>(
      context: context,
      barrierColor: ext.scrimColor,
      builder: (_) => RiwayatHolidayDetailDialog(
        year: year,
        month: month,
        holidays: holidays,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sorted = List<HolidayEntry>.of(holidays)
      ..sort((a, b) => a.date.compareTo(b.date));

    return ArsitaDialog(
      title: RecordsStrings.holidayTitle,
      style: ArsitaDialogStyle.plain,
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // TODO(kit-request CR-T2-1): #fff1f2 fill & rose border
              Container(
                width: AppSizes.statusIcon,
                height: AppSizes.statusIcon,
                decoration: BoxDecoration(
                  color: AppColors.chipRejectedBg,
                  borderRadius: BorderRadius.circular(AppRadii.r14),
                  border: Border.all(color: AppColors.chipRejectedBorder),
                ),
                alignment: Alignment.center,
                child: Text(
                  RecordsStrings.holidayFlagEmoji,
                  style: AppText.title,
                ),
              ),
              const SizedBox(width: AppSpacing.s10),
              Expanded(
                child: Text(
                  AppStrings.monthYear(year, month),
                  style: AppText.caption.copyWith(
                    color: AppColors.summaryMuted,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s10),
          if (sorted.isEmpty)
            const EmptyView(
              icon: Icons.event_available_outlined,
              message: RecordsStrings.holidayEmpty,
            )
          else
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < sorted.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.s8),
                  _HolidayItemCard(entry: sorted[i]),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _HolidayItemCard extends StatelessWidget {
  const _HolidayItemCard({required this.entry});

  final HolidayEntry entry;

  @override
  Widget build(BuildContext context) {
    final parsed = DateTime.tryParse(entry.date);
    final dateText = parsed != null
        ? RecordsStrings.fullIndonesianDate(parsed)
        : entry.date;
    final typeText = entry.isJoint
        ? RecordsStrings.jointLeaveTitle
        : RecordsStrings.holidayTitle;
    final emoji = RecordsStrings.holidayEmoji(
      entry.name,
      isJoint: entry.isJoint,
    );

    // TODO(kit-request CR-T2-1): #fffaf3 / #b45309 for cuti bersama
    final cardColor = entry.isJoint ? AppColors.surfaceWarm : AppColors.white;
    final borderColor = entry.isJoint
        ? AppColors.summaryBorder
        : AppColors.chipRejectedBorder;
    final iconBg = entry.isJoint
        ? AppColors.summaryStart
        : AppColors.chipRejectedBg;
    final dateColor = entry.isJoint
        ? AppColors.amberText
        : AppColors.holidayRose;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppRadii.r12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: AppSizes.tileIcon,
            height: AppSizes.tileIcon,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppRadii.r12),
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
                  entry.name,
                  style: AppText.label.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  dateText,
                  style: AppText.caption.copyWith(
                    color: dateColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  typeText,
                  style: AppText.caption.copyWith(
                    color: AppColors.summaryMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
