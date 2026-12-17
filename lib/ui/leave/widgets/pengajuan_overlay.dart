import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../core/strings/app_strings.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_motion.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/themes/app_theme.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_card.dart';
import '../../core/widgets/arsita_dialog.dart';
import '../../core/widgets/arsita_toast.dart';
import '../leave_strings.dart';
import '../view_models/leave_viewmodel.dart';
import 'leave_detail_dialog.dart';
import 'leave_form_dialog.dart';
import 'leave_history_dialog.dart';

/// Root overlay widget for `/pengajuan` routing between chooser, manual info,
/// leave form, history, and detail dialogs.
class PengajuanOverlay extends StatefulWidget {
  const PengajuanOverlay({super.key, required this.viewModel});

  final LeaveViewModel viewModel;

  @override
  State<PengajuanOverlay> createState() => _PengajuanOverlayState();
}

class _PengajuanOverlayState extends State<PengajuanOverlay> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onVmChanged);
  }

  void _onVmChanged() {
    final msg = widget.viewModel.consumeToast();
    if (msg != null && mounted) {
      showArsitaToast(context, message: msg, kind: ArsitaToastKind.success);
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onVmChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  void _closeOverlay() {
    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: AppMotion.of(context, AppMotion.quick),
      curve: AppMotion.curve,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final vm = widget.viewModel;
          return switch (vm.step) {
            LeaveStep.chooser => _ChooserDialog(
              onChooseCuti: vm.openCutiForm,
              onChooseManual: vm.openManual,
              onClose: _closeOverlay,
            ),
            LeaveStep.manual => _ManualInfoDialog(onClose: _closeOverlay),
            LeaveStep.form => LeaveFormDialog(
              viewModel: vm,
              onClose: _closeOverlay,
            ),
            LeaveStep.history => LeaveHistoryDialog(
              viewModel: vm,
              onClose: _closeOverlay,
            ),
            LeaveStep.detail =>
              vm.selectedRequest != null
                  ? LeaveDetailDialog(
                      viewModel: vm,
                      request: vm.selectedRequest!,
                    )
                  : LeaveHistoryDialog(viewModel: vm, onClose: _closeOverlay),
          };
        },
      ),
    );
  }
}

class _ChooserDialog extends StatelessWidget {
  const _ChooserDialog({
    required this.onChooseCuti,
    required this.onChooseManual,
    required this.onClose,
  });

  final VoidCallback onChooseCuti;
  final VoidCallback onChooseManual;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;

    return ArsitaDialog(
      title: LeaveStrings.chooserTitle,
      style: ArsitaDialogStyle.plain,
      maxWidth: AppSizes.confirmMaxWidth,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ArsitaButton(
            label: LeaveStrings.chooseCuti,
            variant: ArsitaButtonVariant.primary,
            icon: const FaIcon(FontAwesomeIcons.calendarPlus),
            onPressed: onChooseCuti,
          ),
          const SizedBox(height: AppSpacing.s10),
          ArsitaButton(
            label: LeaveStrings.chooseManual,
            gradient: ext.dialogHeaderGradient,
            icon: const FaIcon(FontAwesomeIcons.clock),
            onPressed: onChooseManual,
          ),
        ],
      ),
      footer: ArsitaButton(
        label: AppStrings.cancel,
        variant: ArsitaButtonVariant.dismissSoft,
        onPressed: onClose,
      ),
    );
  }
}

class _ManualInfoDialog extends StatelessWidget {
  const _ManualInfoDialog({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;

    return ArsitaDialog(
      title: LeaveStrings.manualTitle,
      style: ArsitaDialogStyle.plain,
      body: ArsitaCard(
        backgroundColor: AppColors.white,
        padding: const EdgeInsets.all(AppSpacing.s14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.s14),
              decoration: BoxDecoration(
                gradient: ext.quoteGradient,
                borderRadius: BorderRadius.circular(AppRadii.r18),
                border: Border.all(color: AppColors.quoteBorder),
              ),
              child: const FaIcon(
                FontAwesomeIcons.headset,
                color: AppColors.primary,
                size: AppSizes.buttonIcon,
              ),
            ),
            const SizedBox(height: AppSpacing.s10),
            Text(
              LeaveStrings.manualHeadline,
              textAlign: TextAlign.center,
              style: AppText.bodyStrong.copyWith(color: AppColors.primaryDark),
            ),
            const SizedBox(height: AppSpacing.s8),
            Text.rich(
              TextSpan(
                style: AppText.body.copyWith(color: AppColors.primary),
                children: const [
                  TextSpan(text: LeaveStrings.manualHelpPrefix),
                  TextSpan(
                    text: LeaveStrings.manualHelpAdmin,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: LeaveStrings.manualHelpSuffix),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      footer: ArsitaButton(
        label: AppStrings.close,
        variant: ArsitaButtonVariant.dismiss,
        onPressed: onClose,
      ),
    );
  }
}
