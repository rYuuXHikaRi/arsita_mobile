import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../strings/app_strings.dart';
import '../themes/app_colors.dart';
import '../themes/app_motion.dart';

/// Builds the route page for a popup: a non-opaque overlay above the home
/// shell with the dimmed scrim behind it.
///
/// A popup of the web (`.popup-overlay` in `scan.html`) is a route here, not an
/// imperative dialog, so router redirects such as the location integrity gate
/// cover it and the system back button closes it. Put an `ArsitaDialog` in
/// [child].
///
/// [barrierColor] defaults to the Beranda popup scrim; the account dialogs pass
/// `AppColors.accountScrim`. Tapping the scrim closes the page. Animations are not skipped when the
/// user turned them off, because the page only fades for a fraction of a
/// second; the fade itself uses [AppMotion.overlayIn] and [AppMotion.overlayOut].
///
/// ```dart
/// GoRoute(
///   path: Routes.riwayatRelative,
///   pageBuilder: (context, state) => ArsitaOverlayPage.build(
///     key: state.pageKey,
///     child: const RiwayatOverlay(),
///   ),
/// )
/// ```
abstract final class ArsitaOverlayPage {
  static Page<void> build({
    required LocalKey key,
    required Widget child,
    Color barrierColor = AppColors.scrim,
  }) {
    return CustomTransitionPage<void>(
      key: key,
      opaque: false,
      barrierDismissible: true,
      barrierColor: barrierColor,
      barrierLabel: AppStrings.close,
      transitionDuration: AppMotion.overlayIn,
      reverseTransitionDuration: AppMotion.overlayOut,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}
