import 'package:flutter/material.dart';

import '../strings/app_strings.dart';
import '../themes/app_colors.dart';
import '../themes/app_radii.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';
import '../themes/app_theme.dart';
import 'arsita_button.dart';

/// Shared themed confirmation dialog with Indonesian "Batal" dismiss button.
class ArsitaConfirmDialog extends StatelessWidget {
  const ArsitaConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel = AppStrings.cancel,
    this.icon = Icons.help_outline,
    this.destructive = false,
    this.cancelAboveConfirm = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData icon;
  final bool destructive;
  final bool cancelAboveConfirm;

  /// Shows a themed confirmation dialog and returns `true` only when confirmed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = AppStrings.cancel,
    IconData icon = Icons.help_outline,
    bool destructive = false,
    bool cancelAboveConfirm = false,
  }) async {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
    final result = await showDialog<bool>(
      context: context,
      barrierColor: ext.scrimColor,
      builder: (_) => ArsitaConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        icon: icon,
        destructive: destructive,
        cancelAboveConfirm: cancelAboveConfirm,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
    final accent = destructive ? AppColors.destructiveStart : AppColors.primary;

    final cancelBtn = ArsitaButton(
      label: cancelLabel,
      variant: ArsitaButtonVariant.dismissSoft,
      onPressed: () => Navigator.of(context).pop(false),
    );

    final confirmBtn = ArsitaButton(
      label: confirmLabel,
      variant: destructive
          ? ArsitaButtonVariant.destructive
          : ArsitaButtonVariant.primary,
      onPressed: () => Navigator.of(context).pop(true),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.confirmMaxWidth),
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.all(AppSpacing.s20),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s24,
              AppSpacing.s20,
              AppSpacing.s20,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.white, AppColors.surfaceCream],
              ),
              borderRadius: BorderRadius.circular(AppRadii.r24),
              boxShadow: ext.dialogShadow,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: AppSizes.confirmIconCircle,
                    height: AppSizes.confirmIconCircle,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: accent,
                        width: AppSizes.confirmIconRing,
                      ),
                    ),
                    child: Icon(
                      icon,
                      size: AppSizes.confirmIcon,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppText.titleLarge.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppText.bodyLarge.copyWith(color: AppColors.bodyInk),
                  ),
                  const SizedBox(height: AppSpacing.s20),
                  if (cancelAboveConfirm) ...[
                    cancelBtn,
                    const SizedBox(height: AppSpacing.s10),
                    confirmBtn,
                  ] else ...[
                    confirmBtn,
                    const SizedBox(height: AppSpacing.s10),
                    cancelBtn,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
