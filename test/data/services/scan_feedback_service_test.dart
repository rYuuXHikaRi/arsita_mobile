import 'package:arsita_mobile/data/services/device_signals_service.dart';
import 'package:arsita_mobile/data/services/scan_feedback_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(DeviceSignalsService.channelName);

  late List<MethodCall> deviceCalls;
  late List<MethodCall> platformCalls;

  setUp(() {
    deviceCalls = <MethodCall>[];
    platformCalls = <MethodCall>[];

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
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

    test('skips MethodChannel on non-Android platforms', () async {
      final service = MethodChannelScanFeedbackService(
        platform: TargetPlatform.iOS,
      );

      await service.onSuccess();
      await service.onError();

      expect(deviceCalls, isEmpty);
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
