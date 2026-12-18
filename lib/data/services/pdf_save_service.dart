import 'package:flutter/services.dart';

import '../../utils/result.dart';
import 'device_signals_service.dart';

/// What happened when the user was asked where to save a file.
enum PdfSaveOutcome {
  /// The bytes were written to the file the user picked.
  saved,

  /// The user closed the file picker without choosing.
  cancelled,
}

/// The phone could not write the file.
class PdfSaveException implements Exception {
  const PdfSaveException(this.reason);

  /// Short English reason for logs and tests; never file content.
  final String reason;

  @override
  String toString() => 'PdfSaveException($reason)';
}

/// Saves a PDF through the system file picker.
abstract class PdfSaveService {
  const PdfSaveService();

  /// Opens the picker with [fileName] suggested and writes [bytes] to the
  /// chosen place. Nothing is written without the user's choice.
  Future<Result<PdfSaveOutcome>> save({
    required String fileName,
    required Uint8List bytes,
  });
}

/// [PdfSaveService] using `ACTION_CREATE_DOCUMENT` (Storage Access Framework,
/// API 19 and up) in `MainActivity.kt`. It needs no storage permission and the
/// app never sees a path.
class MethodChannelPdfSaveService extends PdfSaveService {
  MethodChannelPdfSaveService({MethodChannel? channel})
    : _channel =
          channel ?? const MethodChannel(DeviceSignalsService.channelName);

  static const String saveMethod = 'savePdf';
  static const String savedAnswer = 'saved';
  static const String cancelledAnswer = 'cancelled';

  final MethodChannel _channel;

  @override
  Future<Result<PdfSaveOutcome>> save({
    required String fileName,
    required Uint8List bytes,
  }) async {
    try {
      final answer = await _channel.invokeMethod<String>(saveMethod, {
        'fileName': fileName,
        'bytes': bytes,
      });
      return switch (answer) {
        savedAnswer => const Result.ok(PdfSaveOutcome.saved),
        cancelledAnswer => const Result.ok(PdfSaveOutcome.cancelled),
        _ => const Result.error(PdfSaveException('unexpected answer')),
      };
    } on MissingPluginException {
      return const Result.error(PdfSaveException('not supported'));
    } on PlatformException {
      return const Result.error(PdfSaveException('platform error'));
    }
  }
}
