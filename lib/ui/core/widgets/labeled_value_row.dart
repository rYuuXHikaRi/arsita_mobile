import 'package:flutter/material.dart';

import '../themes/app_colors.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';

/// One "label … value" line of a detail box: Masuk 07:24, Jenis Izin,
/// Nama. The label sits at the start, the value at the end and wraps when it
/// is long.
///
/// Web: `.popup-ket-box .ket-row` (scan.html:1544-1559), a flex row with a
/// dashed line above every row but the first. Set [showTopDivider] to false
/// for the first row.
///
/// Screen readers hear "label, value" as one node.
///
/// ```dart
/// Column(children: const [
///   LabeledValueRow(label: 'Masuk', value: '07:24', showTopDivider: false),
///   LabeledValueRow(label: 'Pulang', value: '15:30'),
/// ])
/// ```
class LabeledValueRow extends StatelessWidget {
  const LabeledValueRow({
    super.key,
    required this.label,
    this.value,
    this.valueWidget,
    this.showTopDivider = true,
  }) : assert(value != null || valueWidget != null);

  final String label;

  /// Plain text value. Ignored when [valueWidget] is set.
  final String? value;

  /// Rich value, for example a `StatusBadge`.
  final Widget? valueWidget;
  final bool showTopDivider;

  @override
  Widget build(BuildContext context) {
    final trailing =
        valueWidget ??
        Text(
          value!,
          textAlign: TextAlign.end,
          style: AppText.body.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        );

    return Semantics(
      container: true,
      label: valueWidget == null ? '$label, $value' : label,
      child: ExcludeSemantics(
        excluding: valueWidget == null,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
          decoration: BoxDecoration(
            border: showTopDivider
                ? const Border(top: BorderSide(color: AppColors.detailDivider))
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppText.body.copyWith(color: AppColors.bodyInk),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Align(alignment: Alignment.centerRight, child: trailing),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
