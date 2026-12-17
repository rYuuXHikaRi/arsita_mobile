import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/repositories/profile/profile_repository.dart';
import '../../../domain/models/employee_profile.dart';
import '../../core/strings/app_strings.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_motion.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_date_field.dart';
import '../../core/widgets/arsita_select_field.dart';
import '../../core/widgets/arsita_text_field.dart';
import '../account_strings.dart';
import '../view_models/edit_profile_viewmodel.dart';
import 'account_alert_dialog.dart';
import 'account_dialog_shell.dart';

/// Edit Profil popup with `Data Diri` and `Foto Profil` tabs (`js/account.js:189-355`).
class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({super.key, required this.viewModel});

  final EditProfileViewModel viewModel;

  static Future<void> show(
    BuildContext context, {
    required EditProfileViewModel viewModel,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: AppColors.accountScrim,
      builder: (_) => EditProfileDialog(viewModel: viewModel),
    );
  }

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.viewModel.initialize();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    widget.viewModel.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    final duration = AppMotion.of(context, AppMotion.overlayIn);
    if (duration == Duration.zero) {
      _scrollController.jumpTo(0);
    } else {
      _scrollController.animateTo(
        0,
        duration: duration,
        curve: AppMotion.curve,
      );
    }
  }

  Future<void> _handleFeedback(Future<AccountFeedback?> action) async {
    final feedback = await action;
    if (feedback == null || !mounted) return;
    await AccountAlertDialog.show(
      context,
      kind: feedback.isSuccess
          ? AccountAlertKind.success
          : AccountAlertKind.error,
      title: feedback.title,
      message: feedback.message,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final isDataTab = vm.activeTab == EditProfileTab.data;
        final canClose = !vm.isSaving && !vm.isSavingSip && !vm.isPhotoBusy;

        return PopScope(
          canPop: canClose,
          child: AccountDialogShell(
            title: AccountStrings.editTitle,
            description: AccountStrings.editDialogDescription,
            scrollController: _scrollController,
            onScrollToTop: _scrollToTop,
            onClose: () {
              if (canClose) Navigator.of(context).pop();
            },
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                _TabBar(activeTab: vm.activeTab, onSelect: vm.switchTab),
                const SizedBox(height: AppSpacing.s18),
                if (isDataTab)
                  _DataPanel(
                    vm: vm,
                    onSaveSip: () => _handleFeedback(vm.saveSimrsSip()),
                  )
                else
                  _PhotoPanel(
                    vm: vm,
                    onSavePhoto: () => _handleFeedback(vm.savePhoto()),
                    onDeletePhoto: () => _handleFeedback(vm.deletePhoto()),
                  ),
              ],
            ),
            footer: Row(
              children: [
                Expanded(
                  child: ArsitaButton(
                    label: AccountStrings.back,
                    variant: ArsitaButtonVariant.dismiss,
                    borderRadius: AppRadii.r12,
                    onPressed: canClose
                        ? () => Navigator.of(context).pop()
                        : null,
                  ),
                ),
                if (isDataTab) ...[
                  const SizedBox(width: AppSpacing.s10),
                  Expanded(
                    child: ArsitaButton(
                      label: vm.isSaving
                          ? AccountStrings.savingData
                          : AccountStrings.saveData,
                      variant: ArsitaButtonVariant.primary,
                      borderRadius: AppRadii.r12,
                      isLoading: vm.isSaving,
                      onPressed: vm.isAnyBusy || vm.loadFailed
                          ? null
                          : () => _handleFeedback(vm.saveProfile()),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.activeTab, required this.onSelect});

  final EditProfileTab activeTab;
  final ValueChanged<EditProfileTab> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.softFill,
        borderRadius: BorderRadius.circular(AppRadii.r14),
        border: Border.all(color: AppColors.softBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              label: AccountStrings.tabDataDiri,
              selected: activeTab == EditProfileTab.data,
              onTap: () => onSelect(EditProfileTab.data),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: _TabButton(
              label: AccountStrings.tabFotoProfil,
              selected: activeTab == EditProfileTab.photo,
              onTap: () => onSelect(EditProfileTab.photo),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: selected ? AppColors.white : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.r10),
            side: BorderSide(
              color: selected ? AppColors.softBorder : Colors.transparent,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadii.r10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTouchTarget,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s10,
                  ),
                  child: Text(
                    label,
                    style: AppText.accountActionTitle.copyWith(
                      color: selected
                          ? AppColors.primary
                          : AppColors.chipNeutralText,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({
    required this.message,
    required this.isError,
    required this.isSuccess,
  });

  final String message;
  final bool isError;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = isError
        ? (AppColors.chipRejectedBg, AppColors.destructiveSolid)
        : isSuccess
        ? (AppColors.chipApprovedBg, AppColors.chipApprovedText)
        : (AppColors.softFill, AppColors.chipNeutralText);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.r12),
      ),
      child: Text(message, style: AppText.body.copyWith(color: fg)),
    );
  }
}

class _DataPanel extends StatelessWidget {
  const _DataPanel({required this.vm, required this.onSaveSip});

  final EditProfileViewModel vm;
  final VoidCallback onSaveSip;

  @override
  Widget build(BuildContext context) {
    final disabled = vm.isAnyBusy;
    final options = vm.options;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (vm.noticeMessage != null && vm.noticeMessage!.isNotEmpty) ...[
          _NoticeBanner(
            message: vm.noticeMessage!,
            isError: vm.noticeIsError,
            isSuccess: vm.noticeIsSuccess,
          ),
          const SizedBox(height: AppSpacing.s14),
        ],
        if (vm.loadFailed) ...[
          ArsitaButton(
            label: AccountStrings.reload,
            variant: ArsitaButtonVariant.dismiss,
            borderRadius: AppRadii.r12,
            onPressed: disabled ? null : vm.loadProfile,
          ),
          const SizedBox(height: AppSpacing.s18),
        ],
        _SectionHeading(title: AccountStrings.sectionPersonal),
        const SizedBox(height: AppSpacing.s14),
        ArsitaTextField(
          label: AccountStrings.fieldName,
          controller: vm.nameController,
          maxLength: 200,
          enabled: !disabled,
          errorText: vm.errorFor(ProfileFields.name),
          onChanged: (_) => vm.clearFieldError(ProfileFields.name),
        ),
        const SizedBox(height: AppSpacing.s14),
        ArsitaTextField(
          label: AccountStrings.fieldRealName,
          controller: vm.realNameController,
          maxLength: 150,
          enabled: !disabled,
          errorText: vm.errorFor(ProfileFields.realName),
          onChanged: (_) => vm.clearFieldError(ProfileFields.realName),
        ),
        const SizedBox(height: AppSpacing.s14),
        ArsitaDateField(
          label: AccountStrings.fieldBirthDate,
          value: vm.birthDate,
          firstDate: DateTime(1900),
          lastDate: vm.maxBirthDate,
          enabled: !disabled,
          errorText: vm.errorFor(ProfileFields.birthDate),
          onChanged: vm.setBirthDate,
        ),
        const SizedBox(height: AppSpacing.s14),
        ArsitaSelectField<String?>(
          label: AccountStrings.fieldGender,
          value: vm.gender,
          borderColor: AppColors.fieldBorder,
          fillColor: AppColors.white,
          labelStyle: AppText.label.copyWith(color: AppColors.mutedWarm),
          valueStyle: AppText.bodyLarge.copyWith(color: AppColors.bodyDark),
          items: const [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(AccountStrings.fieldGender),
            ),
            DropdownMenuItem<String?>(
              value: AccountStrings.genderCodeMale,
              child: Text(AccountStrings.genderMale),
            ),
            DropdownMenuItem<String?>(
              value: AccountStrings.genderCodeFemale,
              child: Text(AccountStrings.genderFemale),
            ),
          ],
          onChanged: disabled ? null : vm.setGender,
        ),
        const SizedBox(height: AppSpacing.s14),
        ArsitaTextField(
          label: AccountStrings.fieldEmail,
          controller: vm.emailController,
          keyboardType: TextInputType.emailAddress,
          maxLength: 50,
          enabled: !disabled,
          errorText: vm.errorFor(ProfileFields.email),
          onChanged: (_) => vm.clearFieldError(ProfileFields.email),
        ),
        const SizedBox(height: AppSpacing.s14),
        ArsitaTextField(
          label: AccountStrings.fieldPhone,
          controller: vm.phoneController,
          keyboardType: TextInputType.phone,
          maxLength: 20,
          enabled: !disabled,
          errorText: vm.errorFor(ProfileFields.phone),
          onChanged: (_) => vm.clearFieldError(ProfileFields.phone),
        ),
        const SizedBox(height: AppSpacing.s14),
        ArsitaTextField(
          label: AccountStrings.fieldNik,
          controller: vm.nikController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          maxLength: 16,
          enabled: !disabled,
          errorText: vm.errorFor(ProfileFields.nik),
          onChanged: (_) => vm.clearFieldError(ProfileFields.nik),
        ),
        const SizedBox(height: AppSpacing.s6),
        Text(
          AccountStrings.nikHint,
          style: AppText.caption.copyWith(
            color: AppColors.mutedBrown,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: AppSpacing.s20),
        _SectionHeading(title: AccountStrings.sectionEmployment),
        const SizedBox(height: AppSpacing.s14),
        ArsitaTextField(
          label: AccountStrings.fieldPosition,
          controller: vm.positionController,
          maxLength: 50,
          enabled: !disabled,
          errorText: vm.errorFor(ProfileFields.position),
          onChanged: (_) => vm.clearFieldError(ProfileFields.position),
        ),
        const SizedBox(height: AppSpacing.s14),
        ArsitaTextField(
          label: AccountStrings.fieldNip,
          controller: vm.nipController,
          maxLength: 50,
          enabled: !disabled,
          errorText: vm.errorFor(ProfileFields.nip),
          onChanged: (_) => vm.clearFieldError(ProfileFields.nip),
        ),
        const SizedBox(height: AppSpacing.s14),
        _ChoiceSelect(
          label: AccountStrings.fieldDivision,
          value: vm.divisionId,
          choices: options.divisions,
          fallbackName: vm.loadedProfile?.divisionName,
          enabled: !disabled,
          onChanged: vm.setDivisionId,
        ),
        const SizedBox(height: AppSpacing.s14),
        _StatusSelect(
          label: AccountStrings.fieldEmploymentStatus,
          value: vm.employmentStatus,
          statuses: options.employmentStatuses,
          enabled: !disabled,
          onChanged: vm.setEmploymentStatus,
        ),
        const SizedBox(height: AppSpacing.s14),
        _ChoiceSelect(
          label: AccountStrings.fieldEmployeeType,
          value: vm.employeeTypeId,
          choices: options.employeeTypes,
          fallbackName: vm.loadedProfile?.employeeTypeName,
          enabled:
              !disabled &&
              (options.employeeTypes.isNotEmpty || vm.employeeTypeId != null),
          onChanged: vm.setEmployeeTypeId,
        ),
        if (options.employeeTypes.isEmpty) ...[
          const SizedBox(height: AppSpacing.s6),
          Text(
            AccountStrings.employeeTypeUnavailableHint,
            style: AppText.caption.copyWith(
              color: AppColors.mutedBrown,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
        if (vm.sipRequired) ...[
          const SizedBox(height: AppSpacing.s20),
          _SipSection(vm: vm, onSaveSip: onSaveSip),
        ],
        if (vm.appVersion.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s20),
          Text(
            AccountStrings.appVersion(vm.appVersion),
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: AppColors.mutedText),
          ),
        ],
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        title,
        style: AppText.accountActionTitle.copyWith(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ChoiceSelect extends StatelessWidget {
  const _ChoiceSelect({
    required this.label,
    required this.value,
    required this.choices,
    required this.fallbackName,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final int? value;
  final List<ProfileChoice> choices;
  final String? fallbackName;
  final bool enabled;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final hasValueInChoices =
        value == null || choices.any((choice) => choice.id == value);
    final items = <DropdownMenuItem<int?>>[
      DropdownMenuItem<int?>(
        value: null,
        child: Text(AccountStrings.selectHint(label)),
      ),
      for (final choice in choices)
        DropdownMenuItem<int?>(value: choice.id, child: Text(choice.name)),
      if (!hasValueInChoices)
        DropdownMenuItem<int?>(
          value: value,
          child: Text(
            (fallbackName != null && fallbackName!.isNotEmpty)
                ? fallbackName!
                : '$value',
          ),
        ),
    ];

    return ArsitaSelectField<int?>(
      label: label,
      value: value,
      borderColor: AppColors.fieldBorder,
      fillColor: AppColors.white,
      labelStyle: AppText.label.copyWith(color: AppColors.mutedWarm),
      valueStyle: AppText.bodyLarge.copyWith(color: AppColors.bodyDark),
      items: items,
      onChanged: enabled ? onChanged : null,
    );
  }
}

class _StatusSelect extends StatelessWidget {
  const _StatusSelect({
    required this.label,
    required this.value,
    required this.statuses,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<String> statuses;
  final bool enabled;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final hasValue = value == null || statuses.contains(value);
    final items = <DropdownMenuItem<String?>>[
      DropdownMenuItem<String?>(
        value: null,
        child: Text(AccountStrings.selectHint(label)),
      ),
      for (final status in statuses)
        DropdownMenuItem<String?>(value: status, child: Text(status)),
      if (!hasValue)
        DropdownMenuItem<String?>(value: value, child: Text(value!)),
    ];

    return ArsitaSelectField<String?>(
      label: label,
      value: value,
      borderColor: AppColors.fieldBorder,
      fillColor: AppColors.white,
      labelStyle: AppText.label.copyWith(color: AppColors.mutedWarm),
      valueStyle: AppText.bodyLarge.copyWith(color: AppColors.bodyDark),
      items: items,
      onChanged: enabled ? onChanged : null,
    );
  }
}

class _SipSection extends StatelessWidget {
  const _SipSection({required this.vm, required this.onSaveSip});

  final EditProfileViewModel vm;
  final VoidCallback onSaveSip;

  @override
  Widget build(BuildContext context) {
    final disabled = vm.isAnyBusy;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.r18),
        border: Border.all(color: AppColors.accountDialogBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SectionHeading(title: AccountStrings.sectionSip),
          const SizedBox(height: AppSpacing.s6),
          Text(
            vm.isDoctorSip
                ? AccountStrings.sipDoctorDescription
                : AccountStrings.sipDescription,
            style: AppText.body.copyWith(color: AppColors.mutedBrown),
          ),
          if (vm.sipNoticeMessage != null &&
              vm.sipNoticeMessage!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s12),
            _NoticeBanner(
              message: vm.sipNoticeMessage!,
              isError: false,
              isSuccess: false,
            ),
          ],
          const SizedBox(height: AppSpacing.s14),
          ArsitaTextField(
            label: AccountStrings.fieldSipNumber,
            controller: vm.sipNumberController,
            maxLength: vm.isDoctorSip ? 60 : 100,
            enabled: !disabled,
            errorText: vm.errorFor(ProfileFields.sipNumber),
            onChanged: (_) => vm.clearFieldError(ProfileFields.sipNumber),
          ),
          const SizedBox(height: AppSpacing.s14),
          ArsitaDateField(
            label: AccountStrings.fieldSipValidUntil,
            value: vm.sipValidUntil,
            firstDate: DateTime(1900),
            lastDate: DateTime(2100, 12, 31),
            enabled: !disabled,
            errorText: vm.errorFor(ProfileFields.sipValidUntil),
            onChanged: vm.setSipValidUntil,
          ),
          if (vm.isDoctorSip) ...[
            const SizedBox(height: AppSpacing.s14),
            ArsitaButton(
              label: vm.isSavingSip
                  ? AccountStrings.savingSipNumber
                  : AccountStrings.saveSipNumber,
              variant: ArsitaButtonVariant.dismiss,
              borderRadius: AppRadii.r12,
              isLoading: vm.isSavingSip,
              onPressed: disabled ? null : onSaveSip,
            ),
            const SizedBox(height: AppSpacing.s10),
            ArsitaButton(
              label: AccountStrings.reloadProfile,
              variant: ArsitaButtonVariant.dismissSoft,
              borderRadius: AppRadii.r12,
              onPressed: disabled ? null : vm.loadProfile,
            ),
          ],
        ],
      ),
    );
  }
}

class _PhotoPanel extends StatelessWidget {
  const _PhotoPanel({
    required this.vm,
    required this.onSavePhoto,
    required this.onDeletePhoto,
  });

  final EditProfileViewModel vm;
  final VoidCallback onSavePhoto;
  final VoidCallback onDeletePhoto;

  @override
  Widget build(BuildContext context) {
    final disabled = vm.isAnyBusy;
    final bytes = vm.displayPhotoBytes;
    final avatarSize = AppSizes.avatar * 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.s14),
          decoration: BoxDecoration(
            color: AppColors.surfaceWarm,
            borderRadius: BorderRadius.circular(AppRadii.r18),
            border: Border.all(color: AppColors.softBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: avatarSize,
                    height: avatarSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.softFill,
                      border: Border.all(
                        color: AppColors.primary,
                        width: AppSpacing.s2 + 1,
                      ),
                    ),
                    child: ClipOval(
                      child: bytes != null
                          ? Image.memory(
                              bytes,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Center(
                                child: Icon(
                                  vm.isFemaleAvatar
                                      ? Icons.face_3
                                      : Icons.face_6,
                                  size: AppSizes.avatar,
                                  color: AppColors.primary,
                                ),
                              ),
                            )
                          : Center(
                              child: Icon(
                                vm.isFemaleAvatar ? Icons.face_3 : Icons.face_6,
                                size: AppSizes.avatar,
                                color: AppColors.primary,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AccountStrings.tabFotoProfil,
                          style: AppText.accountActionTitle.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          AccountStrings.photoHelp,
                          style: AppText.body.copyWith(
                            color: AppColors.mutedWarm,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s14),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  ArsitaButton(
                    label: AccountStrings.photoPick,
                    variant: ArsitaButtonVariant.dismiss,
                    fullWidth: false,
                    borderRadius: AppRadii.r12,
                    onPressed: disabled ? null : vm.pickPhoto,
                  ),
                  if (vm.hasPhotoDraft) ...[
                    ArsitaButton(
                      label: AccountStrings.photoSave,
                      variant: ArsitaButtonVariant.primary,
                      fullWidth: false,
                      borderRadius: AppRadii.r12,
                      isLoading: vm.isPhotoBusy,
                      onPressed: disabled ? null : onSavePhoto,
                    ),
                    ArsitaButton(
                      label: AppStrings.cancel,
                      variant: ArsitaButtonVariant.dismissSoft,
                      fullWidth: false,
                      borderRadius: AppRadii.r12,
                      onPressed: disabled ? null : vm.discardPhotoDraft,
                    ),
                  ],
                  if (vm.hasCustomPhoto)
                    ArsitaButton(
                      label: AccountStrings.photoRemove,
                      variant: ArsitaButtonVariant.dismissSoft,
                      flatColor: AppColors.white,
                      foregroundColor: AppColors.destructiveSolid,
                      fullWidth: false,
                      borderRadius: AppRadii.r12,
                      onPressed: disabled ? null : onDeletePhoto,
                    ),
                ],
              ),
            ],
          ),
        ),
        if (vm.photoNoticeMessage != null &&
            vm.photoNoticeMessage!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s14),
          _NoticeBanner(
            message: vm.photoNoticeMessage!,
            isError: vm.photoNoticeIsError,
            isSuccess: vm.photoNoticeIsSuccess,
          ),
        ],
      ],
    );
  }
}
