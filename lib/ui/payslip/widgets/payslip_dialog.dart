import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../routing/routes.dart';
import '../../account/widgets/account_alert_dialog.dart';
import '../../core/strings/app_strings.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_dialog.dart';
import '../../core/widgets/arsita_text_field.dart';
import '../../core/widgets/period_picker_dialog.dart';
import '../../core/widgets/pin_keypad.dart';
import '../payslip_strings.dart';
import '../view_models/payslip_viewmodel.dart';

/// Slip Gaji popup overlay (`scan.html:8551-8650`): period step (read-only NIP
/// + `PeriodPickerDialog`) and 6-digit PIN step (`PinKeypad`).
///
/// After a correct PIN the payslip PDF is fetched and the dialog is replaced by
/// the preview route (`PayslipPreviewDialog`).
class PayslipDialog extends StatefulWidget {
  const PayslipDialog({super.key, required this.viewModel});

  final PayslipViewModel viewModel;

  @override
  State<PayslipDialog> createState() => _PayslipDialogState();
}

class _PayslipDialogState extends State<PayslipDialog> {
  late final TextEditingController _nipController;

  @override
  void initState() {
    super.initState();
    _nipController = TextEditingController(text: widget.viewModel.nip);
    widget.viewModel.addListener(_onVmChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.viewModel.initialize();
      }
    });
  }

  void _onVmChanged() {
    final nextNip = widget.viewModel.nip;
    if (_nipController.text != nextNip) {
      _nipController.text = nextNip;
    }

    final preview = widget.viewModel.consumePreview();
    if (preview != null && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // Replace this dialog: its view model (and the PIN step) is gone, the
        // payslip lives on only in the preview.
        context.pushReplacement(Routes.slipGajiPreview, extra: preview);
      });
      return;
    }

    final feedback = widget.viewModel.consumeFeedback();
    if (feedback != null && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        AccountAlertDialog.show(
          context,
          kind: feedback.isError
              ? AccountAlertKind.error
              : AccountAlertKind.info,
          title: feedback.title,
          message: feedback.message,
        );
      });
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onVmChanged);
    _nipController.dispose();
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _pickPeriod() async {
    final picked = await PeriodPickerDialog.show(
      context,
      title: PayslipStrings.pickPeriodTitle,
      initialMonth: widget.viewModel.month,
      initialYear: widget.viewModel.year,
    );
    if (picked != null && mounted) {
      widget.viewModel.setPeriod(month: picked.month, year: picked.year);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final isPinStep = vm.step == PayslipStep.pin;
        return ArsitaDialog(
          title: isPinStep ? PayslipStrings.pinTitle : PayslipStrings.title,
          style: ArsitaDialogStyle.plain,
          maxWidth: AppSizes.dialogMaxWidth,
          body: isPinStep
              ? _PinStepBody(vm: vm)
              : _PeriodStepBody(
                  vm: vm,
                  nipController: _nipController,
                  onPickPeriod: _pickPeriod,
                ),
          footer: isPinStep
              ? ArsitaButton(
                  label: PayslipStrings.backLabel,
                  variant: ArsitaButtonVariant.dismissSoft,
                  flatColor: AppColors.softFillAlt,
                  foregroundColor: AppColors.periodCancelText,
                  borderRadius: AppRadii.r12,
                  onPressed: vm.isSubmitting ? null : vm.backToPeriod,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ArsitaButton(
                      label: PayslipStrings.viewPayslip,
                      icon: const FaIcon(FontAwesomeIcons.eye),
                      gradient: AppColors.periodConfirmGradient,
                      borderRadius: AppRadii.r14,
                      onPressed: vm.proceedToPin,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    ArsitaButton(
                      label: AppStrings.close,
                      variant: ArsitaButtonVariant.dismissSoft,
                      flatColor: AppColors.softFillAlt,
                      foregroundColor: AppColors.periodCancelText,
                      borderRadius: AppRadii.r12,
                      onPressed: () => context.pop(),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _PeriodStepBody extends StatelessWidget {
  const _PeriodStepBody({
    required this.vm,
    required this.nipController,
    required this.onPickPeriod,
  });

  final PayslipViewModel vm;
  final TextEditingController nipController;
  final VoidCallback onPickPeriod;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _StepIconBadge(icon: FontAwesomeIcons.fileInvoiceDollar),
        const SizedBox(height: AppSpacing.s8),
        Text(
          PayslipStrings.periodSubtitle,
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: AppColors.mutedText),
        ),
        if (vm.periodErrorMessage != null &&
            vm.periodErrorMessage!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s12),
          Container(
            padding: const EdgeInsets.all(AppSpacing.s12),
            decoration: BoxDecoration(
              color: AppColors.chipRejectedBg,
              borderRadius: BorderRadius.circular(AppRadii.r12),
              border: Border.all(color: AppColors.chipRejectedBorder),
            ),
            child: Text(
              vm.periodErrorMessage!,
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.destructiveSolid),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s14),
        ArsitaTextField(
          label: PayslipStrings.nipLabel,
          controller: nipController,
          enabled: false,
        ),
        const SizedBox(height: AppSpacing.s14),
        ExcludeSemantics(
          child: Text(
            PayslipStrings.periodLabel,
            style: AppText.label.copyWith(color: AppColors.mutedWarm),
          ),
        ),
        const SizedBox(height: AppSpacing.s7),
        Semantics(
          button: true,
          label: '${PayslipStrings.periodLabel}: ${vm.periodDisplay}',
          onTap: onPickPeriod,
          child: ExcludeSemantics(
            child: Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadii.r12),
              child: InkWell(
                onTap: onPickPeriod,
                borderRadius: BorderRadius.circular(AppRadii.r12),
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.minTouchTarget,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s10,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.r12),
                    border: Border.all(color: AppColors.periodFieldBorder),
                  ),
                  child: Row(
                    children: [
                      const FaIcon(
                        FontAwesomeIcons.calendar,
                        size: AppSizes.buttonIcon,
                        color: AppColors.accentEnd,
                      ),
                      const SizedBox(width: AppSpacing.s10),
                      Expanded(
                        child: Text(
                          vm.periodDisplay,
                          style: AppText.selectValue.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PinStepBody extends StatelessWidget {
  const _PinStepBody({required this.vm});

  final PayslipViewModel vm;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _StepIconBadge(icon: FontAwesomeIcons.lock),
        const SizedBox(height: AppSpacing.s8),
        Text(
          PayslipStrings.pinInfo(vm.monthName, vm.year),
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: AppColors.mutedText),
        ),
        const SizedBox(height: AppSpacing.s14),
        PinDots(length: PayslipViewModel.pinLength, filled: vm.pin.length),
        if (vm.isSubmitting) ...[
          const SizedBox(height: AppSpacing.s12),
          const Center(
            child: SizedBox(
              width: AppSizes.buttonSpinner,
              height: AppSizes.buttonSpinner,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ],
        if (vm.pinErrorMessage != null && vm.pinErrorMessage!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s12),
          Container(
            padding: const EdgeInsets.all(AppSpacing.s12),
            decoration: BoxDecoration(
              color: AppColors.chipRejectedBg,
              borderRadius: BorderRadius.circular(AppRadii.r12),
              border: Border.all(color: AppColors.chipRejectedBorder),
            ),
            child: Text(
              vm.lockoutSecondsRemaining > 0
                  ? PayslipStrings.errorWithCountdown(
                      vm.pinErrorMessage!,
                      vm.lockoutSecondsRemaining,
                    )
                  : vm.pinErrorMessage!,
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.destructiveSolid),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s14),
        PinKeypad(
          disabled: vm.isKeypadDisabled,
          onDigit: vm.appendDigit,
          onBackspace: vm.backspace,
          onClear: vm.clearPin,
        ),
      ],
    );
  }
}

class _StepIconBadge extends StatelessWidget {
  const _StepIconBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: AppSizes.minTouchTarget,
        height: AppSizes.minTouchTarget,
        decoration: BoxDecoration(
          gradient: AppColors.periodConfirmGradient,
          borderRadius: BorderRadius.circular(AppRadii.r12),
        ),
        child: Center(
          child: FaIcon(
            icon,
            size: AppSizes.buttonIcon,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}
