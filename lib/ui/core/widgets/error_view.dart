import 'package:flutter/material.dart';

import '../strings/app_strings.dart';
import '../themes/app_colors.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';
import 'arsita_button.dart';

/// Shared error state view with an optional retry action.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    this.message = AppStrings.errorDefault,
    this.onRetry,
    this.retryLabel = AppStrings.retry,
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.errorViewMaxWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: AppSizes.stateIcon,
                color: AppColors.destructiveStart,
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppColors.bodyInk,
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.s16),
                ArsitaButton(
                  label: retryLabel,
                  icon: const Icon(Icons.refresh),
                  onPressed: onRetry,
                  fullWidth: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
