import 'package:flutter/widgets.dart';

import '../../core/themes/app_colors.dart';
import '../../core/themes/app_radii.dart';

/// Rounded box with a dashed outline for calendar future/no-schedule cells
/// and pending/cancelled leave markers (`scan.html:L1429, L1831, L2603, L2614`).
class DashedCellBox extends StatelessWidget {
  const DashedCellBox({
    super.key,
    required this.child,
    required this.borderColor,
    required this.borderRadius,
    this.backgroundColor,
    this.gradient,
    this.strokeWidth = 1,
    this.dashLength = 4,
    this.gapLength = 3,
  });

  final Widget child;
  final Color borderColor;
  final double borderRadius;
  final Color? backgroundColor;
  final Gradient? gradient;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: borderColor,
        radius: borderRadius,
        strokeWidth: strokeWidth,
        dashLength: dashLength,
        gapLength: gapLength,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: gradient == null ? backgroundColor : null,
          gradient: gradient,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: child,
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dashLength,
    required this.gapLength,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final inset = strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final path = Path()..addRRect(rrect);

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dashLength != dashLength ||
      oldDelegate.gapLength != gapLength;
}

/// Leading blank calendar placeholder matching web `.calendar-day.gray`
/// (`scan.html:L10417-10421`, `L11439-11443`).
class CalendarGrayBlankCell extends StatelessWidget {
  const CalendarGrayBlankCell({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DashedCellBox(
        borderColor: AppColors.calendarGrayBorder,
        borderRadius: AppRadii.r12,
        backgroundColor: AppColors.softFillAlt,
        child: const SizedBox.shrink(),
      ),
    );
  }
}
