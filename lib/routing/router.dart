import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/repositories/integrity/integrity_repository.dart';
import '../data/repositories/session/session_repository.dart';
import '../ui/core/widgets/error_view.dart';
import 'feature_routes/account_routes.dart';
import 'feature_routes/auth_routes.dart';
import 'feature_routes/home_routes.dart';
import 'feature_routes/leave_routes.dart';
import 'feature_routes/records_routes.dart';
import 'routes.dart';

/// Builds the application [GoRouter] once for [ArsitaApp] state.
///
/// Redirect order: location integrity gate first, then authentication session.
GoRouter createRouter({
  required IntegrityRepository integrityRepository,
  required SessionRepository sessionRepository,
  GlobalKey<NavigatorState>? navigatorKey,
  String initialLocation = Routes.checking,
  bool enableDebugRoutes = true,
}) {
  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: initialLocation,
    refreshListenable: Listenable.merge([
      integrityRepository,
      sessionRepository,
    ]),
    redirect: (context, state) {
      final location = state.matchedLocation;

      // 1. Integrity gate overrides everything.
      switch (integrityRepository.status) {
        case IntegrityStatus.checking:
          return location == Routes.checking ? null : Routes.checking;
        case IntegrityStatus.blocked:
          return location == Routes.blocked ? null : Routes.blocked;
        case IntegrityStatus.allowed:
          break;
      }

      // 2. Session gate.
      switch (sessionRepository.status) {
        case SessionStatus.unknown:
          return location == Routes.restoring ? null : Routes.restoring;
        case SessionStatus.signedOut:
          return location == Routes.login ? null : Routes.login;
        case SessionStatus.signedIn:
          if (location == Routes.checking ||
              location == Routes.blocked ||
              location == Routes.restoring ||
              location == Routes.login) {
            return Routes.home;
          }
          return null;
      }
    },
    routes: [
      ...gateRoutes(),
      ...authRoutes(),
      homeRoute(
        enableDebugRoutes: enableDebugRoutes,
        overlays: [
          ...recordsOverlayRoutes(),
          ...accountOverlayRoutes(),
          ...leaveOverlayRoutes(),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: ErrorView(
        message: 'Halaman tidak ditemukan.',
        retryLabel: 'Kembali ke beranda',
        onRetry: () => context.go(Routes.home),
      ),
    ),
  );
}
