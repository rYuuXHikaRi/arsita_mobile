import 'package:flutter/material.dart';

import '../strings/app_strings.dart';
import '../themes/app_colors.dart';
import '../themes/app_radii.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';
import '../themes/app_theme.dart';
import 'arsita_button.dart';
import 'arsita_dialog.dart';
import 'arsita_select_field.dart';

/// A chosen month and year.
typedef PeriodSelection = ({int month, int year});

/// Dialog that asks for a month and a year: "Pilih Periode Riwayat" and the
/// same for Jadwal and Slip Gaji.
///
/// Web: `arsitaOpenPeriodPicker` (scan.html:14597-14690) with the styles of
/// scan.html:4582-4670. Two select fields side by side ("Bulan", "Tahun") and
/// two buttons ("Tampilkan", "Batal"). The year list follows
/// `arsitaBuildYearOptions` (scan.html:14568-14583): from
/// `min(thisYear - 6, selectedYear - 3)` to `max(thisYear + 6, selectedYear + 3)`.
///
/// Use [show] to open it; it returns the chosen period, or null on "Batal" or
/// when the scrim is tapped.
///
/// ```dart
/// final picked = await PeriodPickerDialog.show(
///   context,
///   title: AppStrings.pickPeriodRiwayat,
///   initialMonth: 12,
///   initialYear: 2026,
/// );
/// ```
class PeriodPickerDialog extends StatefulWidget {
  const PeriodPickerDialog({
    super.key,
    required this.title,
    required this.initialMonth,
    required this.initialYear,
    required this.onConfirm,
    required this.onCancel,
    this.currentYear,
  });

  final String title;

  /// 1 to 12.
  final int initialMonth;
  final int initialYear;
  final ValueChanged<PeriodSelection> onConfirm;
  final VoidCallback onCancel;

  /// Year used for the list window. Defaults to the phone's current year; set
  /// it in tests.
  final int? currentYear;

  /// Years offered for [selectedYear], as the web builds them.
  static List<int> yearOptions({
    required int currentYear,
    required int selectedYear,
  }) {
    // web scan.html:14570-14571 "Math.min(nowYear - 6, Number(selectedYear) - 3)"
    final start = currentYear - 6 < selectedYear - 3
        ? currentYear - 6
        : selectedYear - 3;
    final end = currentYear + 6 > selectedYear + 3
        ? currentYear + 6
        : selectedYear + 3;
    return [for (var y = start; y <= end; y++) y];
  }

  /// Opens the picker over the current route and returns the choice.
  static Future<PeriodSelection?> show(
    BuildContext context, {
    required String title,
    required int initialMonth,
    required int initialYear,
    int? currentYear,
  }) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
    return showDialog<PeriodSelection>(
      context: context,
      barrierColor: ext.scrimColor,
      builder: (dialogContext) => PeriodPickerDialog(
        title: title,
        initialMonth: initialMonth,
        initialYear: initialYear,
        currentYear: currentYear,
        onConfirm: (value) => Navigator.of(dialogContext).pop(value),
        onCancel: () => Navigator.of(dialogContext).pop(),
      ),
    );
  }

  @override
  State<PeriodPickerDialog> createState() => _PeriodPickerDialogState();
}

class _PeriodPickerDialogState extends State<PeriodPickerDialog> {
  late int _month = widget.initialMonth;
  late int _year = widget.initialYear;

  /// web scan.html:4641-4642 and 4617-4626: labels and values on the picker.
  TextStyle get _label => AppText.caption.copyWith(
    color: AppColors.primary,
    fontWeight: FontWeight.w900,
  );

  TextStyle get _value =>
      AppText.selectValue.copyWith(color: AppColors.primaryDark);

  @override
  Widget build(BuildContext context) {
    final years = PeriodPickerDialog.yearOptions(
      currentYear: widget.currentYear ?? DateTime.now().year,
      selectedYear: widget.initialYear,
    );

    return ArsitaDialog(
      title: widget.title,
      style: ArsitaDialogStyle.plain,
      maxWidth: AppSizes.periodDialogMaxWidth,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ArsitaSelectField<int>(
              label: AppStrings.month,
              value: _month,
              labelStyle: _label,
              valueStyle: _value,
              borderColor: AppColors.periodFieldBorder,
              fillColor: AppColors.white,
              items: [
                for (var m = 1; m <= 12; m++)
                  DropdownMenuItem(
                    value: m,
                    child: Text(AppStrings.monthNames[m - 1]),
                  ),
              ],
              onChanged: (value) => setState(() => _month = value ?? _month),
            ),
          ),
          const SizedBox(width: AppSpacing.s9),
          Expanded(
            child: ArsitaSelectField<int>(
              label: AppStrings.year,
              value: _year,
              labelStyle: _label,
              valueStyle: _value,
              borderColor: AppColors.periodFieldBorder,
              fillColor: AppColors.white,
              items: [
                for (final y in years)
                  DropdownMenuItem(value: y, child: Text('$y')),
              ],
              onChanged: (value) => setState(() => _year = value ?? _year),
            ),
          ),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: ArsitaButton(
              label: AppStrings.show,
              gradient: AppColors.periodConfirmGradient,
              borderRadius: AppRadii.r12,
              onPressed: () => widget.onConfirm((month: _month, year: _year)),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: ArsitaButton(
              label: AppStrings.cancel,
              variant: ArsitaButtonVariant.dismissSoft,
              flatColor: AppColors.softFillAlt,
              foregroundColor: AppColors.periodCancelText,
              borderRadius: AppRadii.r12,
              onPressed: widget.onCancel,
            ),
          ),
        ],
      ),
    );
  }
}
