import 'dart:async';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/app_foreground_notifier.dart';
import '../../../config/dependencies.dart';
import '../../../data/services/scan_feedback_service.dart';
import '../../../domain/models/location_verdict.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_motion.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/widgets/arsita_button.dart';
import '../scan_strings.dart';
import '../view_models/scan_viewmodel.dart';
import 'mobile_scanner_preview.dart';

/// Full-screen QR attendance scanner matching `scan.html:8156-8233` and
/// `02-audit/scan.md`.
class ScanScreen extends StatefulWidget {
  const ScanScreen({
    super.key,
    required this.viewModel,
    required this.previewBuilder,
    this.foregroundNotifier,
    this.feedbackService,
  });

  final ScanViewModel viewModel;
  final QrScannerPreviewBuilder previewBuilder;
  final AppForegroundNotifier? foregroundNotifier;
  final ScanFeedbackService? feedbackService;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final ScanFeedbackService _feedbackService;
  bool _popped = false;
  bool _playedRecognizedFeedback = false;
  bool _playedResultFeedback = false;

  @override
  void initState() {
    super.initState();
    _feedbackService =
        widget.feedbackService ?? MethodChannelScanFeedbackService();
    widget.foregroundNotifier?.addListener(_onForegroundChanged);
    widget.viewModel.addListener(_onVmChanged);
    widget.viewModel.startWarmUp();
  }

  void _onForegroundChanged() {
    if (widget.foregroundNotifier?.value == false) {
      widget.viewModel.cancelOnFocusLost();
    }
  }

  void _onVmChanged() {
    if (!mounted) return;
    final vm = widget.viewModel;

    switch (vm.phase) {
      case ScanPhase.initializingCamera:
      case ScanPhase.scanning:
        _playedRecognizedFeedback = false;
        _playedResultFeedback = false;
      case ScanPhase.recognized:
        if (!_playedRecognizedFeedback) {
          _playedRecognizedFeedback = true;
          unawaited(_feedbackService.onQrRecognized());
        }
      case ScanPhase.submittingLocation:
      case ScanPhase.cancelled:
        break;
      case ScanPhase.success:
        if (!_playedResultFeedback) {
          _playedResultFeedback = true;
          unawaited(_feedbackService.onSuccess());
        }
      case ScanPhase.autoReopening:
      case ScanPhase.canRescan:
      case ScanPhase.stoppedError:
      case ScanPhase.locationIssue:
      case ScanPhase.cameraDenied:
      case ScanPhase.cameraUnavailable:
        if (!_playedResultFeedback) {
          _playedResultFeedback = true;
          unawaited(_feedbackService.onError());
        }
    }

    final pending = vm.pendingReturnOutcome;
    if (pending != null && !_popped) {
      _popped = true;
      if (context.canPop()) {
        context.pop(pending);
      }
    }
  }

  void _closeCancelled() {
    if (_popped) return;
    _popped = true;
    widget.viewModel.cancelOnFocusLost();
    if (context.canPop()) {
      context.pop(const ScanScreenOutcome(kind: ScanReturnKind.stopped));
    }
  }

