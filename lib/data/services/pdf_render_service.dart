import 'package:flutter/services.dart';
import 'package:pdfx/pdfx.dart';

import '../../utils/result.dart';
import 'device_signals_service.dart';

/// A PDF could not be opened or a page could not be drawn.
class PdfRenderException implements Exception {
  const PdfRenderException(this.reason);

  /// Short English reason for logs and tests. Never shown to the user and never
  /// carries file content.
  final String reason;

  @override
  String toString() => 'PdfRenderException($reason)';
}

/// Draws the pages of a PDF held in memory (the payslip).
///
/// Android's own `PdfRenderer` does the work through `pdfx`. One page is drawn
/// at a time.
abstract class PdfRenderService {
  const PdfRenderService();

  /// Opens [bytes]. An unreadable or empty PDF is an error.
  Future<Result<PdfRenderSession>> open(Uint8List bytes);
}

/// One open PDF. Close it when the preview closes.
abstract class PdfRenderSession {
  int get pageCount;

  /// PNG of page [index] (0-based), on a white background.
  Future<Result<Uint8List>> renderPage(int index);

  /// Releases the document and removes the temporary files the renderer made.
  Future<void> close();
}

/// [PdfRenderService] backed by `pdfx` 2.9.2 (`docs/compatibility.md`).
///
/// **Temporary files.** On Android `pdfx` copies the whole PDF into the app's
/// cache folder to open it and never deletes that copy. A payslip must not stay
/// on the phone, so every open and every close asks `MainActivity.kt`
/// (`clearPdfCache`) to remove those files (the PDF copy and any rendered page
/// image). The folder is private to the app.
class PdfxRenderService extends PdfRenderService {
  PdfxRenderService({MethodChannel? channel, this.maxRenderWidth = 2048})
    : _channel =
          channel ?? const MethodChannel(DeviceSignalsService.channelName);

  static const String clearPdfCacheMethod = 'clearPdfCache';

  /// Width in pixels every page is drawn at. Larger bitmaps run old phones out
  /// of memory (plan 06b); at 300% zoom the page is slightly soft, accepted.
  final int maxRenderWidth;

  final MethodChannel _channel;

  Future<void> _clearTraces() async {
    try {
      await _channel.invokeMethod<int>(clearPdfCacheMethod);
    } on MissingPluginException {
      // No native side (iOS, tests): nothing was written there.
    } on PlatformException {
      // Best effort. The next open and close try again.
    }
  }

  @override
  Future<Result<PdfRenderSession>> open(Uint8List bytes) async {
    // Also removes what a crashed earlier preview left behind.
    await _clearTraces();
    // `pdfx` reports an unsupported platform through a future nobody awaits,
    // which would escape as an unhandled error. Ask first.
    if (!await hasPdfSupport()) {
      return const Result.error(PdfRenderException('not supported'));
    }
    try {
      final document = await PdfDocument.openData(bytes);
      if (document.pagesCount < 1) {
        await document.close();
        await _clearTraces();
        return const Result.error(PdfRenderException('no pages'));
      }
      return Result.ok(_PdfxSession(document, maxRenderWidth, _clearTraces));
    } on Exception {
      await _clearTraces();
      return const Result.error(PdfRenderException('cannot open'));
    }
  }
}

class _PdfxSession extends PdfRenderSession {
  _PdfxSession(this._document, this._width, this._clearTraces);

  final PdfDocument _document;
  final int _width;
  final Future<void> Function() _clearTraces;
  bool _closed = false;

  @override
  int get pageCount => _document.pagesCount;

  @override
  Future<Result<Uint8List>> renderPage(int index) async {
    if (_closed || index < 0 || index >= pageCount) {
      return const Result.error(PdfRenderException('bad page'));
    }
    PdfPage? page;
    try {
      page = await _document.getPage(index + 1);
      final width = _width.toDouble();
      final height = width * page.height / page.width;
      final image = await page.render(
        width: width,
        height: height,
        format: PdfPageImageFormat.png,
        backgroundColor: '#FFFFFF',
      );
      if (image == null || image.bytes.isEmpty) {
        return const Result.error(PdfRenderException('empty page'));
      }
      return Result.ok(image.bytes);
    } on Exception {
      return const Result.error(PdfRenderException('cannot draw'));
    } finally {
      try {
        await page?.close();
      } on Exception {
        // The page is gone either way.
      }
    }
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    try {
      await _document.close();
    } on Exception {
      // Closing twice or after a failure is harmless.
    }
    await _clearTraces();
  }
}
