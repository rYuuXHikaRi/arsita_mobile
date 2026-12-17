import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/profile/profile_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_confirm_dialog.dart';
import '../../core/widgets/arsita_dialog.dart';
import '../../core/widgets/empty_view.dart';
import '../account_strings.dart';
import 'account_action_tile.dart';
import 'account_dialog_shell.dart';

/// The Akun menu ("Pengaturan Akun"), opened from the bottom navigation.
///
/// Same content and order as the web (`js/account.js` `createUi()`, 165-187):
/// the employee name, then Edit Profil, Reset PIN, Akses SIMRS and Logout.
/// The NIP, division and device lines this screen used to show are not in the
/// web menu; they belong to Edit Profil.
class AccountOverlay extends StatefulWidget {
  const AccountOverlay({super.key});

  @override
  State<AccountOverlay> createState() => _AccountOverlayState();
}

class _AccountOverlayState extends State<AccountOverlay> {
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileRepository>().loadProfile();
      }
    });
  }

  Future<void> _confirmAndLogout() async {
    if (_loggingOut) return;
    final confirmed = await ArsitaConfirmDialog.show(
      context,
      title: AccountStrings.logoutConfirmTitle,
      message: AccountStrings.logoutConfirmMessage,
      confirmLabel: AccountStrings.logoutConfirmYes,
      icon: Icons.logout,
      cancelAboveConfirm: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _loggingOut = true);
    final profileRepo = context.read<ProfileRepository>();
    final sessionRepo = context.read<SessionRepository>();
    await sessionRepo.logout();
    profileRepo.clear();
  }

  /// TODO(T4.3, T4.4): replace with the Edit Profil, Reset PIN and Akses SIMRS
  /// screens, then delete this method and `AccountStrings.notBuiltYet`.
  Future<void> _openNotBuiltYet(String title) {
    return showDialog<void>(
      context: context,
      barrierColor: AppColors.accountScrim,
      builder: (dialogContext) => ArsitaDialog(
        title: title,
        onClose: () => Navigator.of(dialogContext).pop(),
        body: const EmptyView(
          icon: Icons.hourglass_empty_rounded,
          message: AccountStrings.notBuiltYet,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<ProfileRepository>().profile?.name;
    final displayName = (name == null || name.isEmpty)
        ? AccountStrings.fallbackName
        : name;

    return AccountDialogShell(
      title: AccountStrings.menuTitle,
      description: AccountStrings.menuDescription,
      onClose: () => context.pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s18),
            child: Text(
              displayName,
              style: AppText.accountName.copyWith(color: AppColors.bodyInkAlt),
            ),
          ),
          AccountActionTile(
            icon: FontAwesomeIcons.userPen,
            title: AccountStrings.editTitle,
            description: AccountStrings.editDescription,
            onPressed: () => _openNotBuiltYet(AccountStrings.editTitle),
          ),
          const SizedBox(height: AppSpacing.s12),
          AccountActionTile(
            icon: FontAwesomeIcons.key,
            title: AccountStrings.resetTitle,
            description: AccountStrings.resetDescription,
            onPressed: () => _openNotBuiltYet(AccountStrings.resetTitle),
          ),
          const SizedBox(height: AppSpacing.s12),
          AccountActionTile(
            icon: FontAwesomeIcons.qrcode,
            title: AccountStrings.simrsTitle,
            description: AccountStrings.simrsDescription,
            onPressed: () => _openNotBuiltYet(AccountStrings.simrsTitle),
          ),
          const SizedBox(height: AppSpacing.s20),
          AccountActionTile(
            icon: FontAwesomeIcons.rightFromBracket,
            title: AccountStrings.logoutTitle,
            description: AccountStrings.logoutDescription,
            isLogout: true,
            onPressed: _loggingOut ? null : _confirmAndLogout,
          ),
        ],
      ),
    );
  }
}
