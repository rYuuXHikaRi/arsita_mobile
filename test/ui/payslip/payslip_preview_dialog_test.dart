import 'dart:async';
import 'dart:typed_data';

import 'package:arsita_mobile/data/services/pdf_save_service.dart';
import 'package:arsita_mobile/domain/models/payslip_document.dart';
import 'package:arsita_mobile/ui/core/themes/app_colors.dart';
import 'package:arsita_mobile/ui/core/themes/app_theme.dart';
import 'package:arsita_mobile/ui/core/widgets/arsita_overlay_page.dart';
import 'package:arsita_mobile/ui/payslip/payslip_preview_request.dart';
import 'package:arsita_mobile/ui/payslip/view_models/payslip_preview_viewmodel.dart';
import 'package:arsita_mobile/ui/payslip/widgets/payslip_preview_dialog.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../testing/fakes/fake_pdf_services.dart';

final _bytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2D, 9, 9, 9]);

class _Harness {
  _Harness({int pages = 1, bool withDocument = true}) {
    render = FakePdfRenderService(pageCount: pages);
    save = FakePdfSaveService();
    security = FakeScreenSecurityService();
    vm = PayslipPreviewViewModel(
      request: PayslipPreviewRequest(
        period: '2026-12',
        document: withDocument
            ? PayslipDocument(period: '2026-12', bytes: _bytes)
            : null,
      ),
      renderService: render,
      saveService: save,
      screenSecurity: security,
    );
  }

  late final FakePdfRenderService render;
  late final FakePdfSaveService save;
  late final FakeScreenSecurityService security;
  late final PayslipPreviewViewModel vm;
}

