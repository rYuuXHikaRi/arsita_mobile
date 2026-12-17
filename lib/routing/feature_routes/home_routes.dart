import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../config/app_foreground_notifier.dart';
import '../../data/repositories/holiday/holiday_repository.dart';
import '../../data/services/scan_feedback_service.dart';
import '../../ui/home/view_models/holiday_day_lookup.dart';
import '../../ui/home/view_models/home_viewmodel.dart';
import '../../ui/home/widgets/home_screen.dart';
import '../../ui/location_check/view_models/location_check_viewmodel.dart';
import '../../ui/location_check/widgets/location_check_screen.dart';
import '../../ui/location_gate/view_models/location_gate_viewmodel.dart';
import '../../ui/location_gate/widgets/checking_screen.dart';
import '../../ui/location_gate/widgets/location_blocked_screen.dart';
import '../../ui/scan/view_models/scan_viewmodel.dart';
import '../../ui/scan/scan_outcome_inbox.dart';
import '../../ui/scan/widgets/mobile_scanner_preview.dart';
import '../../ui/scan/widgets/scan_screen.dart';
import '../route_helpers.dart';
import '../routes.dart';

T? _readOptional<T>(BuildContext context) {
  try {
    return Provider.of<T>(context, listen: false);
  } on ProviderNotFoundException {
    return null;
  }
}

/// The two pages of the location integrity gate. Owner: the Home and scan
/// track. The router redirect in `router.dart` forces one of them while the
/// gate is not open.
List<RouteBase> gateRoutes() => [
  GoRoute(
    path: Routes.checking,
    builder: (context, state) => RouteViewModelHost<LocationGateViewModel>(
      key: state.pageKey,
      create: (ctx) => LocationGateViewModel(
        verifyIntegrityUseCase: ctx.read(),
        integrityRepository: ctx.read(),
      ),
      builder: (_, vm) => CheckingScreen(viewModel: vm),
    ),
  ),
  GoRoute(
    path: Routes.blocked,
    builder: (context, state) => RouteViewModelHost<LocationGateViewModel>(
      key: state.pageKey,
      create: (ctx) => LocationGateViewModel(
        verifyIntegrityUseCase: ctx.read(),
        integrityRepository: ctx.read(),
      ),
      builder: (_, vm) => LocationBlockedScreen(viewModel: vm),
    ),
  ),
];

/// The Beranda route with the scan page and the other overlays nested under
/// it.
///
/// [overlays] are the popup routes of the other tracks (`recordsOverlayRoutes`,
/// `leaveOverlayRoutes`, `accountOverlayRoutes`). They are children of home so
/// the home page stays visible behind each popup. Their paths are relative:
/// use the `...Relative` constants in `Routes`.
GoRoute homeRoute({
  required bool enableDebugRoutes,
  List<RouteBase> overlays = const [],
}) => GoRoute(
  path: Routes.home,
  builder: (context, state) => RouteViewModelHost<HomeViewModel>(
    key: state.pageKey,
    create: (ctx) {
      // Holiday quotes need the Riwayat and Jadwal track's repository. Without
      // it (a test with fewer providers) the day is never a holiday.
      final holidays = _readOptional<HolidayRepository>(ctx);
      return HomeViewModel(
        attendanceRepository: ctx.read(),
        profileRepository: ctx.read(),
        sessionRepository: ctx.read(),
        serverClock: ctx.read(),
        isHolidayLookup: holidays == null
            ? null
            : HolidayDayLookup(holidays).contains,
      );
    },
    builder: (ctx, vm) => HomeScreen(
      viewModel: vm,
      outcomeInbox: _readOptional<ScanOutcomeInbox>(ctx),
    ),
  ),
  routes: [
    GoRoute(
      path: Routes.scanRelative,
      builder: (context, state) => RouteViewModelHost<ScanViewModel>(
        key: state.pageKey,
        create: (ctx) => ScanViewModel(
          qrCaptureService: ctx.read(),
          submitAttendanceUseCase: ctx.read(),
          locationRepository: ctx.read(),
        ),
        builder: (ctx, vm) => ScanScreen(
          viewModel: vm,
          previewBuilder: ctx.read<QrScannerPreviewBuilder>(),
          foregroundNotifier: ctx.read<AppForegroundNotifier>(),
          outcomeInbox: _readOptional<ScanOutcomeInbox>(ctx),
          feedbackService:
              _readOptional<ScanFeedbackService>(ctx) ??
              MethodChannelScanFeedbackService(),
        ),
      ),
    ),
    if (enableDebugRoutes)
      GoRoute(
        path: Routes.locationCheckRelative,
        builder: (context, state) => RouteViewModelHost<LocationCheckViewModel>(
          key: state.pageKey,
          create: (ctx) => LocationCheckViewModel(
            checkLocationUseCase: ctx.read(),
            locationRepository: ctx.read(),
          ),
          builder: (_, vm) => LocationCheckScreen(viewModel: vm),
        ),
      ),
    ...overlays,
  ],
);
