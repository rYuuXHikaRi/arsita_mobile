import 'package:flutter/material.dart';

import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_card.dart';
import '../location_gate_strings.dart';
import '../view_models/location_gate_viewmodel.dart';

/// Full-screen warning shown when mocked location or Android 5.x mock switch is detected.
class LocationBlockedScreen extends StatelessWidget {
  const LocationBlockedScreen({super.key, required this.viewModel});

  final LocationGateViewModel viewModel;

  static const double _cardMaxWidth = 400;
  static const double _iconCircleSize = 72;
  static const double _iconSize = 40;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([
              viewModel.integrity,
              viewModel.recheck,
            ]),
            builder: (context, _) {
              final integrity = viewModel.integrity;
              final isBusy =
                  integrity.isRechecking || viewModel.recheck.running;
              final detail = integrity.blockDetail;

              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.s20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _cardMaxWidth),
                    child: ArsitaCard(
                      padding: const EdgeInsets.all(AppSpacing.s24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: _iconCircleSize,
                            height: _iconCircleSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.errorContainer,
                            ),
                            child: Icon(
                              Icons.gpp_bad_outlined,
                              size: _iconSize,
                              color: colors.error,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Text(
                            LocationGateStrings.blockedTitle,
                            style: AppText.titleLarge.copyWith(
                              color: colors.error,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          Text(
                            LocationGateStrings.blockedBody,
                            style: AppText.bodyLarge.copyWith(
                              color: AppColors.bodyInk,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (integrity.needsAndroid5MockSwitchHint) ...[
                            const SizedBox(height: AppSpacing.s12),
                            Text(
                              LocationGateStrings.blockedAndroid5Hint,
                              style: AppText.body.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDark,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          if (detail != null) ...[
                            const SizedBox(height: AppSpacing.s16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.s12),
                              decoration: BoxDecoration(
                                color: colors.errorContainer,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.r12,
                                ),
                              ),
                              child: Text(
                                detail,
                                style: AppText.body.copyWith(
                                  color: colors.onErrorContainer,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSizes.accountActionIcon),
                          ArsitaButton(
                            label: isBusy
                                ? LocationGateStrings.recheckingButton
                                : LocationGateStrings.recheckButton,
                            icon: const Icon(Icons.refresh),
                            isLoading: isBusy,
                            variant: ArsitaButtonVariant.destructive,
                            onPressed: isBusy
                                ? null
                                : viewModel.recheck.execute,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
