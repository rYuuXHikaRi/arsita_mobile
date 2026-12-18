import 'package:arsita_mobile/data/services/device_signals_service.dart';
import 'package:arsita_mobile/data/services/pdf_render_service.dart';
import 'package:arsita_mobile/data/services/pdf_save_service.dart';
import 'package:arsita_mobile/data/services/screen_security_service.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(DeviceSignalsService.channelName);
  final calls = <MethodCall>[];

  void answer(Future<Object?> Function(MethodCall call)? handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          channel,
          handler == null
              ? null
              : (call) {
                  calls.add(call);
                  return handler(call);
                },
        );
  }

  setUp(calls.clear);
  tearDown(() => answer(null));

  group('MethodChannelPdfSaveService', () {
    final bytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2D, 1]);

    test('sends the file name and the bytes, and reports "saved"', () async {
      answer((_) async => 'saved');
      final result = await MethodChannelPdfSaveService().save(
        fileName: 'slip-gaji-2026-12.pdf',
        bytes: bytes,
      );
      expect((result as Ok<PdfSaveOutcome>).value, PdfSaveOutcome.saved);
      expect(calls.single.method, 'savePdf');
      expect(calls.single.arguments, {
        'fileName': 'slip-gaji-2026-12.pdf',
        'bytes': bytes,
      });
    });

    test('a closed picker is "cancelled", not an error', () async {
      answer((_) async => 'cancelled');
      final result = await MethodChannelPdfSaveService().save(
        fileName: 'a.pdf',
        bytes: bytes,
      );
      expect((result as Ok<PdfSaveOutcome>).value, PdfSaveOutcome.cancelled);
    });

    test('an unknown answer, a null and a platform error are errors', () async {
      for (final handler in <Future<Object?> Function(MethodCall)>[
        (_) async => 'something else',
        (_) async => null,
        (_) async => throw PlatformException(code: 'write_failed'),
      ]) {
        answer(handler);
        final result = await MethodChannelPdfSaveService().save(
          fileName: 'a.pdf',
          bytes: bytes,
        );
        expect(result, isA<Error<PdfSaveOutcome>>());
        expect((result as Error).error, isA<PdfSaveException>());
      }
    });

    test('a phone without the native side is an error', () async {
      answer(null);
      final result = await MethodChannelPdfSaveService().save(
        fileName: 'a.pdf',
        bytes: bytes,
      );
      expect(result, isA<Error<PdfSaveOutcome>>());
    });
  });

  group('MethodChannelScreenSecurityService', () {
    test('turns the protection on and off', () async {
      answer((_) async => true);
      final service = MethodChannelScreenSecurityService();
      expect(await service.setSecure(true), isTrue);
      expect(await service.setSecure(false), isTrue);
      expect(calls.map((c) => c.method), [
        'setSecureScreen',
        'setSecureScreen',
      ]);
      expect(calls.map((c) => c.arguments), [
        {'secure': true},
        {'secure': false},
      ]);
    });

    test('says false when the phone refuses or has no native side', () async {
      final service = MethodChannelScreenSecurityService();
      answer((_) async => false);
      expect(await service.setSecure(true), isFalse);
      answer((_) async => null);
      expect(await service.setSecure(true), isFalse);
      answer((_) async => throw PlatformException(code: 'x'));
      expect(await service.setSecure(true), isFalse);
      answer(null);
      expect(await service.setSecure(true), isFalse);
    });
  });

  group('PdfxRenderService', () {
    test(
      'clears leftovers before opening; a host without PDF support is an error',
      () async {
        answer((_) async => 0);
        final result = await PdfxRenderService().open(
          Uint8List.fromList([1, 2, 3]),
        );

        // No PDF support on the test host: an error result, never an exception.
        expect(result, isA<Error<PdfRenderSession>>());
        expect((result as Error).error, isA<PdfRenderException>());
        expect(calls.map((c) => c.method), ['clearPdfCache']);
      },
    );

    test(
      'a phone without the native side still returns an error, not a crash',
      () async {
        answer(null);
        final result = await PdfxRenderService().open(Uint8List.fromList([1]));
        expect(result, isA<Error<PdfRenderSession>>());
      },
    );
  });
}
