import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../domain/models/leave.dart';
import '../../core/strings/app_strings.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_card.dart';
import '../../core/widgets/arsita_confirm_dialog.dart';
import '../../core/widgets/arsita_dialog.dart';
import '../../core/widgets/labeled_value_row.dart';
import '../leave_strings.dart';
import '../view_models/leave_viewmodel.dart';
import 'leave_badges.dart';

/// Detail dialog for a single leave request with conditional cancellation.
class LeaveDetailDialog extends StatelessWidget {
  const LeaveDetailDialog({
    super.key,
    required this.viewModel,
    required this.request,
  });

  final LeaveViewModel viewModel;
  final LeaveRequest request;

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await ArsitaConfirmDialog.show(
      context,
      title: LeaveStrings.cancelConfirmTitle,
      message: LeaveStrings.cancelConfirmMessage,
      confirmLabel: LeaveStrings.cancelConfirmAction,
      cancelLabel: AppStrings.cancel,
      icon: Icons.warning_amber_rounded,
      destructive: true,
    );
    if (confirmed) {
      await viewModel.cancelSelected();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final hasRejectionReason =
        request.status == LeaveStatus.ditolak &&
        request.rejectionReason != null &&
        request.rejectionReason!.trim().isNotEmpty;

    return ArsitaDialog(
      title: LeaveStrings.detailTitle,
      style: ArsitaDialogStyle.headered,
      onClose: vm.isCancelling ? null : vm.backToHistory,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          LabeledValueRow(
            label: LeaveStrings.colType,
            showTopDivider: false,
            valueWidget: LeaveTypeTag(type: request.type),
          ),
          LabeledValueRow(
            label: LeaveStrings.detailDateLabel,
            value: LeaveStrings.dateRange(
              LeaveStrings.formatShortDate(request.startDate),
              LeaveStrings.formatShortDate(request.endDate),
            ),
          ),
          LabeledValueRow(
            label: LeaveStrings.colStatus,
            valueWidget: buildLeaveStatusBadge(request),
          ),
          LabeledValueRow(
            label: LeaveStrings.detailReasonLabel,
            value: request.reason,
          ),
          if (hasRejectionReason) ...[
            const SizedBox(height: AppSpacing.s12),
            ArsitaCard(
              backgroundColor: AppColors.chipRejectedBg,
              borderColor: AppColors.chipRejectedBorder,
              padding: const EdgeInsets.all(AppSpacing.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    LeaveStrings.rejectionReasonLabel,
                    style: AppText.label.copyWith(
                      color: AppColors.destructiveSolid,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    request.rejectionReason!,
                    style: AppText.body.copyWith(color: AppColors.bodyDark),
                  ),
                ],
              ),
            ),
          ],
          if (vm.cancelError != null) ...[
            const SizedBox(height: AppSpacing.s12),
            ArsitaCard(
              backgroundColor: AppColors.chipRejectedBg,
              borderColor: AppColors.chipRejectedBorder,
              padding: const EdgeInsets.all(AppSpacing.s12),
              child: Text(
                vm.cancelError!,
                style: AppText.label.copyWith(
                  color: AppColors.destructiveSolid,
                ),
              ),
            ),
          ],
        ],
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (request.canCancel) ...[
            ArsitaButton(
              label: LeaveStrings.cancelRequestButton,
              variant: ArsitaButtonVariant.destructive,
              isLoading: vm.isCancelling,
              icon: const FaIcon(FontAwesomeIcons.ban),
              onPressed: vm.isCancelling ? null : () => _confirmCancel(context),
            ),
            const SizedBox(height: AppSpacing.s10),
          ],
          ArsitaButton(
            label: AppStrings.close,
            variant: ArsitaButtonVariant.dismissSoft,
            onPressed: vm.isCancelling ? null : vm.backToHistory,
          ),
        ],
      ),
    );
  }
}
