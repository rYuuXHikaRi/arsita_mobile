import 'package:flutter/material.dart';

import '../strings/app_strings.dart';
import '../themes/app_colors.dart';
import '../themes/app_radii.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';
import '../themes/app_theme.dart';
import 'arsita_button.dart';

/// How [ArsitaDialog] draws its heading.
enum ArsitaDialogStyle {
  /// Brown gradient header with a white title and an optional close icon.
  /// The account, leave and period dialogs use it
  /// (web css/account.css:77-85 "background: linear-gradient(135deg, #5a2d12, #7a3b12)").
  headered,

  /// Warm card with a dark-brown title on top and no header band. The
  /// Riwayat, Jadwal, manual attendance and payslip popups use it
  /// (web scan.html:1468-1480 "#popupTime .popup-content").
  plain,
}

/// The one wrapper for every web popup (`.popup-overlay` in `scan.html`).
///
/// It draws a rounded card with a heading, a scrollable [body] and a [footer]
/// that stays pinned below the scroll area. Place it inside a route page
/// (`ArsitaOverlayPage`) or `showDialog`.
///
/// * [style] picks the heading, see [ArsitaDialogStyle].
/// * [fullScreen] fills the screen below the status bar instead of floating
///   as a card, for example the payslip preview.
/// * Screen readers hear the dialog as a named route with [title] as its name.
///
/// ```dart
/// ArsitaDialog(
///   title: 'Riwayat Presensi',
///   style: ArsitaDialogStyle.plain,
///   body: calendar,
///   onClose: () => context.pop(),
/// )
/// ```
class ArsitaDialog extends StatelessWidget {
  const ArsitaDialog({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    this.footer,
    this.onClose,
    this.maxWidth = AppSizes.dialogMaxWidth,
    this.closeLabel = AppStrings.close,
    this.style = ArsitaDialogStyle.headered,
    this.fullScreen = false,
  });

  final String title;
  final String? subtitle;
  final Widget body;

  /// Pinned below the body. When null and [onClose] is set, a close button.
  final Widget? footer;
  final VoidCallback? onClose;
  final double maxWidth;
  final String closeLabel;
  final ArsitaDialogStyle style;
  final bool fullScreen;

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;

    final column = Column(
      mainAxisSize: fullScreen ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (style == ArsitaDialogStyle.headered)
          _Header(
            title: title,
            subtitle: subtitle,
            onClose: onClose,
            gradient: ext.dialogHeaderGradient,
          ),
        if (style == ArsitaDialogStyle.plain) _PlainTitle(title: title),
        if (fullScreen)
          Expanded(child: _scrollBody())
        else
          Flexible(child: _scrollBody()),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            0,
            AppSpacing.s16,
            AppSpacing.s16,
          ),
          child:
              footer ??
              (onClose != null
                  ? ArsitaButton(
                      label: closeLabel,
                      variant: ArsitaButtonVariant.dismiss,
                      onPressed: onClose,
                    )
                  : const SizedBox.shrink()),
        ),
      ],
    );

    final Widget card;
    if (fullScreen) {
      card = Material(
        color: style == ArsitaDialogStyle.plain
            ? AppColors.surfaceWarm
            : AppColors.white,
        child: SafeArea(child: column),
      );
    } else {
      final plain = style == ArsitaDialogStyle.plain;
      final radius = plain ? AppRadii.r22 : ext.dialogRadius;
      card = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight:
                MediaQuery.sizeOf(context).height *
                AppSizes.dialogMaxHeightFactor,
          ),
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s14,
                vertical: AppSpacing.s16,
              ),
              decoration: BoxDecoration(
                color: plain ? AppColors.surfaceWarm : AppColors.white,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: plain
                      ? AppColors.plainDialogBorder
                      : AppColors.softBorder,
                ),
                boxShadow: plain ? ext.plainDialogShadow : ext.dialogShadow,
              ),
              clipBehavior: Clip.antiAlias,
              child: column,
            ),
          ),
        ),
      );
    }

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: card,
    );
  }

  Widget _scrollBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: body,
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.onClose,
    required this.gradient,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onClose;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s18,
        AppSpacing.s14,
        AppSpacing.s10,
        AppSpacing.s14,
      ),
      decoration: BoxDecoration(gradient: gradient),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppText.title.copyWith(color: AppColors.white),
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    subtitle!,
                    style: AppText.body.copyWith(color: AppColors.softFill),
                  ),
                ],
              ],
            ),
          ),
          if (onClose != null)
            IconButton(
              onPressed: onClose,
              tooltip: AppStrings.closeSemantics,
              icon: const Icon(Icons.close, color: AppColors.white),
              constraints: const BoxConstraints(
                minWidth: AppSizes.minTouchTarget,
                minHeight: AppSizes.minTouchTarget,
              ),
            ),
        ],
      ),
    );
  }
}

class _PlainTitle extends StatelessWidget {
  const _PlainTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s16,
        AppSpacing.s16,
        0,
      ),
      child: Semantics(
        header: true,
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: AppText.title.copyWith(color: AppColors.primaryDark),
        ),
      ),
    );
  }
}
