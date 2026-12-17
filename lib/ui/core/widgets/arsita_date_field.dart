import 'package:flutter/material.dart';

import '../strings/app_strings.dart';
import '../themes/app_colors.dart';
import '../themes/app_radii.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';

/// Labelled date input that opens the Material date picker.
///
/// It replaces `<input type="date">` of the leave form
/// (web scan.html:8490-8498) and looks like [ArsitaTextField]. The value is
/// shown as `dd/MM/yyyy`, the format a browser uses for an Indonesian date
/// input; this format is not written in `scan.html`.
///
/// ```dart
/// ArsitaDateField(
///   label: 'Tanggal Mulai',
///   value: start,
///   firstDate: today,
///   lastDate: DateTime(today.year + 2),
///   onChanged: (date) => setState(() => start = date),
/// )
/// ```
class ArsitaDateField extends StatelessWidget {
  const ArsitaDateField({
    super.key,
    required this.label,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.hint,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime>? onChanged;
  final String? hint;
  final String? errorText;
  final bool enabled;

  /// `dd/MM/yyyy`.
  static String format(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}';
  }

  Future<void> _pick(BuildContext context) async {
    final initial = value ?? DateTime.now();
    final clamped = initial.isBefore(firstDate)
        ? firstDate
        : (initial.isAfter(lastDate) ? lastDate : initial);
    final picked = await showDatePicker(
      context: context,
      initialDate: clamped,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    final active = enabled && onChanged != null;
    final shown = value == null ? (hint ?? '') : format(value!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: AppText.label.copyWith(color: AppColors.mutedWarm),
          ),
        ),
        const SizedBox(height: AppSpacing.s7),
        Semantics(
          button: true,
          enabled: active,
          label: label,
          value: value == null ? null : AppStrings.fullDate(value!),
          child: ExcludeSemantics(
            child: Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadii.r10),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.r10),
                onTap: active ? () => _pick(context) : null,
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.minTouchTarget,
                  ),
                  padding: const EdgeInsets.all(AppSpacing.s12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.r10),
                    border: Border.all(
                      color: hasError
                          ? AppColors.destructiveSolid
                          : (active
                                ? AppColors.fieldBorder
                                : AppColors.softBorder),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          shown,
                          style: AppText.bodyLarge.copyWith(
                            color: value == null
                                ? AppColors.mutedText
                                : AppColors.bodyDark,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: AppSizes.buttonIcon,
                        color: AppColors.mutedText,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(
            errorText!,
            style: AppText.caption.copyWith(color: AppColors.destructiveSolid),
          ),
        ],
      ],
    );
  }
}
