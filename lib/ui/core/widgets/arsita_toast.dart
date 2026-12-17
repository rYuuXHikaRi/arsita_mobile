import 'dart:async';

import 'package:flutter/material.dart';

import '../themes/app_colors.dart';
import '../themes/app_motion.dart';
import '../themes/app_radii.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';

enum ArsitaToastKind { success, error, info }

/// Styled top toast matching ARSITA notification styling.
class ArsitaToast extends StatelessWidget {
  const ArsitaToast({
    super.key,
    required this.message,
    this.kind = ArsitaToastKind.info,
  });

  final String message;
  final ArsitaToastKind kind;

  @override
  Widget build(BuildContext context) {
    final (bg, icon) = switch (kind) {
      ArsitaToastKind.success => (
        AppColors.toastSuccess,
        Icons.check_circle_outline,
      ),
      ArsitaToastKind.error => (AppColors.toastError, Icons.error_outline),
      ArsitaToastKind.info => (AppColors.infoBlue, Icons.info_outline),
    };

    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: AppSizes.toastMaxWidth),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadii.r14),
          boxShadow: const [
            BoxShadow(
              color: AppColors.toastShadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.white, size: AppSizes.toastIcon),
            const SizedBox(width: AppSpacing.s10),
            Flexible(
              child: Text(
                message,
                style: AppText.toast.copyWith(color: AppColors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays a transient [ArsitaToast] near the top of the nearest [Overlay].
void showArsitaToast(
  BuildContext context, {
  required String message,
  ArsitaToastKind kind = ArsitaToastKind.info,
  Duration duration = AppMotion.toastVisible,
}) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;

  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) => Positioned(
      top: MediaQuery.paddingOf(ctx).top + AppSpacing.s16,
      left: AppSpacing.s16,
      right: AppSpacing.s16,
      child: IgnorePointer(
        child: Center(
          child: ArsitaToast(message: message, kind: kind),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Timer(duration, () {
    if (entry.mounted) {
      entry.remove();
    }
  });
}
