import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../../data/services/pdf_render_service.dart';
import '../../../data/services/pdf_save_service.dart';
import '../../../data/services/screen_security_service.dart';
import '../../../domain/models/payslip_document.dart';
import '../../../utils/result.dart';
import '../../core/strings/app_strings.dart';
import '../payslip_preview_request.dart';
import '../payslip_strings.dart';

/// What the preview is showing.
enum PayslipPreviewPhase { loading, ready, notFound }

/// A short note for the screen to show once (a toast).
final class PayslipPreviewMessage {
  const PayslipPreviewMessage({required this.isError, required this.text});

  final bool isError;
  final String text;
}

/// View model of the payslip preview (`Design/07-slip-gaji/preview.md`).
///
/// **Privacy.** The PDF bytes live only in this object. While the preview is
/// open the screen is protected from screenshots (`ScreenSecurityService`), the
/// protection is on before the first page is drawn, and [dispose] turns it off,
/// closes the renderer (which deletes its temporary files) and drops the
/// bytes. The PIN is never here: the request carries the document only. The
/// download saves these same bytes, so there is no second request.
class PayslipPreviewViewModel extends ChangeNotifier {
  PayslipPreviewViewModel({
    required PayslipPreviewRequest request,
    required PdfRenderService renderService,
    required PdfSaveService saveService,
    required ScreenSecurityService screenSecurity,
  }) : period = request.period,
       _document = request.document,
       _renderService = renderService,
       _saveService = saveService,
       _screenSecurity = screenSecurity;

  /// Zoom limits and step, in percent (plan 06b "80% to 300%, step 20%").
  static const double minZoom = 80;
  static const double maxZoom = 300;
  static const double zoomStep = 20;
  static const double defaultZoom = 100;

  /// Month shown, `YYYY-MM`.
  final String period;

  final PdfRenderService _renderService;
  final PdfSaveService _saveService;
  final ScreenSecurityService _screenSecurity;

  PayslipDocument? _document;
  PdfRenderSession? _session;
  bool _opened = false;
  bool _secureRequested = false;
  bool _disposed = false;

  PayslipPreviewPhase _phase = PayslipPreviewPhase.loading;
  PayslipPreviewPhase get phase => _phase;

  int _pageCount = 0;
  int get pageCount => _pageCount;

  final Map<int, Uint8List> _pageImages = {};
  final Set<int> _failedPages = {};

  /// PNG of page [index] (0-based), or `null` while it is being drawn.
  Uint8List? pageImage(int index) => _pageImages[index];

  /// True when page [index] could not be drawn.
  bool pageFailed(int index) => _failedPages.contains(index);

  double _zoom = defaultZoom;

  /// Current zoom, 80 to 300.
  double get zoomPercent => _zoom;

  /// The zoom as the whole number the screen shows.
  int get zoomPercentLabel => _zoom.round();

  bool get canZoomIn => _zoom < maxZoom;
  bool get canZoomOut => _zoom > minZoom;

  bool _fullscreen = false;
  bool get isFullscreen => _fullscreen;

  bool _saving = false;
  bool get isSaving => _saving;

  bool get canDownload =>
      _phase == PayslipPreviewPhase.ready && _document != null && !_saving;

  PayslipPreviewMessage? _message;
  PayslipPreviewMessage? consumeMessage() {
    final message = _message;
    _message = null;
    return message;
  }

