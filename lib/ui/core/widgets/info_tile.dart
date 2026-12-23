import 'package:flutter/material.dart';

import '../themes/app_colors.dart';
import '../themes/app_radii.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';

/// A small card with a round-cornered icon, a caption and a value: the
/// "Jam Masuk" and "Jam Pulang" tiles of Beranda and the day detail.
///
/// Web: `.presensi-card-item` (scan.html:943-1014). The caption is 11 sp, not
/// the web's 8.5.
///
/// ```dart
/// InfoTile(
///   label: 'Jam Masuk',
///   value: '07:24',
///   icon: FaIcon(FontAwesomeIcons.rightToBracket),
///   iconColor: AppColors.successStart,
///   iconBackground: AppColors.masukTileBg,
/// )
/// ```
class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  final String label;
  final String value;

  /// Any icon widget. [iconColor] and the size are applied through an
  /// `IconTheme`, so both `Icon` and `FaIcon` work.
  final Widget icon;
  final Color iconColor;
  final Color iconBackground;

  /// web scan.html:967 "font-size: 13px"
  static const double _iconGlyph = 14;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$label, $value',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s10),
          decoration: BoxDecoration(
            color: AppColors.surfaceWarm,
            borderRadius: BorderRadius.circular(AppRadii.r14),
            border: Border.all(color: AppColors.softBorder),
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.tileIcon,
                height: AppSizes.tileIcon,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(AppRadii.r10),
                ),
                child: Center(
                  child: IconTheme(
                    data: IconThemeData(color: iconColor, size: _iconGlyph),
                    child: icon,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppText.caption.copyWith(
                        color: AppColors.mutedText,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    // Shrinks a long value on a narrow tile instead of
                    // cutting it off.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value,
                        maxLines: 1,
                        style: AppText.bodyStrong.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
