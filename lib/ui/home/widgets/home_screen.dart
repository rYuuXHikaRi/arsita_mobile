import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/app_foreground_notifier.dart';
import '../../../config/dependencies.dart';
import '../../../data/repositories/profile/profile_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../routing/routes.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/themes/app_theme.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_card.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/info_tile.dart';
import '../../core/widgets/loading_view.dart';
import '../../scan/scan_outcome_inbox.dart';
import '../../scan/view_models/scan_viewmodel.dart';
import '../../shell/arsita_shell.dart';
import '../daily_quotes.dart';
import '../home_strings.dart';
import '../view_models/home_viewmodel.dart';

/// Main attendance home screen (`Beranda`) inside [ArsitaShell].
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.viewModel, this.outcomeInbox});

  final HomeViewModel viewModel;

  /// Where the scan screen leaves its result. Null in tests without a scan.
  final ScanOutcomeInbox? outcomeInbox;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AppForegroundNotifier _foregroundNotifier;
  bool _wasInForeground = true;
  ScanScreenOutcome? _handledOutcome;

  @override
  void initState() {
    super.initState();
    widget.outcomeInbox?.listener = _onScanOutcome;
    _foregroundNotifier = context.read<AppForegroundNotifier>();
    _wasInForeground = _foregroundNotifier.value;
    _foregroundNotifier.addListener(_onForegroundChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(widget.viewModel.load());
      }
    });
  }

  void _onForegroundChanged() {
    final inForeground = _foregroundNotifier.value;
    if (inForeground && !_wasInForeground && mounted) {
      unawaited(widget.viewModel.load(preserveStatusBanner: true));
    }
    _wasInForeground = inForeground;
  }

  Future<void> _openScanner() async {
    // The result comes back through the inbox, not through the `push` future,
    // which go_router leaves unfinished when it rebuilds the route list.
    final outcome = await context.push<ScanScreenOutcome>(Routes.scan);
    if (outcome != null) _onScanOutcome(outcome);
  }

  void _onScanOutcome(ScanScreenOutcome outcome) {
    if (_handledOutcome == outcome) return;
    _handledOutcome = outcome;
    if (mounted) unawaited(widget.viewModel.handleScanOutcome(outcome));
  }

  @override
  void dispose() {
    final inbox = widget.outcomeInbox;
    if (inbox != null && inbox.listener == _onScanOutcome) {
      inbox.listener = null;
    }
    _foregroundNotifier.removeListener(_onForegroundChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDemo = context.select<AppConfig, bool>(
      (config) => config.useFakeRepositories,
    );
    final profile = context.watch<ProfileRepository>().profile;
    final session = context.watch<SessionRepository>();
    final showLocationCheck = kDebugMode || isDemo;

    return ArsitaShell(
      userName: profile?.name ?? HomeStrings.shellFallbackUser,
      child: ColoredBox(
        color: AppColors.pageBackground,
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) {
            final vm = widget.viewModel;
            if (vm.isLoading && vm.todayStatus == null) {
              return const LoadingView(message: HomeStrings.loadingAttendance);
            }

            if (vm.errorMessage != null && vm.todayStatus == null) {
              return ErrorView(
                message: vm.errorMessage!,
                onRetry: () => vm.load(),
              );
            }

            final isComplete = vm.scanButtonMode == HomeScanButtonMode.complete;

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => vm.load(preserveStatusBanner: true),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppSizes.dialogMaxWidth,
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s20,
                              vertical: AppSpacing.s16,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(AppRadii.r8),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (session.isExpiringSoon) ...[
                                  const _NoticeBanner(
                                    icon: Icons.access_time,
                                    text: HomeStrings.sessionExpiringBanner,
                                    isWarning: true,
                                  ),
                                  const SizedBox(height: AppSpacing.s12),
                                ],
                                if (vm.isOffline) ...[
                                  const _NoticeBanner(
                                    icon: Icons.wifi_off_outlined,
                                    text: HomeStrings.offlineNoticeBanner,
                                    isWarning: false,
                                  ),
                                  const SizedBox(height: AppSpacing.s12),
                                ],
                                if (vm.isCheckOutForgotten) ...[
                                  const _NoticeBanner(
                                    icon: Icons.warning_amber_rounded,
                                    text: HomeStrings.forgottenCheckOut,
                                    isWarning: true,
                                    isProminent: true,
                                  ),
                                  const SizedBox(height: AppSpacing.s4),
                                ],
                                _HomeScanButton(
                                  mode: vm.scanButtonMode,
                                  cooldownSeconds: vm.cooldownSeconds,
                                  onPressed: _openScanner,
                                ),
                                if (vm.showStatusCard) ...[
                                  const SizedBox(height: AppSpacing.s12),
                                  FractionallySizedBox(
                                    widthFactor: 0.9,
                                    child: _StatusCard(
                                      kind: vm.statusKind,
                                      message: vm.statusMessage,
                                      hint: vm.statusHint,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.s10),
                                ] else
                                  SizedBox(
                                    height: isComplete
                                        ? AppSpacing.s20
                                        : AppSpacing.s12,
                                  ),
                                FractionallySizedBox(
                                  widthFactor: 0.9,
                                  child: _AttendanceTilesBox(
                                    jamMasuk: vm.jamMasuk,
                                    jamPulang: vm.jamPulang,
                                    nightShiftStartDate: vm.nightShiftStartDate,
                                    dailyQuote: vm.dailyQuote,
                                  ),
                                ),
                                if (showLocationCheck) ...[
                                  const SizedBox(height: AppSpacing.s14),
                                  ArsitaButton(
                                    label: HomeStrings.locationCheckButton,
                                    variant: ArsitaButtonVariant.dismissSoft,
                                    icon: const Icon(
                                      Icons.my_location_outlined,
                                    ),
                                    onPressed: () =>
                                        context.go(Routes.locationCheck),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({
    required this.icon,
    required this.text,
    required this.isWarning,
    this.isProminent = false,
  });

  final IconData icon;
  final String text;
  final bool isWarning;

  /// Larger text, for a notice the employee has to act on.
  final bool isProminent;

  @override
  Widget build(BuildContext context) {
    final bg = isWarning ? AppColors.amberCardBg : AppColors.softFill;
    final border = isWarning ? AppColors.warningEnd : AppColors.fieldBorder;
    final fg = isWarning ? AppColors.amberText : AppColors.mutedWarm;

    return ArsitaCard(
      backgroundColor: bg,
      borderColor: border,
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Row(
        children: [
          Icon(icon, color: fg, size: AppSizes.toastIcon),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Text(
              text,
              style: (isProminent ? AppText.bodyStrong : AppText.caption)
                  .copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeScanButton extends StatelessWidget {
  const _HomeScanButton({
    required this.mode,
    required this.cooldownSeconds,
    required this.onPressed,
  });

  final HomeScanButtonMode mode;
  final int cooldownSeconds;
  final VoidCallback onPressed;

  static const double _ctaHeight = AppSizes.minTouchTarget + AppSpacing.s8;
  static const double _completeMinWidth = AppSizes.minTouchTarget * 4;

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;

    switch (mode) {
      case HomeScanButtonMode.ready:
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.r18),
              boxShadow: ext.buttonShadow,
            ),
            child: ArsitaButton(
              label: HomeStrings.startScan,
              height: _ctaHeight,
              borderRadius: AppRadii.r18,
              flatColor: AppColors.scanStartGreen,
              icon: const FaIcon(FontAwesomeIcons.qrcode),
              onPressed: onPressed,
            ),
          ),
        );
      case HomeScanButtonMode.retry:
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.r18),
              boxShadow: ext.buttonShadow,
            ),
            child: ArsitaButton(
              label: HomeStrings.retryScan,
              height: _ctaHeight,
              borderRadius: AppRadii.r18,
              variant: ArsitaButtonVariant.success,
              icon: const FaIcon(FontAwesomeIcons.rotateRight),
              onPressed: onPressed,
            ),
          ),
        );
      case HomeScanButtonMode.cooldown:
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s12),
          child: ArsitaButton(
            label: HomeStrings.cooldownScan(cooldownSeconds),
            height: _ctaHeight,
            borderRadius: AppRadii.r18,
            flatColor: AppColors.disabledGrey,
            icon: const FaIcon(FontAwesomeIcons.clock),
            onPressed: null,
          ),
        );
      case HomeScanButtonMode.complete:
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _completeMinWidth),
            child: const ArsitaButton(
              label: HomeStrings.completeScan,
              height: AppSizes.minTouchTarget,
              borderRadius: AppRadii.pill,
              flatColor: AppColors.disabledGrey,
              fullWidth: false,
              icon: FaIcon(FontAwesomeIcons.circleCheck),
              onPressed: null,
            ),
          ),
        );
    }
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.kind,
    required this.message,
    required this.hint,
  });

  final HomeStatusKind kind;
  final String message;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
    final isAmber = kind == HomeStatusKind.locationError;
    final isSuccess = kind == HomeStatusKind.success;

    final (IconData iconData, LinearGradient iconGradient) = switch (kind) {
      HomeStatusKind.idle => (
        FontAwesomeIcons.qrcode,
        AppColors.primaryGradient,
      ),
      HomeStatusKind.processing => (
        FontAwesomeIcons.spinner,
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.processingStart, AppColors.processingEnd],
        ),
      ),
      HomeStatusKind.success => (
        FontAwesomeIcons.circleCheck,
        AppColors.successGradient,
      ),
      HomeStatusKind.locationError => (
        FontAwesomeIcons.locationDot,
        AppColors.warningGradient,
      ),
      HomeStatusKind.deviceError => (
        FontAwesomeIcons.mobileScreen,
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.errorIconStart, AppColors.errorIconEnd],
        ),
      ),
      HomeStatusKind.otherError => (
        FontAwesomeIcons.circleExclamation,
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.errorIconStart, AppColors.errorIconEnd],
        ),
      ),
      HomeStatusKind.stopped => (
        FontAwesomeIcons.circleStop,
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.stoppedStart, AppColors.stoppedEnd],
        ),
      ),
      HomeStatusKind.cooldown => (
        FontAwesomeIcons.clock,
        AppColors.primaryGradient,
      ),
    };

    final LinearGradient cardGradient;
    final Color borderColor;
    if (isAmber) {
      cardGradient = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.locationErrorStart, AppColors.locationErrorEnd],
      );
      borderColor = AppColors.warningStart.withValues(alpha: 0.20);
    } else if (isSuccess) {
      cardGradient = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.statusSuccessStart, AppColors.masukTileBg],
      );
      borderColor = AppColors.successEnd.withValues(alpha: 0.20);
    } else {
      cardGradient = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.white, AppColors.surfaceCardEnd],
      );
      borderColor = AppColors.hairline;
    }

    return ArsitaCard(
      gradient: cardGradient,
      borderColor: borderColor,
      radius: AppRadii.r18,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s12,
      ),
      child: Row(
        children: [
          Container(
            width: AppSizes.statusIcon,
            height: AppSizes.statusIcon,
            decoration: BoxDecoration(
              gradient: iconGradient,
              borderRadius: BorderRadius.circular(AppRadii.r14),
              boxShadow: ext.cardShadow,
            ),
            child: Center(
              child: FaIcon(
                iconData,
                color: AppColors.white,
                size: AppSizes.navIcon,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: AppText.bodyStrong.copyWith(
                    color: isAmber ? AppColors.amberText : AppColors.bodyInk,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  hint,
                  style: AppText.caption.copyWith(
                    color: isAmber
                        ? AppColors.locationErrorHint
                        : AppColors.mutedText,
                    fontWeight: isAmber ? FontWeight.w800 : FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceTilesBox extends StatelessWidget {
  const _AttendanceTilesBox({
    required this.jamMasuk,
    required this.jamPulang,
    this.nightShiftStartDate,
    this.dailyQuote,
  });

  final String? jamMasuk;
  final String? jamPulang;
  final String? nightShiftStartDate;
  final DailyQuoteEntry? dailyQuote;

  @override
  Widget build(BuildContext context) {
    return ArsitaCard(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.white, AppColors.infoBoxEnd],
      ),
      borderColor: AppColors.hairline,
      radius: AppRadii.r18,
      padding: const EdgeInsets.all(AppSpacing.s14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: InfoTile(
                  label: HomeStrings.jamMasukLabel,
                  value: jamMasuk ?? HomeStrings.notCheckedIn,
                  icon: const FaIcon(FontAwesomeIcons.rightToBracket),
                  iconColor: AppColors.successStart,
                  iconBackground: AppColors.masukTileBg,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: InfoTile(
                  label: HomeStrings.jamPulangLabel,
                  value: jamPulang ?? HomeStrings.notCheckedIn,
                  icon: const FaIcon(FontAwesomeIcons.rightFromBracket),
                  iconColor: AppColors.incompleteStart,
                  iconBackground: AppColors.pulangTileBg,
                ),
              ),
            ],
          ),
          if (nightShiftStartDate != null) ...[
            const SizedBox(height: AppSpacing.s6),
            Text(
              HomeStrings.nightShiftFrom(nightShiftStartDate!),
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: AppColors.loginSubtitle),
            ),
          ],
          if (dailyQuote != null) ...[
            const SizedBox(height: AppSpacing.s12),
            _DailyQuoteCard(entry: dailyQuote!),
            const SizedBox(height: AppSpacing.s4),
          ],
        ],
      ),
    );
  }
}

class _DailyQuoteCard extends StatelessWidget {
  const _DailyQuoteCard({required this.entry});

  final DailyQuoteEntry entry;

  IconData _periodIcon(GreetingPeriod period) {
    return switch (period) {
      GreetingPeriod.morning => Icons.wb_twilight,
      GreetingPeriod.noon => Icons.wb_sunny_outlined,
      GreetingPeriod.afternoon => Icons.wb_cloudy_outlined,
      GreetingPeriod.night => Icons.nights_stay_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;

    return ArsitaCard(
      gradient: ext.quoteGradient,
      borderColor: AppColors.quoteBorder,
      radius: AppRadii.r18,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s6,
            children: [
              Text(
                entry.greeting,
                textAlign: TextAlign.center,
                style: AppText.greeting.copyWith(color: AppColors.primaryDark),
              ),
              Icon(
                _periodIcon(entry.period),
                size: AppSizes.buttonIcon,
                color: AppColors.accentEnd,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${HomeStrings.openQuoteMark} ',
                  style: AppText.title.copyWith(
                    color: AppColors.quoteMark,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                TextSpan(
                  text: entry.quote,
                  style: AppText.quote.copyWith(color: AppColors.quoteText),
                ),
                TextSpan(
                  text: ' ${HomeStrings.closeQuoteMark}',
                  style: AppText.title.copyWith(
                    color: AppColors.quoteMark,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
