import 'package:go_router/go_router.dart';

import '../../ui/core/widgets/arsita_overlay_page.dart';
import '../../ui/shell/placeholder_overlay_screen.dart';
import '../routes.dart';

/// Popup routes for Riwayat and Jadwal, nested under home. Owner: the Riwayat
/// and Jadwal track, which replaces the placeholders below.
List<RouteBase> recordsOverlayRoutes() => [
  GoRoute(
    path: Routes.riwayatRelative,
    pageBuilder: (context, state) => ArsitaOverlayPage.build(
      key: state.pageKey,
      child: const PlaceholderOverlayScreen(title: 'Riwayat Presensi'),
    ),
  ),
  GoRoute(
    path: Routes.jadwalRelative,
    pageBuilder: (context, state) => ArsitaOverlayPage.build(
      key: state.pageKey,
      child: const PlaceholderOverlayScreen(title: 'Jadwal Kerja'),
    ),
  ),
];
