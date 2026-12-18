import 'package:flutter/material.dart';

import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/themes/app_theme.dart';
import '../../../data/services/api/api_exception.dart';
import '../../core/strings/error_messages.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_card.dart';
import '../../core/widgets/arsita_toast.dart';
import '../../core/widgets/pin_keypad.dart';
import '../login_strings.dart';
import '../view_models/login_viewmodel.dart';

/// 6-digit PIN sign-in screen matching `../Web/client_web/index.html`.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.viewModel});

  final LoginViewModel viewModel;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _toastShownForSuccess = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onVmChanged);
  }

  void _onVmChanged() {
    if (widget.viewModel.loginSuccess && !_toastShownForSuccess && mounted) {
      _toastShownForSuccess = true;
      showArsitaToast(
        context,
        message: LoginStrings.loginSuccessToast,
        kind: ArsitaToastKind.success,
      );
    } else if (!widget.viewModel.loginSuccess) {
      _toastShownForSuccess = false;
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onVmChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/bg-arsita.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: AppColors.softFill),
          ),
          const ColoredBox(color: AppColors.loginScrim),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s14,
                  vertical: AppSpacing.s16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.loginCardMaxWidth,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/logo-arsita.png',
                        width: AppSizes.loginLogo,
                        height: AppSizes.loginLogo,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.local_hospital_outlined,
                          size: AppSizes.stateIcon,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.s22),
                        decoration: BoxDecoration(
                          color: AppColors.loginCardBg,
                          borderRadius: BorderRadius.circular(AppRadii.r30),
                          border: Border.all(color: AppColors.loginCardBorder),
                          boxShadow: ext.dialogShadow,
                        ),
                        child: ListenableBuilder(
                          listenable: widget.viewModel,
                          builder: (context, _) {
                            final vm = widget.viewModel;
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s20,
                                    vertical: AppSpacing.s4,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: AppColors.loginBadgeGradient,
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.pill,
                                    ),
                                  ),
                                  child: Text(
                                    LoginStrings.appBadge,
                                    style: AppText.loginBadge.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s6),
                                Text(
                                  LoginStrings.subtitle,
                                  textAlign: TextAlign.center,
                                  style: AppText.bodyLarge.copyWith(
                                    color: AppColors.loginSubtitle,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s10),
                                Text(
                                  LoginStrings.prompt,
                                  style: AppText.loginPrompt.copyWith(
                                    color: AppColors.loginPrompt,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s10),
                                PinDots(
                                  length: LoginViewModel.pinLength,
                                  filled: vm.pin.length,
                                ),
                                if (vm.isSubmitting) ...[
                                  const SizedBox(height: AppSpacing.s12),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints.tightFor(
                                      width: AppSizes.loginLoader,
                                      height: AppSizes.loginLoader,
                                    ),
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 4,
                                      color: AppColors.loginLoader,
                                      backgroundColor: AppColors.spinnerTrack,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.s6),
                                  Text(
                                    LoginStrings.processing,
                                    style: AppText.bodyLarge.copyWith(
                                      color: AppColors.loginLoader,
                                    ),
                                  ),
                                ],
                                if (vm.serverState ==
                                        ServerCheckState.unreachable ||
                                    vm.serverState ==
                                        ServerCheckState.readOnly) ...[
                                  const SizedBox(height: AppSpacing.s12),
                                  _ServerNotice(
                                    isReadOnly:
                                        vm.serverState ==
                                        ServerCheckState.readOnly,
                                    onRecheck: vm.checkServer,
                                  ),
                                ],
                                if (vm.errorMessage != null) ...[
                                  const SizedBox(height: AppSpacing.s12),
                                  _LoginErrorCard(
                                    title:
                                        vm.errorTitle ??
                                        LoginStrings.errorTitleDefault,
                                    message: vm.errorMessage!,
                                    boundDeviceId: vm.boundDeviceId,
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
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginErrorCard extends StatelessWidget {
  const _LoginErrorCard({
    required this.title,
    required this.message,
    this.boundDeviceId,
  });

  final String title;
  final String message;
  final String? boundDeviceId;

  @override
  Widget build(BuildContext context) {
    return ArsitaCard(
      backgroundColor: Theme.of(context).colorScheme.errorContainer,
      borderColor: AppColors.destructiveStart,
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.label.copyWith(
              color: AppColors.destructiveStart,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppText.statusLabel.copyWith(
              color: AppColors.bodyDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (boundDeviceId != null && boundDeviceId!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s6),
            SelectableText(
              LoginStrings.boundDeviceId(boundDeviceId!),
              textAlign: TextAlign.center,
              style: AppText.statusLabel.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The server checker's notice: server unreachable, or reachable but read-only.
class _ServerNotice extends StatelessWidget {
  const _ServerNotice({required this.isReadOnly, required this.onRecheck});

  final bool isReadOnly;
  final VoidCallback onRecheck;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LoginErrorCard(
          title: isReadOnly
              ? LoginStrings.serverReadOnlyTitle
              : LoginStrings.serverUnreachableTitle,
          message: isReadOnly
              ? ErrorMessages.forCode(ApiErrorCode.readOnly)
              : LoginStrings.serverUnreachableMessage,
        ),
        const SizedBox(height: AppSpacing.s8),
        ArsitaButton(
          label: LoginStrings.serverRecheck,
          variant: ArsitaButtonVariant.dismissSoft,
          onPressed: onRecheck,
        ),
      ],
    );
  }
}
