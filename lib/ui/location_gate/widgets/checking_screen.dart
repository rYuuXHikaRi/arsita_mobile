import 'package:flutter/material.dart';

import '../../core/themes/app_colors.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_card.dart';
import '../../core/widgets/loading_view.dart';
import '../location_gate_strings.dart';
import '../view_models/location_gate_viewmodel.dart';

/// Startup gate screen shown while verifying device location integrity.
class CheckingScreen extends StatefulWidget {
  const CheckingScreen({super.key, required this.viewModel});

  final LocationGateViewModel viewModel;

  @override
  State<CheckingScreen> createState() => _CheckingScreenState();
}

class _CheckingScreenState extends State<CheckingScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.startLaunchCheck.execute();
  }

  static const double _cardMaxWidth = 400;
  static const double _iconCircleSize = 64;
  static const double _iconSize = 34;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([
              widget.viewModel,
              widget.viewModel.startLaunchCheck,
              widget.viewModel.confirmPermissionExplanation,
            ]),
            builder: (context, _) {
              if (widget.viewModel.needsPermissionExplanation) {
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.s20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _cardMaxWidth,
                      ),
                      child: ArsitaCard(
                        padding: const EdgeInsets.all(AppSpacing.s24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: _iconCircleSize,
                              height: _iconCircleSize,
                              decoration: const BoxDecoration(
                                color: AppColors.softFill,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.location_on_outlined,
                                size: _iconSize,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            Text(
                              LocationGateStrings.permissionTitle,
                              style: AppText.titleLarge.copyWith(
                                color: AppColors.primaryDark,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            Text(
                              LocationGateStrings.permissionBody,
                              style: AppText.body.copyWith(
                                color: AppColors.bodyInkAlt,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSizes.accountActionIcon),
                            ArsitaButton(
                              label: LocationGateStrings.permissionContinue,
                              onPressed: widget
                                  .viewModel
                                  .confirmPermissionExplanation
                                  .execute,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }

              return const LoadingView(
                message: LocationGateStrings.checkingDevice,
              );
            },
          ),
        ),
      ),
    );
  }
}
