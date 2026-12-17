import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../ui/account/widgets/account_overlay.dart';
import '../../ui/core/themes/app_colors.dart';
import '../../ui/core/widgets/arsita_overlay_page.dart';
import '../../ui/payslip/view_models/payslip_viewmodel.dart';
import '../../ui/payslip/widgets/payslip_dialog.dart';
import '../route_helpers.dart';
import '../routes.dart';

/// Popup routes for Akun and Slip Gaji, nested under home. Owner: the Akun and
/// Slip Gaji track.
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
      child: RouteViewModelHost<PayslipViewModel>(
        key: state.pageKey,
        create: (ctx) => PayslipViewModel(
          payslipRepository: ctx.read(),
          profileRepository: ctx.read(),
        ),
        builder: (_, vm) => PayslipDialog(viewModel: vm),
      ),
    ),
  ),
];
