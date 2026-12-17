import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../strings/app_strings.dart';
import '../themes/app_colors.dart';
import '../themes/app_radii.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';

/// Builds the content of one day cell. [data] is whatever [MonthCalendarGrid]
/// looked up for [date], or null when there is none.
typedef MonthCellBuilder<T> =
    Widget Function(BuildContext context, DateTime date, T? data);

/// A month as a grid of seven columns, Sunday first, with a weekday header.
///
/// It draws no cell look and knows nothing about attendance or leave: a screen
/// passes [dataFor] and [cellBuilder]. The grid adds sizing, spacing, taps
/// and screen-reader names.
///
/// Layout follows the web (`scan.html:10386-10417`, 3067-3111): leading blank
/// cells equal the weekday of the 1st (Sunday = 0), rows are
/// `ceil((blanks + days) / 7)`, the gap is 5 and the minimum cell height is
/// 57, 49 or 40 for four, five or six rows. Cells are never lower than 48 dp
/// (`.agents/rules/ui-design.md`) and grow with the text scale. It is not
/// scrollable itself; put it in a scrolling body.
///
/// ```dart
/// MonthCalendarGrid<DayStatus>(
///   year: 2026,
///   month: 12,
///   dataFor: (date) => statuses[date],
///   cellBuilder: (context, date, status) => DayCell(date: date, status: status),
///   onDayTap: showDetail,
///   isDayTappable: (date) => !date.isAfter(today),
///   semanticLabelFor: (date, status) => status?.label,
/// )
/// ```
class MonthCalendarGrid<T> extends StatelessWidget {
  const MonthCalendarGrid({
    super.key,
    required this.year,
    required this.month,
    required this.dataFor,
    required this.cellBuilder,
    this.onDayTap,
    this.isDayTappable,
    this.semanticLabelFor,
    this.leadingBlankBuilder,
  });

  final int year;

  /// 1 to 12.
  final int month;
  final T? Function(DateTime date) dataFor;
  final MonthCellBuilder<T> cellBuilder;
  final ValueChanged<DateTime>? onDayTap;

  /// Builds the cells before day 1. The web draws dashed gray boxes there
  /// (`scan.html:10417-10420`, class `calendar-day gray`). Null leaves them
  /// empty. Cells after the last day stay empty, as in the web (kit-v1.1,
  /// CR-T2-3).
  final WidgetBuilder? leadingBlankBuilder;

  /// Tells which days react to a tap. Null means all days when [onDayTap] is
  /// set.
  final bool Function(DateTime date)? isDayTappable;

  /// Text read after the date, for example the status of the day.
  final String? Function(DateTime date, T? data)? semanticLabelFor;

  /// Number of blank cells before the 1st: Sunday is 0.
  static int leadingBlanks(int year, int month) =>
      DateTime(year, month).weekday % DateTime.daysPerWeek;

  /// Number of week rows the month needs: 4, 5 or 6.
  static int weekRows(int year, int month) {
    final days = DateUtils.getDaysInMonth(year, month);
    return ((leadingBlanks(year, month) + days) / DateTime.daysPerWeek).ceil();
  }

  double _minCellHeight(int rows) {
    final web = switch (rows) {
      4 => AppSizes.calendarCellMin4Weeks,
      5 => AppSizes.calendarCellMin5Weeks,
      _ => AppSizes.calendarCellMin6Weeks,
    };
    return math.max(web, AppSizes.minTouchTarget);
  }

  @override
  Widget build(BuildContext context) {
    final blanks = leadingBlanks(year, month);
    final days = DateUtils.getDaysInMonth(year, month);
    final rows = weekRows(year, month);
    final minHeight = _minCellHeight(rows);

    Widget cell(int row, int column) {
      final day = row * DateTime.daysPerWeek + column - blanks + 1;
      if (day < 1 && leadingBlankBuilder != null) {
        return leadingBlankBuilder!(context);
      }
      if (day < 1 || day > days) return const SizedBox.shrink();
      final date = DateTime(year, month, day);
      final data = dataFor(date);
      final tappable =
          onDayTap != null && (isDayTappable == null || isDayTappable!(date));
      final extra = semanticLabelFor?.call(date, data);
      final label = extra == null || extra.isEmpty
          ? AppStrings.fullDate(date)
          : '${AppStrings.fullDate(date)}, $extra';

      return Semantics(
        button: tappable,
        label: label,
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.r12),
                onTap: tappable ? () => onDayTap!(date) : null,
                child: cellBuilder(context, date, data),
              ),
            ),
          ),
        ),
      );
    }

    final header = Row(
      children: [
        for (final name in AppStrings.weekdayShort)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: header),
        for (var r = 0; r < rows; r++)
          Padding(
            padding: const EdgeInsets.only(top: AppSizes.calendarGap),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var c = 0; c < DateTime.daysPerWeek; c++) ...[
                    if (c > 0) const SizedBox(width: AppSizes.calendarGap),
                    Expanded(child: cell(r, c)),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
