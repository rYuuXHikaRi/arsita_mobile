import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../data/services/api/api_exception.dart';
import '../../core/strings/app_strings.dart';
import '../../core/strings/error_messages.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_dialog.dart';
import '../../core/widgets/arsita_text_field.dart';
import '../account_strings.dart';
import '../view_models/reset_pin_viewmodel.dart';
import 'account_alert_dialog.dart';

/// Reset PIN popup (`scan.html:8759-8795`, `js/account.js:1089-1106`).
class ResetPinDialog extends StatefulWidget {
  const ResetPinDialog({super.key, required this.viewModel});

  final ResetPinViewModel viewModel;

  static Future<void> show(
    BuildContext context, {
    required ResetPinViewModel viewModel,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: AppColors.accountScrim,
      builder: (_) => ResetPinDialog(viewModel: viewModel),
    );
  }

  @override
  State<ResetPinDialog> createState() => _ResetPinDialogState();
}

class _ResetPinDialogState extends State<ResetPinDialog> {
  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final feedback = await widget.viewModel.submit();
    if (!mounted) return;
    await AccountAlertDialog.show(
      context,
      kind: feedback.isSuccess
          ? AccountAlertKind.success
          : AccountAlertKind.error,
      title: feedback.title,
      message: feedback.message,
    );
    if (feedback.isSuccess && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return ArsitaDialog(
          title: AccountStrings.resetTitle,
          style: ArsitaDialogStyle.plain,
          maxWidth: AppSizes.accountDialogMaxWidth,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: AppSizes.minTouchTarget,
                    height: AppSizes.minTouchTarget,
                    decoration: BoxDecoration(
                      color: AppColors.softFill,
                      borderRadius: BorderRadius.circular(AppRadii.r12),
                    ),
                    child: const Center(
                      child: FaIcon(
                        FontAwesomeIcons.key,
                        color: AppColors.primary,
                        size: AppSizes.navIcon,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s14),
              ArsitaTextField(
                label: AccountStrings.pinOldLabel,
                controller: vm.oldPinController,
                hint: AccountStrings.pinOldHint,
                obscureText: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                enabled: !vm.isSubmitting,
                errorText: vm.oldPinError,
                onChanged: (_) => vm.clearFieldErrors(),
              ),
              const SizedBox(height: AppSpacing.s12),
              ArsitaTextField(
                label: AccountStrings.pinNewLabel,
                controller: vm.newPinController,
                hint: AccountStrings.pinNewHint(
                  vm.policy.minLength,
                  vm.policy.maxLength,
                ),
                obscureText: true,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(vm.policy.maxLength),
                ],
                enabled: !vm.isSubmitting,
                errorText: vm.newPinError,
                onChanged: (_) => vm.clearFieldErrors(),
              ),
              const SizedBox(height: AppSpacing.s12),
              ArsitaTextField(
                label: AccountStrings.pinConfirmLabel,
                controller: vm.confirmPinController,
                hint: AccountStrings.pinConfirmHint,
                obscureText: true,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(vm.policy.maxLength),
                ],
                enabled: !vm.isSubmitting,
                errorText: vm.confirmPinError,
                onChanged: (_) => vm.clearFieldErrors(),
              ),
              const SizedBox(height: AppSpacing.s12),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s9),
                decoration: BoxDecoration(
                  color: AppColors.summaryStart,
                  borderRadius: BorderRadius.circular(AppRadii.r12),
                  border: Border.all(color: AppColors.calendarEmptyBorder),
                ),
                child: Text(
                  vm.isLockedOut
                      ? ErrorMessages.forCode(
                          ApiErrorCode.pinLimit,
                          retryAfterSeconds: vm.lockoutSecondsRemaining,
                        )
                      : AccountStrings.pinRuleNote(
                          vm.policy.minLength,
                          vm.policy.maxLength,
                        ),
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(
                    color: vm.isLockedOut
                        ? AppColors.destructiveSolid
                        : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ArsitaButton(
                label: AccountStrings.pinSubmit,
                variant: ArsitaButtonVariant.primary,
                borderRadius: AppRadii.r14,
                isLoading: vm.isSubmitting,
                onPressed: vm.canSubmit ? _submit : null,
              ),
              const SizedBox(height: AppSpacing.s10),
              ArsitaButton(
                label: AppStrings.cancel,
                variant: ArsitaButtonVariant.dismiss,
                borderRadius: AppRadii.r14,
                onPressed: vm.isSubmitting
                    ? null
                    : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }
}
