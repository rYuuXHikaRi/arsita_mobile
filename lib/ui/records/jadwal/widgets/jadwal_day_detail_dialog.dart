import 'package:flutter/material.dart';

import '../../../../domain/models/attendance.dart';
import '../../../../utils/wib_time.dart';
import '../../../core/themes/app_colors.dart';
import '../../../core/themes/app_radii.dart';
import '../../../core/themes/app_spacing.dart';
import '../../../core/themes/app_text.dart';
import '../../../core/themes/app_theme.dart';
import '../../../core/widgets/arsita_dialog.dart';
import '../../../core/widgets/labeled_value_row.dart';
import '../../records_strings.dart';
import '../view_models/jadwal_viewmodel.dart';

/// Day detail dialog for Jadwal (`#popupJadwalTime`, `scan.html:L8395-8405, L1876-1907`).
class JadwalDayDetailDialog extends StatelessWidget {
  const JadwalDayDetailDialog({super.key, required this.day});

  final JadwalCalendarDay day;

  static Future<void> show(
    BuildContext context, {
    required JadwalCalendarDay day,
  }) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
    return showDialog<void>(
      context: context,
      barrierColor: ext.scrimColor,
      builder: (_) => JadwalDayDetailDialog(day: day),
    );
  }

  @override
  Widget build(BuildContext context) {
    final heading = RecordsStrings.shortNumericDate(day.date);
    final leave = day.approvedLeave;
    final isFriday = day.date.weekday == DateTime.friday;

    return ArsitaDialog(
      title: heading,
      style: ArsitaDialogStyle.plain,
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leave != null) ...[
            _pillRow(
              label: '${RecordsStrings.shiftRowLabel}:',
              value: leave.type,
              showTopDivider: false,
            ),
            _pillRow(
              label: '${RecordsStrings.colonIn}:',
              value: RecordsStrings.dash,
            ),
            _pillRow(
              label: '${RecordsStrings.colonOut}:',
              value: RecordsStrings.dash,
            ),
          ] else if (day.shifts.length == 1) ...[
            ..._shiftRows(
              day.shifts.single,
              isFriday: isFriday,
              firstRowNoDivider: true,
            ),
          ] else ...[
            for (var i = 0; i < day.shifts.length; i++)
              ..._shiftRows(
                day.shifts[i],
                isFriday: isFriday,
                firstRowNoDivider: i == 0,
              ),
          ],
        ],
      ),
    );
  }

  List<Widget> _shiftRows(
    ScheduleShift shift, {
    required bool isFriday,
    required bool firstRowNoDivider,
  }) {
    return [
      _pillRow(
        label: '${RecordsStrings.shiftRowLabel}:',
        value: RecordsStrings.shiftLabel(shift.shift, isFriday: isFriday),
        showTopDivider: !firstRowNoDivider,
      ),
      _pillRow(
        label: '${RecordsStrings.colonIn}:',
        value: WibTime.formatTime(shift.start),
      ),
      _pillRow(
        label: '${RecordsStrings.colonOut}:',
        value: WibTime.formatTime(shift.end),
      ),
    ];
  }

  Widget _pillRow({
    required String label,
    required String value,
    bool showTopDivider = true,
  }) {
    return LabeledValueRow(
      label: label,
      showTopDivider: showTopDivider,
      valueWidget: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s10,
          vertical: AppSpacing.s6,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: AppText.bodyStrong.copyWith(color: AppColors.primary),
        ),
      ),
    );
  }
}
