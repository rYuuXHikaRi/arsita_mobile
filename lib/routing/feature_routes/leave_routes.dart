import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../ui/core/widgets/arsita_overlay_page.dart';
import '../../ui/leave/view_models/leave_viewmodel.dart';
import '../../ui/leave/widgets/pengajuan_overlay.dart';
import '../route_helpers.dart';
import '../routes.dart';

/// Popup routes for Pengajuan, nested under home. Owner: the Pengajuan track.
List<RouteBase> leaveOverlayRoutes() => [
  GoRoute(
    path: Routes.pengajuanRelative,
    pageBuilder: (context, state) => ArsitaOverlayPage.build(
      key: state.pageKey,
      child: RouteViewModelHost<LeaveViewModel>(
        key: state.pageKey,
        create: (ctx) => LeaveViewModel(
          leaveRepository: ctx.read(),
          serverClock: ctx.read(),
        ),
        builder: (_, vm) => PengajuanOverlay(viewModel: vm),
      ),
    ),
  ),
];
