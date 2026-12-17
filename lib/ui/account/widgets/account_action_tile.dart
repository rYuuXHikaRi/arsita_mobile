import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';

/// One row of the Akun menu: icon, title, description and a chevron.
///
/// Web: `.arsita-account-action` (css/account.css:107-218, built by `action()`
/// in js/account.js:150-156). Brown gradient, 16 padding, 12 radius, 14 gap.
/// The logout row is a solid brown and sits 20 below the rows above it.
///
/// ```dart
/// AccountActionTile(
///   icon: FontAwesomeIcons.key,
///   title: AccountStrings.resetTitle,
///   description: AccountStrings.resetDescription,
///   onPressed: openReset,
/// )
/// ```
class AccountActionTile extends StatelessWidget {
  const AccountActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onPressed,
    this.isLogout = false,
  });

  final IconData icon;
  final String title;
  final String description;

  /// Null disables the row (the web dims a disabled button to 60%).
  final VoidCallback? onPressed;

  /// Solid brown background instead of the gradient.
  final bool isLogout;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final radius = BorderRadius.circular(AppRadii.r12);

    return Semantics(
      button: true,
      enabled: enabled,
      label: '$title, $description',
      onTap: onPressed,
      child: ExcludeSemantics(
        child: Opacity(
          // web css/account.css:140-143 "opacity: .6"
          opacity: enabled ? 1 : 0.6,
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                color: isLogout ? AppColors.primary : null,
                gradient: isLogout ? null : AppColors.primaryGradient,
                borderRadius: radius,
                border: Border.all(color: AppColors.primary),
              ),
              child: InkWell(
                onTap: onPressed,
                borderRadius: radius,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: Row(
                    children: [
                      _GlyphColumn(icon: icon),
                      const SizedBox(width: AppSpacing.s14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: AppText.accountActionTitle.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            Text(
                              description,
                              style: AppText.accountActionDescription.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s14),
                      const _GlyphColumn(icon: FontAwesomeIcons.chevronRight),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A 24 wide column with a 21 glyph, used for the leading icon and the chevron
/// (the web styles every direct `i` of the row the same way).
class _GlyphColumn extends StatelessWidget {
  const _GlyphColumn({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.accountActionIconColumn,
      child: Center(
        child: FaIcon(
          icon,
          color: AppColors.white,
          size: AppSizes.accountActionIcon,
        ),
      ),
    );
  }
}
