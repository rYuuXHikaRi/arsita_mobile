import 'dart:typed_data';

import 'package:arsita_mobile/data/services/pdf_render_service.dart';
import 'package:arsita_mobile/data/services/pdf_save_service.dart';
import 'package:arsita_mobile/data/services/screen_security_service.dart';
import 'package:arsita_mobile/domain/models/payslip_document.dart';
import 'package:arsita_mobile/routing/feature_routes/account_routes.dart';
import 'package:arsita_mobile/routing/routes.dart';
import 'package:arsita_mobile/ui/core/themes/app_theme.dart';
import 'package:arsita_mobile/ui/payslip/payslip_preview_request.dart';
import 'package:arsita_mobile/ui/payslip/widgets/payslip_preview_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../testing/fakes/fake_pdf_services.dart';

Future<GoRouter> _pump(
  WidgetTester tester,
  FakeScreenSecurityService security,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (_, _) => const Scaffold(body: Text('BERANDA')),
        routes: accountOverlayRoutes(),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<PdfRenderService>.value(value: FakePdfRenderService()),
        Provider<PdfSaveService>.value(value: FakePdfSaveService()),
        Provider<ScreenSecurityService>.value(value: security),
      ],
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets('the preview route without a request goes back to Beranda', (
    tester,
  ) async {
    final security = FakeScreenSecurityService();
    final router = await _pump(tester, security);

    router.go(Routes.slipGajiPreview);
    await tester.pumpAndSettle();

    expect(find.byType(PayslipPreviewDialog), findsNothing);
    expect(find.text('BERANDA'), findsOneWidget);
    expect(security.calls, isEmpty);
  });

  testWidgets('the preview route with the wrong kind of extra is refused', (
    tester,
  ) async {
    final router = await _pump(tester, FakeScreenSecurityService());

    router.go(Routes.slipGajiPreview, extra: 'not a request');
    await tester.pumpAndSettle();

    expect(find.byType(PayslipPreviewDialog), findsNothing);
  });

  testWidgets('the preview route with a request shows the payslip page', (
    tester,
  ) async {
    final security = FakeScreenSecurityService();
    final router = await _pump(tester, security);

    router.push(
      Routes.slipGajiPreview,
      extra: PayslipPreviewRequest(
        period: '2026-12',
        document: PayslipDocument(
          period: '2026-12',
          bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2D]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PayslipPreviewDialog), findsOneWidget);
    expect(find.text('Periode Desember 2026'), findsOneWidget);
    expect(security.isSecure, isTrue);

    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(security.isSecure, isFalse);
  });
}
