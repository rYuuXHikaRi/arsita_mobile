import 'package:flutter/material.dart';

import '../themes/app_colors.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';
import '../themes/app_theme.dart';

/// Shared themed dropdown selector matching ARSITA field styling.
class ArsitaSelectField<T> extends StatelessWidget {
  const ArsitaSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.borderColor,
    this.fillColor,
    this.labelStyle,
    this.valueStyle,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? hint;

  /// Overrides the field border colour (the period picker uses a paler one).
  final Color? borderColor;

  /// Overrides the field fill.
  final Color? fillColor;

  /// Overrides the label style.
  final TextStyle? labelStyle;

  /// Overrides the style of the chosen value.
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style:
              labelStyle ??
              AppText.label.copyWith(color: AppColors.primaryDark),
        ),
        const SizedBox(height: AppSpacing.s6),
        DropdownButtonFormField<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          isExpanded: true,
          style: valueStyle,
          hint: hint != null ? Text(hint!) : null,
          decoration: InputDecoration(
            filled: true,
            fillColor: fillColor ?? AppColors.surfaceWarm,
            contentPadding: const EdgeInsets.all(AppSpacing.s12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(ext.fieldRadius),
              borderSide: BorderSide(
                color: borderColor ?? AppColors.fieldBorder,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(ext.fieldRadius),
              borderSide: BorderSide(
                color: borderColor ?? AppColors.fieldBorder,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
