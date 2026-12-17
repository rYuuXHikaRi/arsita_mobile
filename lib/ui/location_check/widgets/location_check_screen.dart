import 'package:flutter/material.dart';

import '../../../domain/models/device_signals.dart';
import '../../../domain/models/location_fix.dart';
import '../../../domain/models/location_verdict.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_card.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../location_check_strings.dart';
import '../view_models/location_check_viewmodel.dart';

/// Diagnostic screen (debug/demo builds only) to test location integrity on devices.
class LocationCheckScreen extends StatefulWidget {
  const LocationCheckScreen({super.key, required this.viewModel});

  final LocationCheckViewModel viewModel;

  @override
  State<LocationCheckScreen> createState() => _LocationCheckScreenState();
}

class _LocationCheckScreenState extends State<LocationCheckScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.checkLocation.execute(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(LocationCheckStrings.appBarTitle)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            widget.viewModel,
            widget.viewModel.checkLocation,
          ]),
          builder: (context, _) {
            final command = widget.viewModel.checkLocation;
            if (command.running) {
              return const LoadingView(
                message: LocationCheckStrings.loadingChecking,
              );
            }

            if (command.error) {
              return ErrorView(
                message: LocationCheckStrings.checkFailed,
                onRetry: () => widget.viewModel.checkLocation.execute(true),
              );
            }

            final verdict = widget.viewModel.verdict;
            if (verdict == null) {
              return const LoadingView(
                message: LocationCheckStrings.loadingPreparing,
              );
            }

            return _VerdictBody(verdict: verdict, viewModel: widget.viewModel);
          },
        ),
      ),
    );
  }
}

class _VerdictBody extends StatelessWidget {
  const _VerdictBody({required this.verdict, required this.viewModel});

  final LocationVerdict verdict;
  final LocationCheckViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final fix = verdict.fix;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      children: [
        _VerdictCard(verdict: verdict, viewModel: viewModel),
        if (fix != null) ...[
          const SizedBox(height: AppSpacing.s12),
          _LocationFixCard(fix: fix),
        ],
        const SizedBox(height: AppSpacing.s12),
        _DeviceSignalsCard(signals: verdict.signals),
        const SizedBox(height: AppSpacing.s16),
        ArsitaButton(
          label: LocationCheckStrings.recheckButton,
          icon: const Icon(Icons.refresh),
          onPressed: () => viewModel.checkLocation.execute(true),
        ),
      ],
    );
  }
}

class _VerdictCard extends StatelessWidget {
  const _VerdictCard({required this.verdict, required this.viewModel});

  final LocationVerdict verdict;
  final LocationCheckViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    switch (verdict) {
      case LocationVerdictOk(:final message):
        return ArsitaCard(
          backgroundColor: AppColors.masukTileBg,
          borderColor: AppColors.successEnd,
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.successStart,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      LocationCheckStrings.verdictAcceptedTitle,
                      style: AppText.label.copyWith(
                        color: AppColors.successStart,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                message,
                style: AppText.body.copyWith(color: AppColors.bodyInk),
              ),
            ],
          ),
        );
      case LocationVerdictRejected(
        :final reason,
        :final message,
        :final guidance,
      ):
        return ArsitaCard(
          backgroundColor: colors.errorContainer,
          borderColor: colors.error,
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.gpp_bad_outlined, color: colors.onErrorContainer),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      LocationCheckStrings.verdictRejectedTitle,
                      style: AppText.label.copyWith(
                        color: colors.onErrorContainer,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                message,
                style: AppText.body.copyWith(
                  color: colors.onErrorContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.s6),
              Text(
                guidance,
                style: AppText.body.copyWith(color: colors.onErrorContainer),
              ),
              const SizedBox(height: AppSpacing.s12),
              _buildActionButton(reason),
            ],
          ),
        );
    }
  }

  Widget _buildActionButton(LocationRejectionReason reason) {
    switch (reason) {
      case LocationRejectionReason.serviceDisabled:
        return ArsitaButton(
          label: LocationCheckStrings.openLocationSettings,
          variant: ArsitaButtonVariant.dismissSoft,
          icon: const Icon(Icons.location_on_outlined),
          onPressed: viewModel.openLocationSettings.execute,
          fullWidth: false,
        );
      case LocationRejectionReason.permissionDeniedForever:
      case LocationRejectionReason.approximateOnly:
        return ArsitaButton(
          label: LocationCheckStrings.openAppSettings,
          variant: ArsitaButtonVariant.dismissSoft,
          icon: const Icon(Icons.settings_outlined),
          onPressed: viewModel.openAppSettings.execute,
          fullWidth: false,
        );
      case LocationRejectionReason.mockedFix:
      case LocationRejectionReason.mockLocationSwitchOn:
      case LocationRejectionReason.permissionDenied:
      case LocationRejectionReason.staleFix:
      case LocationRejectionReason.timeout:
      case LocationRejectionReason.unavailable:
        return const SizedBox.shrink();
    }
  }
}

class _LocationFixCard extends StatelessWidget {
  const _LocationFixCard({required this.fix});

  final LocationFix fix;

  @override
  Widget build(BuildContext context) {
    final localTime = fix.timestamp.toLocal();
    final hh = localTime.hour.toString().padLeft(2, '0');
    final mm = localTime.minute.toString().padLeft(2, '0');
    final ss = localTime.second.toString().padLeft(2, '0');
    final formattedTime = '$hh:$mm:$ss';

    return ArsitaCard(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LocationCheckStrings.fixCardTitle,
            style: AppText.label.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          _DetailRow(
            label: LocationCheckStrings.coordinatesLabel,
            value: LocationCheckStrings.coordinatesValue(
              fix.latitude,
              fix.longitude,
            ),
          ),
          _DetailRow(
            label: LocationCheckStrings.accuracyLabel,
            value: LocationCheckStrings.accuracyMeters(fix.accuracyMeters),
          ),
          _DetailRow(
            label: LocationCheckStrings.samplesLabel,
            value: '${fix.sampleCount}',
          ),
          _DetailRow(
            label: LocationCheckStrings.isMockedLabel,
            value: fix.isMocked
                ? LocationCheckStrings.yes
                : LocationCheckStrings.no,
          ),
          _DetailRow(
            label: LocationCheckStrings.fixTimeLabel,
            value: formattedTime,
          ),
        ],
      ),
    );
  }
}

class _DeviceSignalsCard extends StatelessWidget {
  const _DeviceSignalsCard({required this.signals});

  final DeviceSignals signals;

  String _formatBool(bool? value) {
    if (value == null) return LocationCheckStrings.unknown;
    return value ? LocationCheckStrings.active : LocationCheckStrings.inactive;
  }

  @override
  Widget build(BuildContext context) {
    return ArsitaCard(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LocationCheckStrings.signalsCardTitle,
            style: AppText.label.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          _DetailRow(
            label: LocationCheckStrings.developerOptionsLabel,
            value: _formatBool(signals.developerOptions),
          ),
          _DetailRow(
            label: LocationCheckStrings.adbLabel,
            value: _formatBool(signals.adbEnabled),
          ),
          _DetailRow(
            label: LocationCheckStrings.mockSwitchLabel,
            value: _formatBool(signals.mockLocationSwitch),
          ),
          _DetailRow(
            label: LocationCheckStrings.sdkVersionLabel,
            value: signals.sdkInt != null
                ? LocationCheckStrings.androidApi(signals.sdkInt!)
                : LocationCheckStrings.unknown,
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: AppText.body.copyWith(color: AppColors.bodyInkAlt),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Text(
            value,
            style: AppText.body.copyWith(
              color: AppColors.bodyInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
