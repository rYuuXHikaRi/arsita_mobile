import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/strings/app_strings.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_card.dart';
import '../../core/widgets/arsita_date_field.dart';
import '../../core/widgets/arsita_dialog.dart';
import '../../core/widgets/arsita_select_field.dart';
import '../../core/widgets/arsita_text_field.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../leave_strings.dart';
import '../view_models/leave_viewmodel.dart';

/// Leave submission form (`Pengajuan Cuti / Izin / Sakit`).
class LeaveFormDialog extends StatefulWidget {
  const LeaveFormDialog({
    super.key,
    required this.viewModel,
    required this.onClose,
  });

  final LeaveViewModel viewModel;
  final VoidCallback onClose;

  @override
  State<LeaveFormDialog> createState() => _LeaveFormDialogState();
}

class _LeaveFormDialogState extends State<LeaveFormDialog> {
  late final TextEditingController _reasonController;

  @override
  void initState() {
    super.initState();
    _reasonController = TextEditingController(text: widget.viewModel.reason);
    widget.viewModel.addListener(_syncController);
  }

  void _syncController() {
    if (_reasonController.text != widget.viewModel.reason) {
      _reasonController.value = TextEditingValue(
        text: widget.viewModel.reason,
        selection: TextSelection.collapsed(
          offset: widget.viewModel.reason.length,
        ),
      );
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_syncController);
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final firstAllowedDate = DateTime(LeaveViewModel.minFilterYear);
    final lastAllowedDate = DateTime(vm.currentWibYear + 2, 12, 31);

    Widget body;
    if (vm.isLoadingTypes && vm.leaveTypes.isEmpty) {
      body = const LoadingView(message: LeaveStrings.loadingTypes);
    } else if (vm.typesError != null && vm.leaveTypes.isEmpty) {
      body = ErrorView(message: vm.typesError!, onRetry: vm.loadTypes);
    } else if (vm.leaveTypes.isEmpty) {
      body = const EmptyView(message: LeaveStrings.noTypesAvailable);
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ArsitaSelectField<String>(
            label: LeaveStrings.typeLabel,
            value: vm.selectedType,
            hint: LeaveStrings.typeHint,
            borderColor: vm.typeError != null
                ? AppColors.destructiveSolid
                : null,
            items: vm.leaveTypes
                .map(
                  (type) =>
                      DropdownMenuItem<String>(value: type, child: Text(type)),
                )
                .toList(),
            onChanged: vm.isSubmitting ? null : vm.setType,
          ),
          if (vm.typeError != null) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(
              vm.typeError!,
              style: AppText.caption.copyWith(
                color: AppColors.destructiveSolid,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s14),
          ArsitaDateField(
            label: LeaveStrings.startDateLabel,
            hint: LeaveStrings.dateHint,
            value: vm.startDate,
            firstDate: firstAllowedDate,
            lastDate: lastAllowedDate,
            enabled: !vm.isSubmitting,
            errorText: vm.startDateError,
            onChanged: vm.setStartDate,
          ),
          const SizedBox(height: AppSpacing.s14),
          ArsitaDateField(
            label: LeaveStrings.endDateLabel,
            hint: LeaveStrings.dateHint,
            value: vm.endDate,
            firstDate: vm.startDate ?? firstAllowedDate,
            lastDate: lastAllowedDate,
            enabled: !vm.isSubmitting,
            errorText: vm.endDateError,
            onChanged: vm.setEndDate,
          ),
          const SizedBox(height: AppSpacing.s14),
          ArsitaTextField(
            label: LeaveStrings.reasonLabel,
            hint: LeaveStrings.reasonHint,
            controller: _reasonController,
            minLines: 3,
            maxLines: 5,
            enabled: !vm.isSubmitting,
            errorText: vm.reasonError,
            onChanged: vm.setReason,
          ),
          if (vm.submitError != null) ...[
            const SizedBox(height: AppSpacing.s14),
            ArsitaCard(
              backgroundColor: AppColors.chipRejectedBg,
              borderColor: AppColors.chipRejectedBorder,
              padding: const EdgeInsets.all(AppSpacing.s12),
              child: Text(
                vm.submitError!,
                style: AppText.label.copyWith(
                  color: AppColors.destructiveSolid,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s14),
          ArsitaButton(
            label: vm.isSubmitting
                ? LeaveStrings.submittingLabel
                : LeaveStrings.submitButton,
            variant: ArsitaButtonVariant.primary,
            isLoading: vm.isSubmitting,
            icon: const FaIcon(FontAwesomeIcons.paperPlane),
            onPressed: vm.isSubmitting ? null : vm.submit,
          ),
          const SizedBox(height: AppSpacing.s10),
          ArsitaButton(
            label: LeaveStrings.viewHistoryButton,
            variant: ArsitaButtonVariant.dismissSoft,
            icon: const FaIcon(FontAwesomeIcons.clockRotateLeft),
            onPressed: vm.isSubmitting ? null : vm.openHistory,
          ),
        ],
      );
    }

    return ArsitaDialog(
      title: LeaveStrings.formTitle,
      style: ArsitaDialogStyle.headered,
      onClose: vm.isSubmitting ? null : widget.onClose,
      body: body,
      footer: ArsitaButton(
        label: AppStrings.close,
        variant: ArsitaButtonVariant.dismissSoft,
        onPressed: vm.isSubmitting ? null : widget.onClose,
      ),
    );
  }
}
