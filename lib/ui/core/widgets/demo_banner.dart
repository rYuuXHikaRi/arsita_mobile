import 'package:flutter/material.dart';

import '../strings/app_strings.dart';
import '../themes/app_colors.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';

/// Displays a visible DEMO banner above [child] when fake repositories are active.
class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key, required this.isDemo, required this.child});

  final bool isDemo;
  final Widget child;

  static final TextStyle _badgeStyle = AppText.banner.copyWith(
    color: AppColors.bannerInk,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.0,
  );

  static final TextStyle _messageStyle = AppText.banner.copyWith(
    color: AppColors.bannerInk,
    fontWeight: FontWeight.w400,
  );

  @override
  Widget build(BuildContext context) {
    if (!isDemo) {
      return child;
    }

    return Column(
      children: [
        Material(
          color: AppColors.bannerBackground,
          child: SafeArea(
            bottom: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s4,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(AppStrings.demoBadge, style: _badgeStyle),
                  SizedBox(width: AppSpacing.s8),
                  Flexible(
                    child: Text(
                      AppStrings.demoMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _messageStyle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
  }
}
