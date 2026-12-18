import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../ui/account/widgets/account_overlay.dart';
import '../../ui/core/themes/app_colors.dart';
import '../../ui/core/widgets/arsita_overlay_page.dart';
import '../../data/services/pdf_render_service.dart';
import '../../data/services/pdf_save_service.dart';
import '../../data/services/screen_security_service.dart';
import '../../ui/payslip/payslip_preview_request.dart';
import '../../ui/payslip/view_models/payslip_preview_viewmodel.dart';
import '../../ui/payslip/view_models/payslip_viewmodel.dart';
import '../../ui/payslip/widgets/payslip_dialog.dart';
import '../../ui/payslip/widgets/payslip_preview_dialog.dart';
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
  GoRoute(
    path: Routes.slipGajiPreviewRelative,
    // The request comes from the PIN step, in memory. Without it (the app was
    // restored, or someone typed the address) there is nothing to show.
    redirect: (context, state) =>
        state.extra is PayslipPreviewRequest ? null : Routes.home,
    pageBuilder: (context, state) => ArsitaOverlayPage.build(
      key: state.pageKey,
      barrierColor: AppColors.previewScrim,
      child: RouteViewModelHost<PayslipPreviewViewModel>(
        key: state.pageKey,
        create: (ctx) => PayslipPreviewViewModel(
          request: state.extra! as PayslipPreviewRequest,
          renderService: ctx.read<PdfRenderService>(),
          saveService: ctx.read<PdfSaveService>(),
          screenSecurity: ctx.read<ScreenSecurityService>(),
        ),
        builder: (_, vm) => PayslipPreviewDialog(viewModel: vm),
      ),
    ),
  ),
];
