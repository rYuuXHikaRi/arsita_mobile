import 'dart:async';
import 'dart:typed_data';

import 'package:arsita_mobile/data/services/pdf_save_service.dart';
import 'package:arsita_mobile/domain/models/payslip_document.dart';
import 'package:arsita_mobile/ui/payslip/payslip_preview_request.dart';
import 'package:arsita_mobile/ui/payslip/view_models/payslip_preview_viewmodel.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_pdf_services.dart';

PayslipPreviewRequest _request({PayslipDocument? document, String? period}) =>
    PayslipPreviewRequest(
      period: period ?? '2026-12',
      document:
          document ??
          PayslipDocument(
            period: period ?? '2026-12',
            bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2D, 1, 2, 3]),
          ),
    );

void main() {
  late FakePdfRenderService render;
  late FakePdfSaveService save;
  late FakeScreenSecurityService security;

  setUp(() {
    render = FakePdfRenderService();
    save = FakePdfSaveService();
    security = FakeScreenSecurityService();
  });

  PayslipPreviewViewModel build({PayslipPreviewRequest? request}) {
    final vm = PayslipPreviewViewModel(
      request: request ?? _request(),
      renderService: render,
      saveService: save,
      screenSecurity: security,
    );
    addTearDown(() {
      try {
        vm.dispose();
      } on Object {
        // Already disposed by the test.
      }
    });
    return vm;
  }

  group('opening', () {
    test('starts loading, protects the screen, then shows the pages', () async {
      final hold = render.holdOpen = Completer<void>();
      final vm = build();
      expect(vm.phase, PayslipPreviewPhase.loading);

      final opening = vm.open();
      await Future<void>.delayed(Duration.zero);
      // The screen is protected before the renderer has even started.
      expect(security.calls, [true]);
      expect(vm.phase, PayslipPreviewPhase.loading);

      hold.complete();
      await opening;

      expect(vm.phase, PayslipPreviewPhase.ready);
      expect(vm.pageCount, 1);
      expect(vm.pageImage(0), tinyPng);
      expect(render.opened.single, _request().document!.bytes);
    });

    test('draws every page, one at a time, and tells the screen', () async {
      render.pageCount = 3;
      final vm = build();
      var notified = 0;
      vm.addListener(() => notified++);

      await vm.open();

      expect(vm.pageCount, 3);
      expect(render.session!.drawn, [0, 1, 2]);
      for (var i = 0; i < 3; i++) {
        expect(vm.pageImage(i), tinyPng);
        expect(vm.pageFailed(i), isFalse);
      }
      expect(notified, greaterThanOrEqualTo(3));
    });

    test('a later page that fails is marked, the others stay', () async {
      render
        ..pageCount = 3
        ..failPages.add(1);
      final vm = build();
      await vm.open();

      expect(vm.phase, PayslipPreviewPhase.ready);
      expect(vm.pageFailed(1), isTrue);
      expect(vm.pageImage(1), isNull);
      expect(vm.pageImage(2), tinyPng);
    });

    test('is "not found" when the API sent no payslip', () async {
      final vm = build(
        request: const PayslipPreviewRequest(period: '2026-12', document: null),
      );
      await vm.open();
      expect(vm.phase, PayslipPreviewPhase.notFound);
      expect(render.opened, isEmpty);
      expect(security.calls, isEmpty);
      expect(vm.canDownload, isFalse);
    });

    test('is "not found" when the renderer cannot open the file', () async {
      render.failOpen = true;
      final vm = build();
      await vm.open();
      expect(vm.phase, PayslipPreviewPhase.notFound);
      expect(vm.canDownload, isFalse);
    });

    test('is "not found" when the first page cannot be drawn', () async {
      render.failPages.add(0);
      final vm = build();
      await vm.open();
      expect(vm.phase, PayslipPreviewPhase.notFound);
      // Never a blank page.
      expect(vm.pageImage(0), isNull);
    });

    test('open twice draws once', () async {
      final vm = build();
      await vm.open();
      await vm.open();
      expect(render.opened, hasLength(1));
    });
  });

  group('period text', () {
    test('shows the month name', () {
      final vm = build();
      expect(vm.periodDisplay, 'Desember 2026');
      expect(vm.periodTitle, 'Periode Desember 2026');
    });

    test('a strange period is shown as it came', () {
      final vm = build(request: _request(period: 'abc'));
      expect(vm.periodDisplay, 'abc');
      expect(vm.periodTitle, 'abc');
    });
  });

  group('zoom', () {
    test('starts at 100 and moves by 20 between 80 and 300', () {
      final vm = build();
      expect(vm.zoomPercentLabel, 100);

      vm.zoomOut();
      expect(vm.zoomPercentLabel, 80);
      expect(vm.canZoomOut, isFalse);
      vm.zoomOut();
      expect(vm.zoomPercentLabel, 80);

      for (var i = 0; i < 20; i++) {
        vm.zoomIn();
      }
      expect(vm.zoomPercentLabel, 300);
      expect(vm.canZoomIn, isFalse);
      vm.zoomIn();
      expect(vm.zoomPercentLabel, 300);
    });

    test('reset goes back to 100', () {
      final vm = build()
        ..zoomIn()
        ..zoomIn()
        ..resetZoom();
      expect(vm.zoomPercentLabel, 100);
    });

    test('a pinch value is clamped and rounded for the label', () {
      final vm = build();
      vm.setZoom(137.4);
      expect(vm.zoomPercentLabel, 137);
      vm.setZoom(1000);
      expect(vm.zoomPercentLabel, 300);
      vm.setZoom(1);
      expect(vm.zoomPercentLabel, 80);
    });

    test('does not notify when nothing changed', () {
      final vm = build();
      var notified = 0;
      vm.addListener(() => notified++);
      vm.setZoom(100);
      vm.resetZoom();
      expect(notified, 0);
    });
  });

  group('fullscreen', () {
    test('toggles and keeps the zoom', () {
      final vm = build()..zoomIn();
      vm.toggleFullscreen();
      expect(vm.isFullscreen, isTrue);
      expect(vm.zoomPercentLabel, 120);
      vm.toggleFullscreen();
      expect(vm.isFullscreen, isFalse);
      expect(vm.zoomPercentLabel, 120);
    });

    test('exitFullscreen reports whether it did anything', () {
      final vm = build();
      expect(vm.exitFullscreen(), isFalse);
      vm.toggleFullscreen();
      expect(vm.exitFullscreen(), isTrue);
      expect(vm.isFullscreen, isFalse);
    });
  });

  group('download', () {
    test('saves the bytes already in memory under the period name', () async {
      final vm = build();
      await vm.open();

      await vm.download();

      expect(save.saved, hasLength(1));
      expect(save.saved.single.fileName, 'slip-gaji-2026-12.pdf');
      expect(save.saved.single.bytes, _request().document!.bytes);
      final message = vm.consumeMessage()!;
      expect(message.isError, isFalse);
      expect(message.text, 'Slip gaji disimpan.');
      expect(vm.consumeMessage(), isNull);
      expect(vm.isSaving, isFalse);
    });

    test('says nothing when the user cancels the picker', () async {
      save.nextResult = const Result.ok(PdfSaveOutcome.cancelled);
      final vm = build();
      await vm.open();
      await vm.download();
      expect(vm.consumeMessage(), isNull);
      expect(vm.isSaving, isFalse);
    });

    test('a failed save shows a fixed error text', () async {
      save.nextResult = const Result.error(PdfSaveException('platform error'));
      final vm = build();
      await vm.open();
      await vm.download();
      final message = vm.consumeMessage()!;
      expect(message.isError, isTrue);
      expect(
        message.text,
        'Slip gaji tidak dapat disimpan. Silakan coba lagi.',
      );
    });

    test('a second tap while saving is ignored', () async {
      final hold = save.hold = Completer<void>();
      final vm = build();
      await vm.open();

      final first = vm.download();
      expect(vm.isSaving, isTrue);
      expect(vm.canDownload, isFalse);
      await vm.download();
      expect(save.saved, hasLength(1));

      hold.complete();
      await first;
      expect(vm.isSaving, isFalse);
    });

    test('is not possible before the page is shown', () async {
      final vm = build();
      await vm.download();
      expect(save.saved, isEmpty);
    });
  });

  group('closing', () {
    test(
      'dispose removes the protection, closes the renderer, drops pages',
      () async {
        final vm = build();
        await vm.open();
        expect(security.isSecure, isTrue);
        final session = render.session!;

        vm.dispose();
        await Future<void>.delayed(Duration.zero);

        expect(security.calls, [true, false]);
        expect(security.isSecure, isFalse);
        expect(session.closed, isTrue);
        expect(vm.pageImage(0), isNull);
      },
    );

    test(
      'dispose while the renderer is still opening closes it afterwards',
      () async {
        final hold = render.holdOpen = Completer<void>();
        final vm = build();
        final opening = vm.open();
        await Future<void>.delayed(Duration.zero);

        vm.dispose();
        hold.complete();
        await opening;
        await Future<void>.delayed(Duration.zero);

        expect(render.session!.closed, isTrue);
        // On, then off again.
        expect(security.calls, [true, false]);
      },
    );

    test('a download finishing after dispose does nothing', () async {
      final hold = save.hold = Completer<void>();
      final vm = build();
      await vm.open();
      final saving = vm.download();

      vm.dispose();
      hold.complete();
      await saving;

      expect(vm.consumeMessage(), isNull);
    });

    test(
      'a preview that never opened a document never touches the screen flag',
      () {
        final vm = build(
          request: const PayslipPreviewRequest(
            period: '2026-12',
            document: null,
          ),
        )..dispose();
        expect(vm, isNotNull);
        expect(security.calls, isEmpty);
      },
    );
  });
}
