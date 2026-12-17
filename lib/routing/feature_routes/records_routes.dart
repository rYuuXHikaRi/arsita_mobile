import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../ui/core/widgets/arsita_overlay_page.dart';
import '../../ui/records/jadwal/view_models/jadwal_viewmodel.dart';
import '../../ui/records/jadwal/widgets/jadwal_screen.dart';
import '../../ui/records/riwayat/view_models/riwayat_viewmodel.dart';
import '../../ui/records/riwayat/widgets/riwayat_screen.dart';
import '../route_helpers.dart';
import '../routes.dart';

/// Popup routes for Riwayat and Jadwal, nested under home. Owner: the Riwayat
/// and Jadwal track.
List<RouteBase> recordsOverlayRoutes() => [
  GoRoute(
    path: Routes.riwayatRelative,
    pageBuilder: (context, state) => ArsitaOverlayPage.build(
      key: state.pageKey,
      child: RouteViewModelHost<RiwayatViewModel>(
        key: state.pageKey,
        create: (ctx) => RiwayatViewModel(
          attendanceRepository: ctx.read(),
          scheduleRepository: ctx.read(),
          leaveRepository: ctx.read(),
          holidayRepository: ctx.read(),
          buildAttendanceMonthUseCase: ctx.read(),
          serverClock: ctx.read(),
        ),
        builder: (_, vm) => RiwayatScreen(viewModel: vm),
      ),
    ),
  ),
  GoRoute(
    path: Routes.jadwalRelative,
    pageBuilder: (context, state) => ArsitaOverlayPage.build(
      key: state.pageKey,
      child: RouteViewModelHost<JadwalViewModel>(
        key: state.pageKey,
        create: (ctx) => JadwalViewModel(
          scheduleRepository: ctx.read(),
          leaveRepository: ctx.read(),
          serverClock: ctx.read(),
        ),
        builder: (_, vm) => JadwalScreen(viewModel: vm),
      ),
    ),
  ),
];
