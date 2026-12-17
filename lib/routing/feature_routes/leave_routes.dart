import 'package:go_router/go_router.dart';

import '../../ui/core/widgets/arsita_overlay_page.dart';
import '../../ui/shell/placeholder_overlay_screen.dart';
import '../routes.dart';

/// Popup routes for Pengajuan, nested under home. Owner: the Pengajuan track,
/// which replaces the placeholder below.
List<RouteBase> leaveOverlayRoutes() => [
  GoRoute(
    path: Routes.pengajuanRelative,
    pageBuilder: (context, state) => ArsitaOverlayPage.build(
      key: state.pageKey,
      child: const PlaceholderOverlayScreen(title: 'Pengajuan'),
    ),
  ),
];
