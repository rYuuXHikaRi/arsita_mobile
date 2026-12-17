import 'package:go_router/go_router.dart';

import '../../ui/account/widgets/account_overlay.dart';
import '../../ui/core/themes/app_colors.dart';
import '../../ui/core/widgets/arsita_overlay_page.dart';
import '../../ui/shell/placeholder_overlay_screen.dart';
import '../routes.dart';

/// Popup routes for Akun and Slip Gaji, nested under home. Owner: the Akun and
/// Slip Gaji track, which replaces the Slip Gaji placeholder.
List<RouteBase> accountOverlayRoutes() => [
  GoRoute(
    path: Routes.akunRelative,
    pageBuilder: (context, state) => ArsitaOverlayPage.build(
      key: state.pageKey,
      child: const AccountOverlay(),
      barrierColor: AppColors.accountScrim,
    ),
  ),
  GoRoute(
    path: Routes.slipGajiRelative,
    pageBuilder: (context, state) => ArsitaOverlayPage.build(
      key: state.pageKey,
      child: const PlaceholderOverlayScreen(title: 'Slip Gaji'),
    ),
  ),
];
