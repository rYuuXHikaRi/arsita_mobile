import 'package:flutter/material.dart';

import '../strings/app_strings.dart';
import '../themes/app_colors.dart';
import '../themes/app_radii.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';

/// The brown bar above a calendar: previous month, the month and year as a
/// button that opens the period picker, next month.
///
/// Web: `#calendarNav` and `.period-picker-trigger` (scan.html:1294-1316,
/// 2760-2772, 4528-4579). The web buttons are 31 px; here every button is at
/// least 48 dp. The bar draws the same brown texture as the app shell.
///
/// ```dart
/// CalendarMonthBar(
///   year: 2026,
///   month: 12,
///   onPrevious: vm.previousMonth,
///   onNext: vm.nextMonth,
///   onPickPeriod: () => PeriodPickerDialog.show(context, ...),
/// )
/// ```
class CalendarMonthBar extends StatelessWidget {
  const CalendarMonthBar({
    super.key,
    required this.year,
    required this.month,
    required this.onPrevious,
    required this.onNext,
    this.onPickPeriod,
  });

  final int year;

  /// 1 to 12.
  final int month;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Opens the period picker. When null the title is plain text.
  final VoidCallback? onPickPeriod;

  @override
  Widget build(BuildContext context) {
    final title = AppStrings.monthYear(year, month).toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s6,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary,
        image: const DecorationImage(
          image: AssetImage('assets/images/bg-arsita.jpg'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.multiply),
        ),
        borderRadius: BorderRadius.circular(AppRadii.r12),
      ),
      child: Row(
        children: [
          _BarButton(
            icon: Icons.chevron_left,
            semanticLabel: AppStrings.previousMonth,
            onPressed: onPrevious,
          ),
          Expanded(
            child: Center(
              child: _Title(
                title: title,
                semanticTitle: AppStrings.monthYear(year, month),
                onTap: onPickPeriod,
              ),
            ),
          ),
          _BarButton(
            icon: Icons.chevron_right,
            semanticLabel: AppStrings.nextMonth,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Material(
          color: onPressed == null
              ? AppColors.onDarkFillSoft
              : AppColors.onDarkFill,
          borderRadius: BorderRadius.circular(AppRadii.r9),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.r9),
            onTap: onPressed,
            child: SizedBox(
              width: AppSizes.minTouchTarget,
              height: AppSizes.minTouchTarget,
              child: Icon(
                icon,
                color: onPressed == null
                    ? AppColors.onDarkBorder
                    : AppColors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({
    required this.title,
    required this.semanticTitle,
    required this.onTap,
  });

  final String title;
  final String semanticTitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.periodTitle.copyWith(color: AppColors.white),
    );
    if (onTap == null) {
      return Semantics(header: true, label: semanticTitle, child: text);
    }
    return Semantics(
      button: true,
      label: '$semanticTitle, ${AppStrings.changePeriod}',
      child: ExcludeSemantics(
        child: Material(
          color: AppColors.onDarkFillSoft,
          borderRadius: BorderRadius.circular(AppRadii.r12),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.r12),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTouchTarget,
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.r12),
                border: Border.all(color: AppColors.onDarkBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(child: text),
                  const SizedBox(width: AppSpacing.s6),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.white,
                    size: AppSizes.buttonIcon,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
