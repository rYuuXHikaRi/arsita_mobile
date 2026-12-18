import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../core/strings/app_strings.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';
import '../../core/themes/app_sizes.dart';
import '../../core/themes/app_spacing.dart';
import '../../core/themes/app_text.dart';
import '../../core/themes/app_theme.dart';
import '../../core/widgets/arsita_button.dart';
import '../../core/widgets/arsita_toast.dart';
import '../../core/widgets/loading_view.dart';
import '../payslip_strings.dart';
import '../view_models/payslip_preview_viewmodel.dart';

/// The payslip viewer (`Design/07-slip-gaji/preview.md`): brown header with
/// fullscreen and close, a zoom bar (80% to 300%, or pinch), the pages on a
/// grey area, and "Download Slip Gaji" / "Tutup".
///
/// Differences from the web, on purpose (`rules/ui-design.md`): a plain dimmed
/// scrim, targets of at least 48 dp, nothing under 11 sp, and the screen is
/// protected from screenshots while it is open.
class PayslipPreviewDialog extends StatefulWidget {
  const PayslipPreviewDialog({super.key, required this.viewModel});

  final PayslipPreviewViewModel viewModel;

  @override
  State<PayslipPreviewDialog> createState() => _PayslipPreviewDialogState();
}

class _PayslipPreviewDialogState extends State<PayslipPreviewDialog> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
    unawaited(widget.viewModel.open());
  }

  void _onViewModelChanged() {
    final message = widget.viewModel.consumeMessage();
    if (message == null || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showArsitaToast(
        context,
        message: message.text,
        kind: message.isError ? ArsitaToastKind.error : ArsitaToastKind.success,
      );
    });
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    // Clears the screen protection, the renderer's files and the bytes.
    widget.viewModel.dispose();
    super.dispose();
  }

  void _close() => context.pop();

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final ext =
            Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
        final fullscreen = vm.isFullscreen;
        final notFound = vm.phase == PayslipPreviewPhase.notFound;
        final ready = vm.phase == PayslipPreviewPhase.ready;
        final screenHeight = MediaQuery.sizeOf(context).height;

        final content = Column(
          mainAxisSize: notFound ? MainAxisSize.min : MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PreviewHeader(
              gradient: ext.dialogHeaderGradient,
              subtitle: vm.periodTitle,
              showFullscreen: ready,
              fullscreen: fullscreen,
              onFullscreen: vm.toggleFullscreen,
              onClose: _close,
            ),
            if (ready) _ZoomBar(vm: vm),
            if (notFound)
              const _NotFoundBody()
            else
              Expanded(
                child: ready
                    ? _PagesArea(vm: vm)
                    : const ColoredBox(
                        color: AppColors.previewBackdrop,
                        child: LoadingView(
                          message: PayslipStrings.previewLoading,
                        ),
                      ),
              ),
            _PreviewFooter(vm: vm, onClose: _close),
          ],
        );

        final Widget card;
        if (fullscreen) {
          card = Material(
            color: AppColors.previewSurface,
            child: SafeArea(child: content),
          );
        } else {
          final maxHeight = screenHeight * AppSizes.dialogMaxHeightFactor;
          card = Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: AppSizes.dialogMaxWidth,
                maxHeight: maxHeight,
              ),
              child: Padding(
                // Narrow margin: on a 320 dp phone at text scale 1.3 the
                // footer button label needs every dp it can get.
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8,
                  vertical: AppSpacing.s16,
                ),
                child: Material(
                  color: AppColors.previewSurface,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(AppRadii.r18),
                  child: notFound
                      ? content
                      : SizedBox(height: maxHeight, child: content),
                ),
              ),
            ),
          );
        }

        return PopScope(
          // The back button leaves fullscreen first, then closes (the web's
          // Escape key does the same).
          canPop: !fullscreen,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) vm.exitFullscreen();
          },
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: PayslipStrings.title,
            child: card,
          ),
        );
      },
    );
  }
}

class _PreviewHeader extends StatelessWidget {
  const _PreviewHeader({
    required this.gradient,
    required this.subtitle,
    required this.showFullscreen,
    required this.fullscreen,
    required this.onFullscreen,
    required this.onClose,
  });

