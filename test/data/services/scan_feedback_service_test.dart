import 'package:arsita_mobile/data/services/device_signals_service.dart';
import 'package:arsita_mobile/data/services/scan_feedback_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(DeviceSignalsService.channelName);

  late List<MethodCall> deviceCalls;
  late List<MethodCall> vibrateCalls;
  late List<MethodCall> platformCalls;
  late bool vibratorWorks;

  setUp(() {
    deviceCalls = <MethodCall>[];
    vibrateCalls = <MethodCall>[];
    platformCalls = <MethodCall>[];
    vibratorWorks = false;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == MethodChannelScanFeedbackService.vibrateMethod) {
            vibrateCalls.add(call);
            return vibratorWorks;
          }
          deviceCalls.add(call);
          return true;
        });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          platformCalls.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  group('MethodChannelScanFeedbackService', () {
    test('onSuccess plays success tone and medium haptic on Android', () async {
      final service = MethodChannelScanFeedbackService(
        platform: TargetPlatform.android,
      );

      await service.onSuccess();

      expect(deviceCalls, hasLength(1));
      expect(
        deviceCalls.single.method,
        MethodChannelScanFeedbackService.playScanToneMethod,
      );
      expect(deviceCalls.single.arguments, <String, dynamic>{
        'kind': MethodChannelScanFeedbackService.toneKindSuccess,
      });
      expect(
        platformCalls
            .where((c) => c.method == 'HapticFeedback.vibrate')
            .map((c) => c.arguments),
        ['HapticFeedbackType.mediumImpact'],
      );
    });

    test(
      'onError plays error tone and distinct double heavy haptic on Android',
      () async {
        final service = MethodChannelScanFeedbackService(
          platform: TargetPlatform.android,
          errorHapticGap: Duration.zero,
        );

        await service.onError();

        expect(deviceCalls, hasLength(1));
        expect(
          deviceCalls.single.method,
          MethodChannelScanFeedbackService.playScanToneMethod,
        );
        expect(deviceCalls.single.arguments, <String, dynamic>{
          'kind': MethodChannelScanFeedbackService.toneKindError,
        });
        expect(
          platformCalls
              .where((c) => c.method == 'HapticFeedback.vibrate')
              .map((c) => c.arguments),
          ['HapticFeedbackType.heavyImpact', 'HapticFeedbackType.heavyImpact'],
        );
      },
    );

    test('onQrRecognized triggers light haptic without tone', () async {
      final service = MethodChannelScanFeedbackService(
        platform: TargetPlatform.android,
      );

      await service.onQrRecognized();

      expect(deviceCalls, isEmpty);
      expect(
        platformCalls
            .where((c) => c.method == 'HapticFeedback.vibrate')
            .map((c) => c.arguments),
        ['HapticFeedbackType.lightImpact'],
      );
    });

    test(
      'uses the real vibrator and no HapticFeedback when it works',
      () async {
        vibratorWorks = true;
        final service = MethodChannelScanFeedbackService(
          platform: TargetPlatform.android,
          errorHapticGap: Duration.zero,
        );

        await service.onQrRecognized();
        await service.onSuccess();
        await service.onError();

        expect(vibrateCalls.map((c) => (c.arguments as Map)['kind']), [
          'tap',
          'success',
          'error',
        ]);
        expect(
          platformCalls.where((c) => c.method == 'HapticFeedback.vibrate'),
          isEmpty,
        );
      },
    );

    test(
      'falls back to HapticFeedback when the phone has no vibrator',
      () async {
        final service = MethodChannelScanFeedbackService(
          platform: TargetPlatform.android,
        );

        await service.onSuccess();

        expect(vibrateCalls, hasLength(1));
        expect(
          platformCalls
              .where((c) => c.method == 'HapticFeedback.vibrate')
              .map((c) => c.arguments),
          ['HapticFeedbackType.mediumImpact'],
        );
      },
    );

    test('skips MethodChannel on non-Android platforms', () async {
      final service = MethodChannelScanFeedbackService(
        platform: TargetPlatform.iOS,
      );

      await service.onSuccess();
      await service.onError();

      expect(deviceCalls, isEmpty);
      expect(vibrateCalls, isEmpty);
    });

    test('handles MissingPluginException gracefully', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);

      final service = MethodChannelScanFeedbackService(
        platform: TargetPlatform.android,
        errorHapticGap: Duration.zero,
      );

      await expectLater(service.onSuccess(), completes);
      await expectLater(service.onError(), completes);
    });
  });
}
