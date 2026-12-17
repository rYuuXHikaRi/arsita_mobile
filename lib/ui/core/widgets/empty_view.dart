import 'package:flutter/material.dart';

import '../strings/app_strings.dart';
import '../themes/app_colors.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';

/// Shared empty state view with an optional follow-up action.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    this.message = AppStrings.emptyDefault,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSizes.stateIcon, color: AppColors.mutedText),
            const SizedBox(height: AppSpacing.s16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.mutedWarm,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.s16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