  final Gradient gradient;
  final String subtitle;
  final bool showFullscreen;
  final bool fullscreen;
  final VoidCallback onFullscreen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s6,
        AppSpacing.s4,
        AppSpacing.s6,
      ),
      decoration: BoxDecoration(gradient: gradient),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    PayslipStrings.title,
                    style: AppText.title.copyWith(color: AppColors.white),
                  ),
                ),
                Text(
                  subtitle,
                  style: AppText.caption.copyWith(color: AppColors.softFill),
                ),
              ],
            ),
          ),
          if (showFullscreen)
            _RoundIconButton(
              icon: fullscreen
                  ? FontAwesomeIcons.compress
                  : FontAwesomeIcons.expand,
              label: fullscreen
                  ? PayslipStrings.exitFullscreenLabel
                  : PayslipStrings.fullscreenLabel,
              onTap: onFullscreen,
            ),
          _RoundIconButton(
            icon: FontAwesomeIcons.xmark,
            label: AppStrings.closeSemantics,
            onTap: onClose,
          ),
        ],
      ),
    );
  }
}

/// A 48 dp icon button for the header (white glyph on the gradient).
class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: AppSizes.minTouchTarget / 2,
          child: SizedBox(
            width: AppSizes.minTouchTarget,
            height: AppSizes.minTouchTarget,
            child: Center(
              child: FaIcon(
                icon,
                size: AppSizes.buttonIcon,
                color: AppColors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZoomBar extends StatelessWidget {
  const _ZoomBar({required this.vm});

  final PayslipPreviewViewModel vm;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.softFill,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s6,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            PayslipStrings.zoomHint,
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: AppColors.mutedBrown),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ZoomButton(
                icon: FontAwesomeIcons.minus,
                label: PayslipStrings.zoomOutLabel,
                onTap: vm.canZoomOut ? vm.zoomOut : null,
              ),
              Semantics(
                button: true,
                label: PayslipStrings.zoomResetLabel(vm.zoomPercentLabel),
                excludeSemantics: true,
                onTap: vm.resetZoom,
                child: InkWell(
                  onTap: vm.resetZoom,
                  borderRadius: BorderRadius.circular(AppRadii.r12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: AppSizes.minTouchTarget + AppSpacing.s24,
                      minHeight: AppSizes.minTouchTarget,
                    ),
                    child: Center(
                      child: Text(
                        '${vm.zoomPercentLabel}%',
                        style: AppText.bodyStrong.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _ZoomButton(
                icon: FontAwesomeIcons.plus,
                label: PayslipStrings.zoomInLabel,
                onTap: vm.canZoomIn ? vm.zoomIn : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: AppSizes.minTouchTarget / 2,
        child: SizedBox(
          width: AppSizes.minTouchTarget,
          height: AppSizes.minTouchTarget,
          child: Center(
            child: FaIcon(
              icon,
              size: AppSizes.buttonIcon,
              color: enabled ? AppColors.primary : AppColors.disabledGrey,
            ),
          ),
        ),
      ),
    );
  }
}

/// The grey area with the pages. Scrolls both ways when zoomed in; two
/// fingers change the zoom.
class _PagesArea extends StatelessWidget {
  const _PagesArea({required this.vm});

  final PayslipPreviewViewModel vm;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.previewBackdrop,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = AppSpacing.s12;
          final pageWidth =
              (constraints.maxWidth - 2 * gap) * vm.zoomPercent / 100;
          final contentWidth = math.max(
            constraints.maxWidth,
            pageWidth + 2 * gap,
          );
          return _PinchZoom(
            zoom: vm.zoomPercent,
            onZoom: vm.setZoom,
            builder: (context, pinching) {
              final physics = pinching
                  ? const NeverScrollableScrollPhysics()
                  : null;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: physics,
                child: SizedBox(
                  width: contentWidth,
                  child: ListView.builder(
                    physics: physics,
                    padding: const EdgeInsets.all(gap),
                    itemCount: vm.pageCount,
                    itemBuilder: (context, index) => Center(
                      child: SizedBox(
                        width: pageWidth,
                        child: _PageTile(vm: vm, index: index),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// A4 portrait, used for the empty page while it is being drawn.
const double _pageAspectRatio = 595 / 842;

class _PageTile extends StatelessWidget {
  const _PageTile({required this.vm, required this.index});

  final PayslipPreviewViewModel vm;
  final int index;

  @override
  Widget build(BuildContext context) {
    final image = vm.pageImage(index);
    final failed = vm.pageFailed(index);
    final Widget page;
    if (image != null) {
      page = Semantics(
        image: true,
        label: '${PayslipStrings.title} ${vm.periodDisplay}',
        child: Image.memory(
          image,
          fit: BoxFit.fitWidth,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
        ),
      );
    } else {
      page = AspectRatio(
        aspectRatio: _pageAspectRatio,
        child: Center(
          child: failed
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: Text(
                    PayslipStrings.pageFailed,
                    textAlign: TextAlign.center,
                    style: AppText.caption.copyWith(color: AppColors.mutedText),
                  ),
                )
              : const CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (vm.pageCount > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s4),
              child: Text(
                PayslipStrings.pageOf(index + 1, vm.pageCount),
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(color: AppColors.mutedWarm),
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.r6),
            child: ColoredBox(color: AppColors.white, child: page),
          ),
        ],
      ),
    );
  }
}

/// Turns two fingers moving apart or together into a zoom, without taking the
/// gesture away from the scroll views (it only listens to raw pointers).
class _PinchZoom extends StatefulWidget {
  const _PinchZoom({
    required this.zoom,
    required this.onZoom,
    required this.builder,
  });

  final double zoom;
  final ValueChanged<double> onZoom;
  final Widget Function(BuildContext context, bool pinching) builder;

  @override
  State<_PinchZoom> createState() => _PinchZoomState();
}

class _PinchZoomState extends State<_PinchZoom> {
  final Map<int, Offset> _pointers = {};
  double _startDistance = 0;
  double _startZoom = 0;

  bool get _pinching => _pointers.length >= 2;

  double _distance() {
    final points = _pointers.values.take(2).toList();
    return (points[0] - points[1]).distance;
  }

  void _restart() {
    if (_pinching) {
      _startDistance = _distance();
      _startZoom = widget.zoom;
    } else {
      _startDistance = 0;
    }
  }

  void _down(PointerDownEvent event) {
    final wasPinching = _pinching;
    _pointers[event.pointer] = event.position;
    _restart();
    if (wasPinching != _pinching) setState(() {});
  }

  void _move(PointerMoveEvent event) {
    if (!_pointers.containsKey(event.pointer)) return;
    _pointers[event.pointer] = event.position;
    if (_pinching && _startDistance > 0) {
      widget.onZoom(_startZoom * _distance() / _startDistance);
    }
  }

  void _up(PointerEvent event) {
    final wasPinching = _pinching;
    _pointers.remove(event.pointer);
    _restart();
    if (wasPinching != _pinching) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: widget.builder(context, _pinching),
    );
  }
}

class _NotFoundBody extends StatelessWidget {
  const _NotFoundBody();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const FaIcon(
            FontAwesomeIcons.fileCircleXmark,
            size: AppSizes.stateIcon,
            color: AppColors.mutedText,
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            PayslipStrings.notFoundTitle,
            textAlign: TextAlign.center,
            style: AppText.bodyStrong.copyWith(color: AppColors.primaryDark),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            PayslipStrings.notFoundReason,
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: AppColors.mutedBrown),
          ),
        ],
      ),
    );
  }
}

class _PreviewFooter extends StatelessWidget {
  const _PreviewFooter({required this.vm, required this.onClose});

  final PayslipPreviewViewModel vm;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final close = ArsitaButton(
      label: AppStrings.close,
      variant: vm.phase == PayslipPreviewPhase.notFound
          ? ArsitaButtonVariant.dismiss
          : ArsitaButtonVariant.dismissSoft,
      fullWidth: vm.phase == PayslipPreviewPhase.notFound,
      onPressed: onClose,
    );

    final Widget buttons;
    if (vm.phase == PayslipPreviewPhase.notFound) {
      buttons = close;
    } else {
      final download = ArsitaButton(
        label: PayslipStrings.downloadLabel,
        // At a large text scale the label wraps instead of being cut.
        maxLines: 2,
        icon: const FaIcon(FontAwesomeIcons.download),
        isLoading: vm.isSaving,
        onPressed: vm.canDownload ? vm.download : null,
      );
      buttons = LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          final sideBySide =
              constraints.maxWidth / scale >= AppSizes.previewFooterRowMinWidth;
          if (sideBySide) {
            return Row(
              children: [
                Expanded(child: download),
                const SizedBox(width: AppSpacing.s8),
                close,
              ],
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              download,
              const SizedBox(height: AppSpacing.s8),
              ArsitaButton(
                label: AppStrings.close,
                variant: ArsitaButtonVariant.dismissSoft,
                onPressed: onClose,
              ),
            ],
          );
        },
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s12,
        AppSpacing.s10,
        AppSpacing.s12,
        AppSpacing.s12,
      ),
      child: buttons,
    );
  }
}
