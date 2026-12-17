import 'package:flutter/material.dart';

import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../account_strings.dart';

/// The dialog frame of the Akun screens: brown header with a title, a line of
/// description and a close button, then a scrolling body and an optional
/// footer.
///
/// The web styles these dialogs on their own (`css/account.css`), apart from
/// the Beranda popups, so they do not use `ArsitaDialog`: the header padding,
/// title size, border colour and corner radius all differ. It is shared by the
/// Akun menu and Edit Profil, so it lives here and not in the kit.
///
/// Values are the phone ones (540 px and narrower). The web's 5 px backdrop
/// blur is left out (`.agents/rules/ui-design.md`); the close button is 48 dp,
/// not the web's 42 px.
///
/// ```dart
/// AccountDialogShell(
///   title: AccountStrings.menuTitle,
///   description: AccountStrings.menuDescription,
///   onClose: () => context.pop(),
///   body: const Text('...'),
/// )
/// ```
class AccountDialogShell extends StatelessWidget {
  const AccountDialogShell({
    super.key,
    required this.title,
    required this.description,
    required this.onClose,
    required this.body,
    this.footer,
    this.maxWidth = AppSizes.accountDialogMaxWidth,
  });

  final String title;
  final String description;
  final VoidCallback onClose;
  final Widget body;

  /// Pinned below the scrolling body, with the web's footer padding.
  final Widget? footer;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxHeight =
        media.size.height -
        media.padding.vertical -
        2 * AppSizes.accountOverlayPadding;

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.accountOverlayPadding),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxWidth,
                maxHeight: maxHeight,
              ),
              child: Material(
                color: Colors.transparent,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadii.r20),
                    border: Border.all(color: AppColors.accountDialogBorder),
                    boxShadow: AppColors.accountDialogShadow,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.r20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(
                          title: title,
                          description: description,
                          onClose: onClose,
                        ),
                        Flexible(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSpacing.s18),
                            child: body,
                          ),
                        ),
                        if (footer != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s18,
                              vertical: AppSpacing.s14,
                            ),
                            child: footer,
                          ),
                      ],
                    ),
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

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.description,
    required this.onClose,
  });

  final String title;
  final String description;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s18,
        AppSpacing.s19,
        AppSpacing.s18,
        AppSpacing.s16,
      ),
      decoration: const BoxDecoration(
        gradient: AppColors.dialogHeaderGradient,
        border: Border(bottom: BorderSide(color: AppColors.primary)),
      ),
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
                    style: AppText.accountTitle.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s6),
                Text(
                  description,
                  style: AppText.accountDescription.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Semantics(
            button: true,
            label: AccountStrings.closeDialog(title),
            onTap: onClose,
            child: ExcludeSemantics(
              child: Material(
                color: AppColors.accountCloseFill,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.r12),
                  side: const BorderSide(color: AppColors.accountCloseBorder),
                ),
                child: InkWell(
                  onTap: onClose,
                  borderRadius: BorderRadius.circular(AppRadii.r12),
                  child: SizedBox(
                    width: AppSizes.minTouchTarget,
                    height: AppSizes.minTouchTarget,
                    child: Center(
                      child: Text(
                        '×',
                        style: AppText.accountCloseGlyph.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
