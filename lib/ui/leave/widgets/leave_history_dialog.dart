import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../domain/models/leave.dart';
import '../../core/strings/app_strings.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_card.dart';
import '../../core/widgets/arsita_dialog.dart';
import '../../core/widgets/arsita_select_field.dart';
import '../../core/widgets/async_state_body.dart';
import '../../core/widgets/labeled_value_row.dart';
import '../leave_strings.dart';
import '../view_models/leave_viewmodel.dart';
import 'leave_badges.dart';

/// Leave request history view with year filter and stacked cards.
class LeaveHistoryDialog extends StatelessWidget {
  const LeaveHistoryDialog({
    super.key,
    required this.viewModel,
    required this.onClose,
  });

  final LeaveViewModel viewModel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final items = vm.filteredRequests;
    final emptyMessage = vm.allRequests.isEmpty
        ? LeaveStrings.emptyAll
        : LeaveStrings.emptyForYear(vm.selectedYear);

    return ArsitaDialog(
      title: LeaveStrings.historyTitle,
      style: ArsitaDialogStyle.headered,
      onClose: onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ArsitaCard(
            backgroundColor: AppColors.surfaceWarm,
            padding: const EdgeInsets.all(AppSpacing.s14),
            child: ArsitaSelectField<int>(
              label: LeaveStrings.filterYearLabel,
              value: vm.selectedYear,
              fillColor: AppColors.white,
              items: vm.yearOptions
                  .map(
                    (year) => DropdownMenuItem<int>(
                      value: year,
                      child: Text('$year'),
                    ),
                  )
                  .toList(),
              onChanged: vm.setYear,
            ),
          ),
          const SizedBox(height: AppSpacing.s14),
          AsyncStateBody(
            isLoading: vm.isLoadingHistory,
            loadingMessage: LeaveStrings.loadingHistory,
            errorMessage: vm.historyError,
            onRetry: vm.loadHistory,
            isEmpty: items.isEmpty,
            emptyMessage: emptyMessage,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.s12),
                  _HistoryRequestCard(
                    request: items[i],
                    onOpenDetail: () => vm.openDetail(items[i]),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s14),
          ArsitaButton(
            label: LeaveStrings.backToFormButton,
            variant: ArsitaButtonVariant.dismissSoft,
            icon: const FaIcon(FontAwesomeIcons.arrowLeft),
            onPressed: vm.backToForm,
          ),
        ],
      ),
      footer: ArsitaButton(
        label: AppStrings.close,
        variant: ArsitaButtonVariant.dismissSoft,
        onPressed: onClose,
      ),
    );
  }
}

class _HistoryRequestCard extends StatelessWidget {
  const _HistoryRequestCard({
    required this.request,
    required this.onOpenDetail,
  });

  final LeaveRequest request;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    return ArsitaCard(
      backgroundColor: AppColors.white,
      radius: AppRadii.r14,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          LabeledValueRow(
            label: LeaveStrings.colType,
            showTopDivider: false,
            valueWidget: LeaveTypeTag(type: request.type),
          ),
          LabeledValueRow(
            label: LeaveStrings.colStart,
            value: LeaveStrings.formatShortDate(request.startDate),
          ),
          LabeledValueRow(
            label: LeaveStrings.colEnd,
            value: LeaveStrings.formatShortDate(request.endDate),
          ),
          LabeledValueRow(
            label: LeaveStrings.colStatus,
            valueWidget: buildLeaveStatusBadge(request),
          ),
          LabeledValueRow(
            label: LeaveStrings.colAction,
            valueWidget: ArsitaButton(
              label: LeaveStrings.detailButton,
              variant: ArsitaButtonVariant.dismissSoft,
              fullWidth: false,
              icon: const FaIcon(FontAwesomeIcons.eye),
              onPressed: onOpenDetail,
            ),
          ),
        ],
      ),
    );
  }
}
