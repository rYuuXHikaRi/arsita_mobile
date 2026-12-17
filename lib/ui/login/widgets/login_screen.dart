import 'package:flutter/material.dart';

import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/themes/app_theme.dart';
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
          // TODO(kit-request CR-T5-1): switch to AppColors.loginScrim.
          ColoredBox(color: AppColors.scrim.withValues(alpha: 0.35)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s14,
                  vertical: AppSpacing.s16,
                ),
                // TODO(kit-request CR-T5-1): switch to AppSizes.loginCardMaxWidth.
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 366),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // TODO(kit-request CR-T5-1): switch to AppSizes.loginLogo.
                      Image.asset(
                        'assets/images/logo-arsita.png',
                        width: 100,
                        height: 100,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.local_hospital_outlined,
                          size: AppSizes.stateIcon,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Container(
                        // TODO(kit-request CR-T5-1): switch to AppSpacing.s22, AppColors.loginCardBg/Border, AppRadii.r30.
                        padding: const EdgeInsets.all(AppSpacing.s20),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(AppRadii.r24),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.6),
                          ),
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
                                    // TODO(kit-request CR-T5-1): switch to AppText.loginBadge.
                                    style: AppText.titleLarge.copyWith(
                                      color: AppColors.white,
                                      letterSpacing: 2.5,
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
                                  // TODO(kit-request CR-T5-1): switch to AppText.loginPrompt.
                                  style: AppText.greeting.copyWith(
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
                                  // TODO(kit-request CR-T5-1): switch to AppSizes.loginLoader.
                                  ConstrainedBox(
                                    constraints: const BoxConstraints.tightFor(
                                      width: 30,
                                      height: 30,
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
