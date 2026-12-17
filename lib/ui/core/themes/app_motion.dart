import 'package:flutter/widgets.dart';

/// Durations and curves. Same citation format as `AppSpacing`.
///
/// Use [AppMotion.of] so "remove animations" in Android settings is honoured.
abstract final class AppMotion {
  /// Button and card press feedback.
  /// web scan.html:204-207 "transform .18s ease"
  static const Duration quick = Duration(milliseconds: 180);

  /// Calendar cell press feedback.
  /// web scan.html:3079-3081 "transform .16s ease"
  static const Duration cellPress = Duration(milliseconds: 160);

  /// Toast slide in and out.
  /// web css/style.css:48 "transition: .4s"
  static const Duration toastSlide = Duration(milliseconds: 400);

  /// How long a toast stays on screen.
  /// web js/scan.js:670 "}, 2500);"
  static const Duration toastVisible = Duration(milliseconds: 2500);

  /// Overlay page fade in.
  /// UNSOURCED(kept): the web popups appear without a transition.
  static const Duration overlayIn = Duration(milliseconds: 160);

  /// Overlay page fade out.
  /// UNSOURCED(kept): the web popups disappear without a transition.
  static const Duration overlayOut = Duration(milliseconds: 140);

  /// Standard curve for the durations above.
  /// web scan.html:204-207 "transform .18s ease"
  static const Curve curve = Curves.ease;

  /// Scale of a pressed calendar cell.
  /// web scan.html:3085 "transform: scale(.94)"
  static const double cellPressScale = 0.94;

  /// Returns [duration], or [Duration.zero] when the user turned animations off.
  static Duration of(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }

  /// Home scan card hides after a completed scan.
  /// web scan.html:14114 "}, 1800);"
  static const Duration scanCompleteHide = Duration(milliseconds: 1800);

  /// Scan screen closes after a successful scan.
  /// web scan.html:16139 "}, 1150);"
  static const Duration scanSuccessClose = Duration(milliseconds: 1150);

  /// Scan screen closes after a failed scan.
  /// web scan.html:16244 "}, 1700);"
  static const Duration scanErrorClose = Duration(milliseconds: 1700);

  /// One sweep of the laser line.
  /// web scan.html:6453 "animation: arsitaScanLine 2s ease-in-out infinite alternate"
  static const Duration scanLaserSweep = Duration(milliseconds: 2000);

  /// Barcode backdrop opening transition.
  /// web scan.html:7271 "arsitaBarcodeBackdrop .92s cubic-bezier(.22, 1, .36, 1)"
  static const Duration scanOpenTransition = Duration(milliseconds: 920);

  /// Pulse of the submitting dot.
  /// web scan.html:7794 "arsitaSubmitDot 1s ease-in-out infinite"
  static const Duration scanFeedbackPulse = Duration(milliseconds: 1000);
}
