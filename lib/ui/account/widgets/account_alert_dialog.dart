import 'package:flutter/material.dart';

import '../../core/themes/app_colors.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_dialog.dart';
import '../account_strings.dart';

/// Visual kind of [AccountAlertDialog].
enum AccountAlertKind { success, error, warning, info }

/// Themed alert popup replacing the web's SweetAlert2 popups in Akun flows
/// (`.agents/rules/ui-design.md`: every dialog is themed).
class AccountAlertDialog extends StatelessWidget {
  const AccountAlertDialog({
    super.key,
    required this.kind,
    required this.title,
    required this.message,
    this.confirmLabel = AccountStrings.ok,
  });

  final AccountAlertKind kind;
  final String title;
  final String message;
  final String confirmLabel;

  static Future<void> show(
    BuildContext context, {
    required AccountAlertKind kind,
    required String title,
    required String message,
    String confirmLabel = AccountStrings.ok,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: AppColors.accountScrim,
      builder: (_) => AccountAlertDialog(
        kind: kind,
        title: title,
        message: message,
        confirmLabel: confirmLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (icon, iconColor, bg) = switch (kind) {
      AccountAlertKind.success => (
        Icons.check_circle_outline,
        AppColors.chipApprovedText,
        AppColors.chipApprovedBg,
      ),
      AccountAlertKind.error => (
        Icons.error_outline,
        AppColors.destructiveSolid,
        AppColors.chipRejectedBg,
      ),
      AccountAlertKind.warning => (
        Icons.warning_amber_rounded,
        AppColors.amberText,
        AppColors.amberCardBg,
      ),
      AccountAlertKind.info => (
        Icons.info_outline,
        AppColors.primary,
        AppColors.softFill,
      ),
    };

    return ArsitaDialog(
      title: title,
      style: ArsitaDialogStyle.plain,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            backgroundColor: bg,
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppText.bodyLarge.copyWith(color: AppColors.bodyInk),
          ),
        ],
      ),
      footer: ArsitaButton(
        label: confirmLabel,
        variant: ArsitaButtonVariant.primary,
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }
}
