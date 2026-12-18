import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:arsita_mobile/data/services/pdf_render_service.dart';
import 'package:arsita_mobile/data/services/pdf_save_service.dart';
import 'package:arsita_mobile/data/services/screen_security_service.dart';
import 'package:arsita_mobile/utils/result.dart';

/// A valid 1 x 1 PNG, so `Image.memory` has something real to decode.
final Uint8List tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

/// [PdfRenderService] for tests: no platform, pages are [tinyPng].
class FakePdfRenderService extends PdfRenderService {
  FakePdfRenderService({this.pageCount = 1});

  int pageCount;

  /// Make `open` fail.
  bool failOpen = false;

  /// Page indexes (0-based) that fail to draw.
  final Set<int> failPages = {};

  /// When set, `open` waits for it (to look at the loading state).
  Completer<void>? holdOpen;

  /// When set, `renderPage` waits for it.
  Completer<void>? holdRender;

  final List<Uint8List> opened = [];
  FakePdfRenderSession? session;

  @override
  Future<Result<PdfRenderSession>> open(Uint8List bytes) async {
    opened.add(bytes);
    await holdOpen?.future;
    if (failOpen) return const Result.error(PdfRenderException('fake'));
    return Result.ok(session = FakePdfRenderSession(this));
  }
}

class FakePdfRenderSession extends PdfRenderSession {
  FakePdfRenderSession(this._service);

  final FakePdfRenderService _service;

  bool closed = false;
  final List<int> drawn = [];

  @override
  int get pageCount => _service.pageCount;

  @override
  Future<Result<Uint8List>> renderPage(int index) async {
    await _service.holdRender?.future;
    drawn.add(index);
    if (_service.failPages.contains(index)) {
      return const Result.error(PdfRenderException('fake'));
    }
    return Result.ok(tinyPng);
  }

  @override
  Future<void> close() async => closed = true;
}

/// [PdfSaveService] for tests.
class FakePdfSaveService extends PdfSaveService {
  Result<PdfSaveOutcome> nextResult = const Result.ok(PdfSaveOutcome.saved);

  /// When set, `save` waits for it.
  Completer<void>? hold;

  final List<({String fileName, Uint8List bytes})> saved = [];

  @override
  Future<Result<PdfSaveOutcome>> save({
    required String fileName,
    required Uint8List bytes,
  }) async {
    saved.add((fileName: fileName, bytes: bytes));
    await hold?.future;
    return nextResult;
  }
}

/// [ScreenSecurityService] for tests: remembers every call, in order.
class FakeScreenSecurityService extends ScreenSecurityService {
  final List<bool> calls = [];

  /// The protection as the phone would have it now.
  bool get isSecure => calls.isNotEmpty && calls.last;

  @override
  Future<bool> setSecure(bool secure) async {
    calls.add(secure);
    return true;
  }
}
