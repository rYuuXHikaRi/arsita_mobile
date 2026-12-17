import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_button.dart';
import '../account_strings.dart';
import '../view_models/simrs_access_viewmodel.dart';
import 'account_alert_dialog.dart';
import 'account_dialog_shell.dart';

/// Akses SIMRS screen (`scan_simrs.html`, `Design/05-akun/akses-simrs/landing.md`).
///
/// Outside demo mode, `GET /v1/simrs/access/me` checks eligibility and the
/// unimplemented scan/history/doctor-login flows show an honest pending state.
class SimrsAccessDialog extends StatefulWidget {
  const SimrsAccessDialog({super.key, required this.viewModel});

  final SimrsAccessViewModel viewModel;

  static Future<void> show(
    BuildContext context, {
    required SimrsAccessViewModel viewModel,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: AppColors.accountScrim,
      builder: (_) => SimrsAccessDialog(viewModel: viewModel),
    );
  }

  @override
  State<SimrsAccessDialog> createState() => _SimrsAccessDialogState();
}

class _SimrsAccessDialogState extends State<SimrsAccessDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.viewModel.loadAccess();
      }
    });
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _showResult(Future<dynamic> Function() action) async {
    final feedback = await action();
    if (!mounted) return;
    await AccountAlertDialog.show(
      context,
      kind: feedback.isSuccess
          ? AccountAlertKind.success
          : AccountAlertKind.info,
      title: feedback.title as String,
      message: feedback.message as String,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return AccountDialogShell(
          title: AccountStrings.simrsTitle,
          description: AccountStrings.simrsHeroDescription,
          onClose: () => Navigator.of(context).pop(),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: AppSizes.confirmIconCircle,
                  height: AppSizes.confirmIconCircle,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(AppRadii.r24),
                  ),
                  child: const Center(
                    child: FaIcon(
                      FontAwesomeIcons.qrcode,
                      color: AppColors.white,
                      size: AppSizes.confirmIcon,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s14),
              Text(
                AccountStrings.simrsEyebrow,
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(color: AppColors.accentEnd),
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                AccountStrings.simrsHeading,
                textAlign: TextAlign.center,
                style: AppText.titleLarge.copyWith(
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                AccountStrings.simrsHeroDescription,
                textAlign: TextAlign.center,
                style: AppText.bodyLarge.copyWith(color: AppColors.mutedBrown),
              ),
              const SizedBox(height: AppSpacing.s18),
              ArsitaButton(
                label: vm.primaryButtonLabel,
                icon: const FaIcon(FontAwesomeIcons.qrcode),
                variant: ArsitaButtonVariant.primary,
                borderRadius: AppRadii.r14,
                isLoading: vm.isBusy,
                onPressed: vm.canScan ? () => _showResult(vm.startScan) : null,
              ),
              const SizedBox(height: AppSpacing.s10),
              ArsitaButton(
                label: AccountStrings.simrsHistory,
                icon: const FaIcon(FontAwesomeIcons.calendarDays),
                variant: ArsitaButtonVariant.dismissSoft,
                borderRadius: AppRadii.r14,
                onPressed: () => _showResult(vm.openHistory),
              ),
              const SizedBox(height: AppSpacing.s16),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(AppRadii.r12),
                  border: Border.all(color: AppColors.softBorder),
                ),
                child: Text(
                  vm.statusMessage,
                  style: AppText.body.copyWith(color: AppColors.bodyInk),
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(
                vm.eligibilityNote,
                style: AppText.body.copyWith(color: AppColors.mutedBrown),
              ),
              const SizedBox(height: AppSpacing.s10),
              ArsitaButton(
                label: AccountStrings.simrsReload,
                variant: ArsitaButtonVariant.dismissSoft,
                borderRadius: AppRadii.r12,
                isLoading: vm.isLoading,
                onPressed: vm.isLoading ? null : vm.loadAccess,
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                AccountStrings.simrsFooter,
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(color: AppColors.mutedText),
              ),
            ],
          ),
          footer: ArsitaButton(
            label: AccountStrings.back,
            variant: ArsitaButtonVariant.dismiss,
            borderRadius: AppRadii.r12,
            onPressed: () => Navigator.of(context).pop(),
          ),
        );
      },
    );
  }
}
