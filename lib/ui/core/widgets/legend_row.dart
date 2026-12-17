import 'package:flutter/material.dart';

import '../themes/app_colors.dart';
import '../themes/app_radii.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';

/// One entry of a [LegendRow]: a coloured dot and its meaning.
class LegendItem {
  const LegendItem({
    required this.label,
    this.color,
    this.gradient,
    this.borderColor,
  }) : assert(color != null || gradient != null);

  final String label;
  final Color? color;
  final Gradient? gradient;

  /// Outline for a pale dot such as "Tidak ada absen".
  final Color? borderColor;
}

/// A grid of legend chips under a calendar: "Lengkap", "Telat masuk", ...
///
/// Web: `.legend-riwayat` (scan.html:2873-2892), two columns of small rounded
/// chips with a 9 px dot. Chips grow with the text scale.
///
/// Add an entry only for something the calendar really draws
/// (`.agents/rules/ui-design.md`).
///
/// ```dart
/// LegendRow(items: [
///   LegendItem(label: 'Lengkap', gradient: AppColors.successGradient),
///   LegendItem(label: 'Tidak ada absen', color: AppColors.softFillAlt,
///       borderColor: AppColors.legendEmptyBorder),
/// ])
/// ```
class LegendRow extends StatelessWidget {
  const LegendRow({super.key, required this.items, this.columns = 2});

  final List<LegendItem> items;

  /// web scan.html:2874 "grid-template-columns: repeat(2, minmax(0, 1fr))"
  final int columns;

  /// web scan.html:2889-2890 "width: 9px"
  static const double _dot = 9;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += columns) {
      final cells = <Widget>[];
      for (var c = 0; c < columns; c++) {
        if (c > 0) cells.add(const SizedBox(width: AppSpacing.s4));
        final index = i + c;
        cells.add(
          Expanded(
            child: index < items.length
                ? _Chip(item: items[index])
                : const SizedBox.shrink(),
          ),
        );
      }
      if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpacing.s4));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: cells,
          ),
        ),
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.item});

  final LegendItem item;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: item.label,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s6,
            vertical: AppSpacing.s4,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppRadii.r8),
            border: Border.all(color: AppColors.hairline),
          ),
          child: Row(
            children: [
              Container(
                width: LegendRow._dot,
                height: LegendRow._dot,
                decoration: BoxDecoration(
                  color: item.gradient == null ? item.color : null,
                  gradient: item.gradient,
                  borderRadius: BorderRadius.circular(AppRadii.r3),
                  border: item.borderColor == null
                      ? null
                      : Border.all(color: item.borderColor!),
                ),
              ),
              const SizedBox(width: AppSpacing.s6),
              Expanded(
                child: Text(
                  item.label,
                  style: AppText.caption.copyWith(color: AppColors.primaryDark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