  ({int year, int month})? get _parsedPeriod {
    final parts = period.split('-');
    if (parts.length != 2) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) return null;
    return (year: year, month: month);
  }

  /// "Desember 2026" for the header; falls back to the raw period.
  String get periodDisplay {
    final parsed = _parsedPeriod;
    return parsed == null
        ? period
        : AppStrings.monthYear(parsed.year, parsed.month);
  }

  /// Header sub-title, "Periode Desember 2026".
  String get periodTitle {
    final parsed = _parsedPeriod;
    return parsed == null
        ? period
        : PayslipStrings.previewPeriod(
            AppStrings.monthNames[parsed.month - 1],
            parsed.year,
          );
  }

  /// Opens the document: protects the screen, then draws the pages one by one
  /// (the renderer cannot draw two at once). Call once.
  Future<void> open() async {
    if (_opened || _disposed) return;
    _opened = true;

    final document = _document;
    if (document == null) {
      _phase = PayslipPreviewPhase.notFound;
      notifyListeners();
      return;
    }

    // On before the first page exists. A phone that refuses is not fatal.
    _secureRequested = true;
    await _screenSecurity.setSecure(true);
    if (_disposed) return;

    final opened = await _renderService.open(document.bytes);
    if (_disposed) {
      if (opened is Ok<PdfRenderSession>) await opened.value.close();
      return;
    }
    switch (opened) {
      case Error<PdfRenderSession>():
        _phase = PayslipPreviewPhase.notFound;
        notifyListeners();
        return;
      case Ok<PdfRenderSession>(:final value):
        _session = value;
        _pageCount = value.pageCount;
    }

    // Draw the first page before showing anything, so a broken file is
    // "not found" and never a blank screen.
    final first = await _draw(_session!, 0);
    if (_disposed) return;
    if (first == null) {
      _phase = PayslipPreviewPhase.notFound;
      notifyListeners();
      return;
    }
    _pageImages[0] = first;
    _phase = PayslipPreviewPhase.ready;
    notifyListeners();

    for (var index = 1; index < _pageCount; index++) {
      final image = await _draw(_session!, index);
      if (_disposed) return;
      if (image == null) {
        _failedPages.add(index);
      } else {
        _pageImages[index] = image;
      }
      notifyListeners();
    }
  }

  void zoomIn() => setZoom(_zoom + zoomStep);
  void zoomOut() => setZoom(_zoom - zoomStep);
  void resetZoom() => setZoom(defaultZoom);

  /// Sets the zoom (also from a pinch), kept between [minZoom] and [maxZoom].
  void setZoom(double percent) {
    if (_disposed) return;
    final next = percent.clamp(minZoom, maxZoom).toDouble();
    if (next == _zoom) return;
    _zoom = next;
    notifyListeners();
  }

  void toggleFullscreen() {
    if (_disposed) return;
    _fullscreen = !_fullscreen;
    notifyListeners();
  }

  /// Leaves fullscreen. Returns `true` when it was on (the back button then
  /// does not close the preview, as the web's Escape key).
  bool exitFullscreen() {
    if (_disposed || !_fullscreen) return false;
    _fullscreen = false;
    notifyListeners();
    return true;
  }

  /// Saves the payslip through the system file picker, from the bytes already
  /// in memory.
  Future<void> download() async {
    final document = _document;
    if (_disposed || document == null || !canDownload) return;
    _saving = true;
    notifyListeners();

    final result = await _saveService.save(
      fileName: PayslipStrings.fileName(period),
      bytes: document.bytes,
    );
    if (_disposed) return;

    _saving = false;
    switch (result) {
      case Ok<PdfSaveOutcome>(:final value):
        if (value == PdfSaveOutcome.saved) {
          _message = const PayslipPreviewMessage(
            isError: false,
            text: PayslipStrings.saved,
          );
        }
      case Error<PdfSaveOutcome>():
        _message = const PayslipPreviewMessage(
          isError: true,
          text: PayslipStrings.saveFailed,
        );
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    final session = _session;
    _session = null;
    if (session != null) unawaited(session.close());
    // Drop the payslip from memory.
    _document = null;
    _pageImages.clear();
    _failedPages.clear();
    if (_secureRequested) unawaited(_screenSecurity.setSecure(false));
    super.dispose();
  }
}

/// Draws one page; `null` when it failed.
Future<Uint8List?> _draw(PdfRenderSession session, int index) async {
  final result = await session.renderPage(index);
  return switch (result) {
    Ok<Uint8List>(:final value) => value,
    Error<Uint8List>() => null,
  };
}
