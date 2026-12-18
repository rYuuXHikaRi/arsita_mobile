import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/server_status/server_status_repository.dart';
import '../../ui/core/widgets/loading_view.dart';
import '../../ui/login/login_strings.dart';
import '../../ui/login/view_models/login_viewmodel.dart';
import '../../ui/login/widgets/login_screen.dart';
import '../route_helpers.dart';
import '../routes.dart';

/// Routes for session restore and sign-in. Owner: the Login and shell track.
///
/// Both are full pages outside the home shell. The router redirect in
/// `router.dart` decides when they are shown.
List<RouteBase> authRoutes() => [
  GoRoute(
    path: Routes.restoring,
    builder: (context, state) => const Scaffold(
      body: SafeArea(
        child: LoadingView(message: LoginStrings.restoringSession),
      ),
    ),
  ),
  GoRoute(
    path: Routes.login,
    builder: (context, state) => RouteViewModelHost<LoginViewModel>(
      key: state.pageKey,
      create: (ctx) => LoginViewModel(
        sessionRepository: ctx.read(),
        serverStatusRepository: readOptional<ServerStatusRepository>(ctx),
      ),
      builder: (_, vm) => LoginScreen(viewModel: vm),
    ),
  ),
];