Future<void> _pump(
  WidgetTester tester,
  _Harness h, {
  Size size = const Size(390, 844),
  double textScale = 1.0,
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/preview',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('BERANDA')),
        routes: [
          GoRoute(
            path: 'preview',
            pageBuilder: (context, state) => ArsitaOverlayPage.build(
              key: state.pageKey,
              barrierColor: AppColors.previewScrim,
              child: PayslipPreviewDialog(viewModel: h.vm),
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      theme: AppTheme.lightTheme,
      routerConfig: router,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

Finder _label(String label) => find.bySemanticsLabel(label);

Size _sizeOf(WidgetTester tester, Finder finder) => tester.getSize(finder);

/// True when the text is cut off with "..." because it did not fit.
bool _isCut(WidgetTester tester, String text) => tester
    .renderObject<RenderParagraph>(find.text(text).first)
    .didExceedMaxLines;

void main() {
  group('PayslipPreviewDialog', () {
    testWidgets('shows a spinner and "Memuat slip gaji..." while loading', (
      tester,
    ) async {
      final h = _Harness();
      h.render.holdOpen = Completer<void>();
      await _pump(tester, h, settle: false);

      expect(find.text('Memuat slip gaji...'), findsOneWidget);
      expect(find.text('Slip Gaji'), findsOneWidget);
      expect(find.text('Periode Desember 2026'), findsOneWidget);
      // Nothing to zoom or download yet.
      expect(find.textContaining('Cubit 2 jari'), findsNothing);
      expect(find.text('100%'), findsNothing);
      final download = tester.widget<InkWell>(
        find.ancestor(
          of: find.text('Download Slip Gaji'),
          matching: find.byType(InkWell),
        ),
      );
      expect(download.onTap, isNull);

      h.render.holdOpen!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Memuat slip gaji...'), findsNothing);
    });

    testWidgets('shows header, zoom bar, one page and the two buttons', (
      tester,
    ) async {
      final h = _Harness();
      await _pump(tester, h);

      expect(find.text('Slip Gaji'), findsOneWidget);
      expect(find.text('Periode Desember 2026'), findsOneWidget);
      expect(
        find.text(
          'Cubit 2 jari atau gunakan + / - jika tulisan kurang terlihat',
        ),
        findsOneWidget,
      );
      expect(find.text('100%'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      // One page: no "Halaman N dari M".
      expect(find.textContaining('Halaman'), findsNothing);
      expect(find.text('Download Slip Gaji'), findsOneWidget);
      expect(find.text('Tutup'), findsOneWidget);
    });

    testWidgets('says "Halaman N dari M" only with more than one page', (
      tester,
    ) async {
      final h = _Harness(pages: 2);
      await _pump(tester, h);

      expect(find.text('Halaman 1 dari 2'), findsOneWidget);
      expect(find.text('Halaman 2 dari 2'), findsOneWidget);
      expect(find.byType(Image), findsNWidgets(2));
    });

    testWidgets('+ and - move the zoom by 20 and stop at 80 and 300', (
      tester,
    ) async {
      final h = _Harness();
      await _pump(tester, h);

      await tester.tap(_label('Perbesar'));
      await tester.pump();
      expect(find.text('120%'), findsOneWidget);

      await tester.tap(_label('Perkecil'));
      await tester.pump();
      await tester.tap(_label('Perkecil'));
      await tester.pump();
      expect(find.text('80%'), findsOneWidget);
      // At the floor the minus does nothing.
      await tester.tap(_label('Perkecil'));
      await tester.pump();
      expect(find.text('80%'), findsOneWidget);

      for (var i = 0; i < 12; i++) {
        await tester.tap(_label('Perbesar'));
        await tester.pump();
      }
      expect(find.text('300%'), findsOneWidget);
      await tester.tap(_label('Perbesar'));
      await tester.pump();
      expect(find.text('300%'), findsOneWidget);
    });

    testWidgets('tapping the percentage goes back to 100%', (tester) async {
      final h = _Harness();
      await _pump(tester, h);
      await tester.tap(_label('Perbesar'));
      await tester.tap(_label('Perbesar'));
      await tester.pump();
      expect(find.text('140%'), findsOneWidget);

      await tester.tap(find.text('140%'));
      await tester.pump();
      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('the page gets wider with the zoom', (tester) async {
      final h = _Harness();
      await _pump(tester, h);
      final at100 = _sizeOf(tester, find.byType(Image)).width;

      await tester.tap(_label('Perbesar'));
      await tester.tap(_label('Perbesar'));
      await tester.tap(_label('Perbesar'));
      await tester.pump();
      final at160 = _sizeOf(tester, find.byType(Image)).width;
      expect(at160 / at100, closeTo(1.6, 0.01));

      await tester.tap(find.text('160%'));
      await tester.pump();
      expect(_sizeOf(tester, find.byType(Image)).width, closeTo(at100, 0.01));
    });

    testWidgets('two fingers apart zoom in, together zoom out', (tester) async {
      final h = _Harness();
      await _pump(tester, h);
      const centre = Offset(195, 450);

      final a = await tester.startGesture(centre - const Offset(40, 0));
      final b = await tester.startGesture(centre + const Offset(40, 0));
      await a.moveTo(centre - const Offset(80, 0));
      await b.moveTo(centre + const Offset(80, 0));
      await tester.pump();
      expect(h.vm.zoomPercent, closeTo(200, 1));
      expect(find.text('200%'), findsOneWidget);
      await a.up();
      await b.up();
      await tester.pump();

      final c = await tester.startGesture(centre - const Offset(80, 0));
      final d = await tester.startGesture(centre + const Offset(80, 0));
      await c.moveTo(centre - const Offset(20, 0));
      await d.moveTo(centre + const Offset(20, 0));
      await tester.pump();
      // 200% x 40/160 would be 50%: kept at the 80% floor.
      expect(h.vm.zoomPercent, 80);
      await c.up();
      await d.up();
      await tester.pump();
    });

    testWidgets('one finger does not change the zoom', (tester) async {
      final h = _Harness();
      await _pump(tester, h);
      final finger = await tester.startGesture(const Offset(195, 450));
      await finger.moveTo(const Offset(195, 300));
      await finger.up();
      await tester.pump();
      expect(h.vm.zoomPercent, 100);
    });

    testWidgets('fullscreen fills the screen and keeps the zoom', (
      tester,
    ) async {
      final h = _Harness();
      await _pump(tester, h);
      await tester.tap(_label('Perbesar'));
      await tester.pump();

      final cardWidth = _sizeOf(tester, find.byType(Material).at(1)).width;
      expect(cardWidth, lessThan(390));

      await tester.tap(_label('Layar penuh'));
      await tester.pumpAndSettle();
      expect(h.vm.isFullscreen, isTrue);
      expect(find.text('120%'), findsOneWidget);
      expect(_label('Keluar dari layar penuh'), findsOneWidget);
      expect(_sizeOf(tester, find.byType(Material).at(1)).width, 390);

      await tester.tap(_label('Keluar dari layar penuh'));
      await tester.pumpAndSettle();
      expect(h.vm.isFullscreen, isFalse);
      expect(find.text('120%'), findsOneWidget);
    });

    testWidgets('the back button leaves fullscreen first, then closes', (
      tester,
    ) async {
      final h = _Harness();
      await _pump(tester, h);
      await tester.tap(_label('Layar penuh'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(h.vm.isFullscreen, isFalse);
      expect(find.text('Slip Gaji'), findsOneWidget);
      expect(find.byType(PayslipPreviewDialog), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(PayslipPreviewDialog), findsNothing);
    });

    testWidgets('"Tutup" and the header cross both close the preview', (
      tester,
    ) async {
      var h = _Harness();
      await _pump(tester, h);
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      expect(find.byType(PayslipPreviewDialog), findsNothing);

      h = _Harness();
      await _pump(tester, h);
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is FaIcon && w.icon == FontAwesomeIcons.xmark,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PayslipPreviewDialog), findsNothing);
    });

    testWidgets('Download saves the same bytes and shows a toast', (
      tester,
    ) async {
      final h = _Harness();
      await _pump(tester, h);

      await tester.tap(find.text('Download Slip Gaji'));
      await tester.pump();
      await tester.pump();

      expect(h.save.saved, hasLength(1));
      expect(h.save.saved.single.fileName, 'slip-gaji-2026-12.pdf');
      expect(h.save.saved.single.bytes, _bytes);
      expect(find.text('Slip gaji disimpan.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Slip gaji disimpan.'), findsNothing);
    });

    testWidgets('a failed save shows the fixed error toast', (tester) async {
      final h = _Harness();
      h.save.nextResult = const Result.error(PdfSaveException('x'));
      await _pump(tester, h);

      await tester.tap(find.text('Download Slip Gaji'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text('Slip gaji tidak dapat disimpan. Silakan coba lagi.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('a cancelled picker shows nothing', (tester) async {
      final h = _Harness();
      h.save.nextResult = const Result.ok(PdfSaveOutcome.cancelled);
      await _pump(tester, h);

      await tester.tap(find.text('Download Slip Gaji'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Slip gaji disimpan.'), findsNothing);
      expect(find.textContaining('tidak dapat disimpan'), findsNothing);
      expect(h.save.saved, hasLength(1));
    });

    testWidgets('the screen is protected while open and not after', (
      tester,
    ) async {
      final h = _Harness();
      await _pump(tester, h);
      expect(h.security.isSecure, isTrue);

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      expect(h.security.isSecure, isFalse);
      expect(h.security.calls, [true, false]);
      expect(h.render.session!.closed, isTrue);
    });

    testWidgets('the bytes are dropped when the preview closes', (
      tester,
    ) async {
      final h = _Harness();
      await _pump(tester, h);
      expect(h.vm.pageImage(0), isNotNull);

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      expect(h.vm.pageImage(0), isNull);
      expect(h.vm.canDownload, isFalse);
    });

    testWidgets('"not found" shows the reason, no Download and only Tutup', (
      tester,
    ) async {
      final h = _Harness(withDocument: false);
      await _pump(tester, h);

      expect(find.text('Slip gaji tidak ditemukan'), findsOneWidget);
      expect(find.text('Berkas slip gaji tidak dapat dibuka.'), findsOneWidget);
      expect(find.text('Download Slip Gaji'), findsNothing);
      expect(find.text('Tutup'), findsOneWidget);
      expect(find.text('100%'), findsNothing);
      expect(_label('Layar penuh'), findsNothing);
      // The card shrinks to its content.
      final cardHeight = _sizeOf(tester, find.byType(Material).at(1)).height;
      expect(cardHeight, lessThan(400));

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      expect(find.byType(PayslipPreviewDialog), findsNothing);
    });

    testWidgets('a file the renderer cannot open is "not found"', (
      tester,
    ) async {
      final h = _Harness();
      h.render.failOpen = true;
      await _pump(tester, h);
      expect(find.text('Slip gaji tidak ditemukan'), findsOneWidget);
      expect(find.text('Download Slip Gaji'), findsNothing);
    });

    testWidgets('buttons are at least 48 dp', (tester) async {
      final h = _Harness();
      await _pump(tester, h, size: const Size(320, 568), textScale: 1.3);

      for (final label in ['Perbesar', 'Perkecil', 'Layar penuh', 'Tutup']) {
        for (final element in _label(label).evaluate()) {
          final size = tester.getSize(
            find.byElementPredicate((e) => e == element),
          );
          expect(size.width, greaterThanOrEqualTo(48), reason: label);
          expect(size.height, greaterThanOrEqualTo(48), reason: label);
        }
      }
      expect(
        _sizeOf(
          tester,
          find.ancestor(of: find.text('100%'), matching: find.byType(InkWell)),
        ).height,
        greaterThanOrEqualTo(48),
      );
      for (final text in ['Download Slip Gaji', 'Tutup']) {
        final ink = find
            .ancestor(of: find.text(text), matching: find.byType(Ink))
            .first;
        expect(
          _sizeOf(tester, ink).height,
          greaterThanOrEqualTo(48),
          reason: text,
        );
      }
    });

    for (final size in [const Size(320, 568), const Size(360, 640)]) {
      for (final pages in [1, 3]) {
        testWidgets(
          'fits ${size.width.toInt()}x${size.height.toInt()} at text scale 1.3 with $pages page(s), also zoomed',
          (tester) async {
            final h = _Harness(pages: pages);
            await _pump(tester, h, size: size, textScale: 1.3);
            expect(tester.takeException(), isNull);
            expect(find.text('Download Slip Gaji'), findsOneWidget);
            expect(find.text('Tutup'), findsWidgets);
            // Every label is whole, not cut with "...".
            expect(_isCut(tester, 'Download Slip Gaji'), isFalse);
            expect(_isCut(tester, 'Tutup'), isFalse);

            for (var i = 0; i < 10; i++) {
              await tester.tap(_label('Perbesar'));
              await tester.pump();
            }
            expect(find.text('300%'), findsOneWidget);
            expect(tester.takeException(), isNull);

            await tester.tap(_label('Layar penuh'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }

      testWidgets(
        'loading and "not found" fit ${size.width.toInt()}x${size.height.toInt()} at text scale 1.3',
        (tester) async {
          final loading = _Harness();
          loading.render.holdOpen = Completer<void>();
          await _pump(
            tester,
            loading,
            size: size,
            textScale: 1.3,
            settle: false,
          );
          expect(tester.takeException(), isNull);
          loading.render.holdOpen!.complete();
          await tester.pumpAndSettle();

          final missing = _Harness(withDocument: false);
          await _pump(tester, missing, size: size, textScale: 1.3);
          expect(tester.takeException(), isNull);
          expect(find.text('Slip gaji tidak ditemukan'), findsOneWidget);
        },
      );
    }

    testWidgets('footer buttons sit side by side on a normal phone', (
      tester,
    ) async {
      final h = _Harness();
      await _pump(tester, h);
      final download = tester.getRect(find.text('Download Slip Gaji'));
      final close = tester.getRect(find.text('Tutup'));
      expect(download.center.dy, closeTo(close.center.dy, 1));
    });
  });
}
