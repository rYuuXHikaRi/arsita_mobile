import 'package:flutter/material.dart';

import '../themes/app_colors.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';
import '../themes/app_theme.dart';

/// Visual variants for [ArsitaButton].
enum ArsitaButtonVariant { primary, dismiss, dismissSoft, destructive, success }

/// Shared themed button supporting gradient, flat, loading, and disabled states.
class ArsitaButton extends StatelessWidget {
  const ArsitaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ArsitaButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.height = AppSizes.minTouchTarget,
    this.flatColor,
    this.borderRadius,
    this.gradient,
    this.foregroundColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final ArsitaButtonVariant variant;
  final Widget? icon;
  final bool isLoading;
  final bool fullWidth;
  final double height;
  final Color? flatColor;
  final double? borderRadius;

  /// Replaces the variant's gradient (the period picker confirm button).
  final Gradient? gradient;

  /// Replaces the variant's text and icon colour.
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
    final radius = borderRadius ?? ext.buttonRadius;
    final isDisabled = onPressed == null || isLoading;

    Gradient? effectiveGradient = gradient;
    Color? backgroundColor = flatColor;
    Color textColor = foregroundColor ?? AppColors.white;
    List<BoxShadow>? shadow;

    if (backgroundColor == null && effectiveGradient == null) {
      switch (variant) {
        case ArsitaButtonVariant.primary:
          effectiveGradient = ext.primaryGradient;
          shadow = ext.buttonShadow;
        case ArsitaButtonVariant.dismiss:
          backgroundColor = AppColors.primary;
        case ArsitaButtonVariant.dismissSoft:
          backgroundColor = AppColors.softFill;
          textColor = foregroundColor ?? AppColors.primaryDark;
        case ArsitaButtonVariant.destructive:
          effectiveGradient = ext.destructiveGradient;
        case ArsitaButtonVariant.success:
          effectiveGradient = ext.successGradient;
      }
    } else if (effectiveGradient != null) {
      shadow = ext.buttonShadow;
    }

    if (isDisabled && foregroundColor == null) {
      textColor = variant == ArsitaButtonVariant.dismissSoft
          ? AppColors.mutedText
          : AppColors.white;
    }

    Widget content = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: AppSizes.buttonSpinner,
            height: AppSizes.buttonSpinner,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
        ] else if (icon != null) ...[
          IconTheme(
            data: IconThemeData(color: textColor, size: AppSizes.buttonIcon),
            child: icon!,
          ),
          const SizedBox(width: AppSpacing.s8),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.button.copyWith(color: textColor),
          ),
        ),
      ],
    );

    return Opacity(
      opacity: isDisabled ? 0.55 : 1.0,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isDisabled ? null : onPressed,
          borderRadius: BorderRadius.circular(radius),
          child: Ink(
            height: height < AppSizes.minTouchTarget
                ? AppSizes.minTouchTarget
                : height,
            width: fullWidth ? double.infinity : null,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s18,
              vertical: AppSpacing.s10,
            ),
            decoration: BoxDecoration(
              color: effectiveGradient == null
                  ? (backgroundColor ?? AppColors.disabledGrey)
                  : null,
              gradient: effectiveGradient,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: isDisabled ? null : shadow,
            ),
            child: Center(widthFactor: fullWidth ? null : 1.0, child: content),
          ),
        ),
      ),
    );
  }
}
