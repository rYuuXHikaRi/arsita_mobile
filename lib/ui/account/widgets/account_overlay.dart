import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/app_config.dart';
import '../../../data/repositories/pin/pin_repository.dart';
import '../../../data/repositories/profile/profile_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/repositories/simrs/simrs_repository.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_confirm_dialog.dart';
import '../account_strings.dart';
import '../view_models/edit_profile_viewmodel.dart';
import '../view_models/reset_pin_viewmodel.dart';
import '../view_models/simrs_access_viewmodel.dart';
import 'account_action_tile.dart';
import 'account_dialog_shell.dart';
import 'edit_profile_dialog.dart';
import 'profile_photo_picker.dart';
import 'reset_pin_dialog.dart';
import 'simrs_access_dialog.dart';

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

  Future<void> _openEditProfile() {
    final profileRepo = context.read<ProfileRepository>();
    final config = _maybeRead<AppConfig>();
    return EditProfileDialog.show(
      context,
      viewModel: EditProfileViewModel(
        profileRepository: profileRepo,
        useFakeRepositories: config?.useFakeRepositories ?? false,
        photoPicker: () => pickProfilePhotoBytes(context),
      ),
    );
  }

  Future<void> _openResetPin() {
    final pinRepo = context.read<PinRepository>();
    return ResetPinDialog.show(
      context,
      viewModel: ResetPinViewModel(pinRepository: pinRepo),
    );
  }

  Future<void> _openSimrsAccess() {
    final simrsRepo = context.read<SimrsRepository>();
    return SimrsAccessDialog.show(
      context,
      viewModel: SimrsAccessViewModel(simrsRepository: simrsRepo),
    );
  }

  T? _maybeRead<T>() {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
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
            onPressed: _openEditProfile,
          ),
          const SizedBox(height: AppSpacing.s12),
          AccountActionTile(
            icon: FontAwesomeIcons.key,
            title: AccountStrings.resetTitle,
            description: AccountStrings.resetDescription,
            onPressed: _openResetPin,
          ),
          const SizedBox(height: AppSpacing.s12),
          AccountActionTile(
            icon: FontAwesomeIcons.qrcode,
            title: AccountStrings.simrsTitle,
            description: AccountStrings.simrsDescription,
            onPressed: _openSimrsAccess,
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