  @override
  void dispose() {
    widget.foregroundNotifier?.removeListener(_onForegroundChanged);
    widget.viewModel.removeListener(_onVmChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDemo = context.select<AppConfig, bool>(
      (config) => config.useFakeRepositories,
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _closeCancelled();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.scannerSurface,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: widget.viewModel,
            builder: (context, _) {
              final vm = widget.viewModel;
              final overlay = _buildFeedbackOverlay(vm);
              final isCameraStage =
                  vm.phase == ScanPhase.initializingCamera ||
                  vm.phase == ScanPhase.scanning;

              if (vm.phase == ScanPhase.cameraDenied ||
                  vm.phase == ScanPhase.cameraUnavailable ||
                  vm.phase == ScanPhase.cancelled) {
                return overlay!;
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  _CameraScanView(
                    key: ValueKey('camera-${vm.previewGeneration}'),
                    isDemo: isDemo,
                    isScanning: vm.phase == ScanPhase.scanning,
                    renderPreview: isCameraStage,
                    animateLaser: isCameraStage,
                    previewBuilder: widget.previewBuilder,
                    onPreviewRunning: vm.onPreviewRunning,
                    onCameraError: vm.onCameraError,
                    onQrDetected: vm.onQrDetected,
                    onClose: _closeCancelled,
                  ),
                  if (overlay != null) overlay,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget? _buildFeedbackOverlay(ScanViewModel vm) {
    switch (vm.phase) {
      case ScanPhase.initializingCamera:
      case ScanPhase.scanning:
        return null;
      case ScanPhase.recognized:
      case ScanPhase.submittingLocation:
        return _ScannerFeedbackOverlay(
          icon: const FaIcon(
            FontAwesomeIcons.paperPlane,
            color: AppColors.white,
            size: AppSizes.buttonIcon,
          ),
          title: vm.feedbackTitle ?? ScanStrings.sendingTitle,
          message: vm.feedbackMessage ?? ScanStrings.sendingMessage,
          showProgress: true,
          tileBackground: AppColors.white.withValues(alpha: 0.11),
          tileBorderColor: AppColors.white.withValues(alpha: 0.10),
          accentColor: AppColors.accentEnd,
          useScrim: true,
        );
      case ScanPhase.success:
        return _ScannerFeedbackOverlay(
          icon: const FaIcon(
            FontAwesomeIcons.circleCheck,
            color: AppColors.white,
            size: AppSizes.toastIcon,
          ),
          title: vm.feedbackTitle ?? ScanStrings.successTitle,
          message: vm.feedbackMessage ?? '',
          tileBackground: AppColors.successEnd.withValues(alpha: 0.20),
          tileBorderColor: AppColors.successEnd.withValues(alpha: 0.25),
          accentColor: AppColors.successEnd,
          useScrim: true,
        );
      case ScanPhase.autoReopening:
      case ScanPhase.stoppedError:
        final isLocation = vm.isLocationError;
        final isDevice = vm.isDeviceError;
        return _ScannerFeedbackOverlay(
          icon: FaIcon(
            isLocation
                ? FontAwesomeIcons.locationDot
                : (isDevice
                      ? FontAwesomeIcons.mobileScreen
                      : FontAwesomeIcons.circleExclamation),
            color: AppColors.white,
            size: AppSizes.toastIcon,
          ),
          title: vm.feedbackTitle ?? ScanStrings.failedTitle,
          message: vm.feedbackMessage ?? '',
          tileBackground: isLocation
              ? AppColors.warningEnd.withValues(alpha: 0.22)
              : AppColors.errorIconEnd.withValues(alpha: 0.20),
          tileBorderColor: isLocation
              ? AppColors.warningEnd.withValues(alpha: 0.25)
              : AppColors.errorIconEnd.withValues(alpha: 0.25),
          accentColor: isLocation
              ? AppColors.warningEnd
              : AppColors.errorIconEnd,
          actionLabel: ScanStrings.backButton,
          onAction: _closeCancelled,
          useScrim: true,
        );
      case ScanPhase.canRescan:
        return _ScannerFeedbackOverlay(
          icon: const FaIcon(
            FontAwesomeIcons.qrcode,
            color: AppColors.white,
            size: AppSizes.toastIcon,
          ),
          title: vm.feedbackTitle ?? ScanStrings.invalidQrTitle,
          message: vm.feedbackMessage ?? ScanStrings.invalidQrDefault,
          tileBackground: AppColors.warningEnd.withValues(alpha: 0.22),
          tileBorderColor: AppColors.warningEnd.withValues(alpha: 0.25),
          accentColor: AppColors.warningEnd,
          actionLabel: ScanStrings.rescanButton,
          onAction: vm.restartScan,
          secondaryLabel: ScanStrings.backButton,
          onSecondary: _closeCancelled,
          useScrim: true,
        );
      case ScanPhase.locationIssue:
        return _LocationIssueView(viewModel: vm, onBack: _closeCancelled);
      case ScanPhase.cameraDenied:
        return _ScannerFeedbackOverlay(
          icon: const Icon(
            Icons.no_photography_outlined,
            color: AppColors.white,
            size: AppSizes.toastIcon,
          ),
          title: ScanStrings.cameraDeniedTitle,
          message: ScanStrings.cameraDeniedMessage,
          tileBackground: AppColors.errorIconEnd.withValues(alpha: 0.20),
          tileBorderColor: AppColors.errorIconEnd.withValues(alpha: 0.25),
          accentColor: AppColors.errorIconEnd,
          actionLabel: ScanStrings.openAppSettings,
          onAction: vm.openAppSettings.execute,
          secondaryLabel: ScanStrings.retryButton,
          onSecondary: vm.restartScan,
          useScrim: false,
        );
      case ScanPhase.cameraUnavailable:
        return _ScannerFeedbackOverlay(
          icon: const Icon(
            Icons.videocam_off_outlined,
            color: AppColors.white,
            size: AppSizes.toastIcon,
          ),
          title: ScanStrings.cameraUnavailableTitle,
          message: ScanStrings.cameraUnavailableMessage,
          tileBackground: AppColors.errorIconEnd.withValues(alpha: 0.20),
          tileBorderColor: AppColors.errorIconEnd.withValues(alpha: 0.25),
          accentColor: AppColors.errorIconEnd,
          actionLabel: ScanStrings.retryButton,
          onAction: vm.restartScan,
          secondaryLabel: ScanStrings.backButton,
          onSecondary: _closeCancelled,
          useScrim: false,
        );
      case ScanPhase.cancelled:
        return _ScannerFeedbackOverlay(
          icon: const FaIcon(
            FontAwesomeIcons.circleStop,
            color: AppColors.white,
            size: AppSizes.toastIcon,
          ),
          title: ScanStrings.cancelledTitle,
          message: ScanStrings.cancelledMessage,
          tileBackground: AppColors.stoppedEnd.withValues(alpha: 0.25),
          tileBorderColor: AppColors.white.withValues(alpha: 0.15),
          accentColor: AppColors.mutedText,
          actionLabel: ScanStrings.rescanButton,
          onAction: vm.restartScan,
          secondaryLabel: ScanStrings.backButton,
          onSecondary: _closeCancelled,
          useScrim: false,
        );
    }
  }
}

class _CameraScanView extends StatefulWidget {
  const _CameraScanView({
    super.key,
    required this.isDemo,
    required this.isScanning,
    required this.renderPreview,
    required this.animateLaser,
    required this.previewBuilder,
    required this.onPreviewRunning,
    required this.onCameraError,
    required this.onQrDetected,
    required this.onClose,
  });

  final bool isDemo;
  final bool isScanning;
  final bool renderPreview;
  final bool animateLaser;
  final QrScannerPreviewBuilder previewBuilder;
  final VoidCallback onPreviewRunning;
  final void Function(QrCameraError error) onCameraError;
  final void Function(String rawValue) onQrDetected;
  final VoidCallback onClose;

  @override
  State<_CameraScanView> createState() => _CameraScanViewState();
}

class _CameraScanViewState extends State<_CameraScanView>
    with TickerProviderStateMixin {
  late final AnimationController _laserController;
  late final AnimationController _openController;

  @override
  void initState() {
    super.initState();
    // TODO(kit-request CR-T1-1): replace with AppMotion.scanLaserSweep (2000ms, scan.html:6453).
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    // TODO(kit-request CR-T1-1): replace with AppMotion.scanOpenTransition (920ms, scan.html:7314).
    _openController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 920),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimations();
  }

  @override
  void didUpdateWidget(covariant _CameraScanView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animateLaser != widget.animateLaser) {
      _syncAnimations();
    }
  }

  void _syncAnimations() {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations || !widget.animateLaser) {
      if (_laserController.isAnimating) {
        _laserController.stop();
      }
    } else if (!_laserController.isAnimating) {
      _laserController.repeat(reverse: true);
    }

    if (disableAnimations) {
      _openController.value = 1.0;
    } else if (_openController.status == AnimationStatus.dismissed) {
      unawaited(_openController.forward());
    }
  }

  @override
  void dispose() {
    _laserController.dispose();
    _openController.dispose();
    super.dispose();
  }

  static const double _topIconSize = AppSizes.avatar - AppSpacing.s10;
  static const double _badgeIconSize = AppSizes.buttonIcon - AppSpacing.s6;
  static const double _minFrameSize = 130;
  static const double _maxFrameSize = 283;
  static const double _frameCutoutRadius = 26;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final showLaserAnimation = !disableAnimations && widget.animateLaser;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.renderPreview)
          widget.previewBuilder(
            context,
            onPreviewRunning: widget.onPreviewRunning,
            onCameraError: widget.onCameraError,
            onQrDetected: widget.onQrDetected,
          )
        else
          const ColoredBox(color: AppColors.scannerSurface),
        // Four-stop vertical vignette (`scan.html:6283-6296`)
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.25, 0.66, 1.0],
                colors: [
                  AppColors.scannerSurface.withValues(alpha: 0.52),
                  AppColors.scannerSurface.withValues(alpha: 0.08),
                  AppColors.scannerSurface.withValues(alpha: 0.03),
                  AppColors.scannerSurface.withValues(alpha: 0.48),
                ],
              ),
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, viewport) {
            final widthCandidate =
                viewport.maxWidth - (AppSpacing.s24 + AppSpacing.s8) * 2;
            final heightCandidate = viewport.maxHeight * 0.34;
            final frameSize =
                (widthCandidate < heightCandidate
                        ? widthCandidate
                        : heightCandidate)
                    .clamp(_minFrameSize, _maxFrameSize);
            final minScrollHeight = (viewport.maxHeight - AppSpacing.s16 * 2)
                .clamp(0.0, double.infinity);

            return Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: CustomPaint(
                    painter: _ViewfinderBackdropPainter(
                      frameSize: frameSize,
                      cornerRadius: _frameCutoutRadius,
                      scrimColor: AppColors.scannerSurface.withValues(
                        alpha: 0.18,
                      ),
                    ),
                  ),
                ),
                SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: minScrollHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s14,
                            vertical: AppSpacing.s10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.scannerCard,
                            borderRadius: BorderRadius.circular(AppRadii.r18),
                            border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: _topIconSize,
                                height: _topIconSize,
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.r12,
                                  ),
                                ),
                                child: const Center(
                                  child: FaIcon(
                                    FontAwesomeIcons.qrcode,
                                    color: AppColors.white,
                                    size: AppSizes.buttonIcon,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.isScanning
                                          ? ScanStrings.scanningTitle
                                          : ScanStrings.preparingTitle,
                                      style: AppText.label.copyWith(
                                        color: AppColors.white,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s2),
                                    Text(
                                      ScanStrings.topSubtitle,
                                      style: AppText.caption.copyWith(
                                        color: AppColors.white.withValues(
                                          alpha: 0.78,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (widget.isDemo) ...[
                                const SizedBox(width: AppSpacing.s8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s8,
                                    vertical: AppSpacing.s4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.warningEnd,
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.pill,
                                    ),
                                  ),
                                  child: Text(
                                    ScanStrings.simulasiBadge,
                                    style: AppText.caption.copyWith(
                                      color: AppColors.bannerInk,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.s12,
                          ),
                          child: _ScanFrameBox(
                            size: frameSize,
                            laserAnimation: showLaserAnimation
                                ? _laserController
                                : null,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Semantics(
                              button: true,
                              label: ScanStrings.backSemantics,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.pill,
                                  ),
                                  border: Border.all(
                                    color: AppColors.white.withValues(
                                      alpha: 0.18,
                                    ),
                                  ),
                                ),
                                child: ArsitaButton(
                                  label: ScanStrings.backButton,
                                  icon: const FaIcon(
                                    FontAwesomeIcons.arrowLeft,
                                  ),
                                  flatColor: AppColors.scannerCard,
                                  borderRadius: AppRadii.pill,
                                  onPressed: widget.onClose,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s12,
                                vertical: AppSpacing.s9,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.scannerSurface.withValues(
                                  alpha: 0.65,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadii.pill,
                                ),
                                border: Border.all(
                                  color: AppColors.white.withValues(
                                    alpha: 0.13,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const FaIcon(
                                    FontAwesomeIcons.camera,
                                    color: AppColors.white,
                                    size: _badgeIconSize,
                                  ),
                                  const SizedBox(width: AppSpacing.s7),
                                  Flexible(
                                    child: Text(
                                      ScanStrings.bottomHint,
                                      textAlign: TextAlign.center,
                                      style: AppText.caption.copyWith(
                                        color: AppColors.white.withValues(
                                          alpha: 0.88,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        if (!disableAnimations && widget.renderPreview)
          IgnorePointer(
            child: _OpeningBarcodeTransition(animation: _openController),
          ),
      ],
    );
  }
}

class _OpeningBarcodeTransition extends StatelessWidget {
  const _OpeningBarcodeTransition({required this.animation});

  final Animation<double> animation;

  static const double _tileSize = 112;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        if (t >= 1.0) return const SizedBox.shrink();
        final opacity = (1.0 - Curves.easeOut.transform(t)).clamp(0.0, 1.0);
        final scale = 1.15 - (0.55 * Curves.easeOutCubic.transform(t));
        return Opacity(
          opacity: opacity,
          child: Center(
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: _tileSize,
                height: _tileSize,
                decoration: BoxDecoration(
                  color: AppColors.scannerCard,
                  borderRadius: BorderRadius.circular(AppRadii.r24),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: const Center(
                  child: FaIcon(
                    FontAwesomeIcons.qrcode,
                    color: AppColors.white,
                    size: AppSizes.stateIcon,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ViewfinderBackdropPainter extends CustomPainter {
  const _ViewfinderBackdropPainter({
    required this.frameSize,
    required this.cornerRadius,
    required this.scrimColor,
  });

  final double frameSize;
  final double cornerRadius;
  final Color scrimColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final holeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: frameSize, height: frameSize),
      Radius.circular(cornerRadius),
    );
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(holeRect);
    canvas.drawPath(path, Paint()..color = scrimColor);
  }

  @override
  bool shouldRepaint(covariant _ViewfinderBackdropPainter oldDelegate) {
    return oldDelegate.frameSize != frameSize ||
        oldDelegate.cornerRadius != cornerRadius ||
        oldDelegate.scrimColor != scrimColor;
  }
}

class _ScanFrameBox extends StatelessWidget {
  const _ScanFrameBox({required this.size, this.laserAnimation});

  final double size;
  final Animation<double>? laserAnimation;

  static const double _frameRadius = 26;

  @override
  Widget build(BuildContext context) {
    final curvedLaser = laserAnimation == null
        ? null
        : CurvedAnimation(parent: laserAnimation!, curve: Curves.easeInOut);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_frameRadius),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.34)),
      ),
      child: CustomPaint(
        painter: _CornerBracketsPainter(),
        child: curvedLaser == null
            ? const Center(child: _LaserLine())
            : AnimatedBuilder(
                animation: curvedLaser,
                builder: (context, _) {
                  // Sweep from 18% to 82% vertically (`scan.html:6456-6464`)
                  return Align(
                    alignment: Alignment(0, (curvedLaser.value * 1.28) - 0.64),
                    child: const _LaserLine(),
                  );
                },
              ),
      ),
    );
  }
}

class _LaserLine extends StatelessWidget {
  const _LaserLine();

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 0.84,
      child: Container(
        height: AppSpacing.s2,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(AppRadii.pill),
          boxShadow: [
            BoxShadow(
              color: AppColors.white.withValues(alpha: 0.70),
              blurRadius: 6,
            ),
          ],
        ),
      ),
    );
  }
}

class _CornerBracketsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cornerLen = 42.0;
    const radius = AppRadii.r22;
    final paint = Paint()
      ..color = AppColors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      // Top-left
      ..moveTo(0, cornerLen)
      ..lineTo(0, radius)
      ..quadraticBezierTo(0, 0, radius, 0)
      ..lineTo(cornerLen, 0)
      // Top-right
      ..moveTo(size.width - cornerLen, 0)
      ..lineTo(size.width - radius, 0)
      ..quadraticBezierTo(size.width, 0, size.width, radius)
      ..lineTo(size.width, cornerLen)
      // Bottom-left
      ..moveTo(0, size.height - cornerLen)
      ..lineTo(0, size.height - radius)
      ..quadraticBezierTo(0, size.height, radius, size.height)
      ..lineTo(cornerLen, size.height)
      // Bottom-right
      ..moveTo(size.width - cornerLen, size.height)
      ..lineTo(size.width - radius, size.height)
      ..quadraticBezierTo(
        size.width,
        size.height,
        size.width,
        size.height - radius,
      )
      ..lineTo(size.width, size.height - cornerLen);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LocationIssueView extends StatelessWidget {
  const _LocationIssueView({required this.viewModel, required this.onBack});

  final ScanViewModel viewModel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final rejection = viewModel.rejection;
    final message = rejection != null
        ? '${rejection.message}\n\n${rejection.guidance}'
        : (viewModel.feedbackMessage ?? ScanStrings.locationIssueFallback);

    String? settingsLabel;
    VoidCallback? settingsAction;
    if (rejection != null) {
      switch (rejection.reason) {
        case LocationRejectionReason.serviceDisabled:
          settingsLabel = ScanStrings.openLocationSettings;
          settingsAction = viewModel.openLocationSettings.execute;
        case LocationRejectionReason.permissionDeniedForever:
        case LocationRejectionReason.approximateOnly:
          settingsLabel = ScanStrings.openAppSettings;
          settingsAction = viewModel.openAppSettings.execute;
        case LocationRejectionReason.mockedFix:
        case LocationRejectionReason.mockLocationSwitchOn:
        case LocationRejectionReason.permissionDenied:
        case LocationRejectionReason.staleFix:
        case LocationRejectionReason.timeout:
        case LocationRejectionReason.unavailable:
          break;
      }
    }

    return _ScannerFeedbackOverlay(
      icon: const FaIcon(
        FontAwesomeIcons.locationDot,
        color: AppColors.white,
        size: AppSizes.toastIcon,
      ),
      title: ScanStrings.locationIssueTitle,
      message: message,
      tileBackground: AppColors.warningEnd.withValues(alpha: 0.22),
      tileBorderColor: AppColors.warningEnd.withValues(alpha: 0.25),
      accentColor: AppColors.warningEnd,
      actionLabel: ScanStrings.retryButton,
      onAction: viewModel.retrySubmit,
      secondaryLabel: settingsLabel ?? ScanStrings.backButton,
      onSecondary: settingsAction ?? onBack,
      useScrim: true,
    );
  }
}

class _ScannerFeedbackOverlay extends StatelessWidget {
  const _ScannerFeedbackOverlay({
    required this.icon,
    required this.title,
    required this.message,
    required this.tileBackground,
    required this.tileBorderColor,
    required this.accentColor,
    required this.useScrim,
    this.showProgress = false,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final Widget icon;
  final String title;
  final String message;
  final Color tileBackground;
  final Color tileBorderColor;
  final Color accentColor;
  final bool useScrim;
  final bool showProgress;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  static const double _cardMaxWidth = 330;
  static const double _iconTileSize = 54;
  static const double _spinnerRingSize = 42;
  static const double _progressBarHeight = 5;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return ColoredBox(
      color: useScrim
          ? AppColors.scannerSurface.withValues(alpha: 0.34)
          : AppColors.scannerSurface,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _cardMaxWidth),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s18,
                vertical: AppSpacing.s16,
              ),
              decoration: BoxDecoration(
                color: AppColors.scannerFeedbackCard,
                borderRadius: BorderRadius.circular(AppRadii.r22),
                border: Border.all(
                  color: showProgress
                      ? AppColors.white.withValues(alpha: 0.15)
                      : accentColor.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: _iconTileSize,
                        height: _iconTileSize,
                        decoration: BoxDecoration(
                          color: tileBackground,
                          borderRadius: BorderRadius.circular(AppRadii.r18),
                          border: Border.all(color: tileBorderColor),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (showProgress && !disableAnimations)
                              SizedBox(
                                width: _spinnerRingSize,
                                height: _spinnerRingSize,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  backgroundColor: AppColors.white.withValues(
                                    alpha: 0.18,
                                  ),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.white.withValues(alpha: 0.92),
                                  ),
                                ),
                              ),
                            icon,
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: AppText.bodyStrong.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                            if (message.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                message,
                                style: AppText.caption.copyWith(
                                  color: AppColors.white.withValues(
                                    alpha: 0.74,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (showProgress) ...[
                    const SizedBox(height: AppSpacing.s10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: LinearProgressIndicator(
                        minHeight: _progressBarHeight,
                        value: disableAnimations ? 0.5 : null,
                        backgroundColor: AppColors.white.withValues(
                          alpha: 0.12,
                        ),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s7),
                    _PulsingDots(animate: !disableAnimations),
                  ],
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(height: AppSpacing.s16),
                    ArsitaButton(label: actionLabel!, onPressed: onAction),
                  ],
                  if (secondaryLabel != null && onSecondary != null) ...[
                    const SizedBox(height: AppSpacing.s10),
                    ArsitaButton(
                      label: secondaryLabel!,
                      variant: ArsitaButtonVariant.dismissSoft,
                      onPressed: onSecondary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PulsingDots extends StatefulWidget {
  const _PulsingDots({required this.animate});

  final bool animate;

  @override
  State<_PulsingDots> createState() => _PulsingDotsState();
}

class _PulsingDotsState extends State<_PulsingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // TODO(kit-request CR-T1-1): replace with AppMotion.scanFeedbackPulse (1000ms, scan.html:7794).
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.toastVisible,
    );
    if (widget.animate) {
      unawaited(_controller.repeat());
    }
  }

  @override
  void didUpdateWidget(covariant _PulsingDots oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      unawaited(_controller.repeat());
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List<Widget>.generate(3, (index) {
        final rightPad = index < 2 ? AppSpacing.s4 : 0.0;
        return Padding(
          padding: EdgeInsets.only(right: rightPad),
          child: widget.animate
              ? AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final shifted =
                        (_controller.value * 2.5 - (index * 0.14)) % 1.0;
                    final opacity = shifted < 0.35
                        ? 0.28 + (shifted / 0.35) * 0.72
                        : (shifted < 0.70
                              ? 1.0 - ((shifted - 0.35) / 0.35) * 0.72
                              : 0.28);
                    return Opacity(
                      opacity: opacity.clamp(0.28, 1.0),
                      child: child,
                    );
                  },
                  child: const _DotCircle(),
                )
              : Opacity(opacity: 0.70, child: const _DotCircle()),
        );
      }),
    );
  }
}

class _DotCircle extends StatelessWidget {
  const _DotCircle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.s4,
      height: AppSpacing.s4,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.70),
        shape: BoxShape.circle,
      ),
    );
  }
}
