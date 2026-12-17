import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'device_signals_service.dart';

/// Plays distinct audible tones and haptic patterns for scan events (Decision D3).
abstract class ScanFeedbackService {
  const ScanFeedbackService();

  /// Short tactile tap when a QR code is first decoded.
  Future<void> onQrRecognized();

  /// Positive tone + single medium haptic pulse on successful scan.
  Future<void> onSuccess();

  /// Negative tone + double heavy haptic pulse on scan/location/camera error.
  Future<void> onError();
}

/// Platform-backed [ScanFeedbackService] using Android `ToneGenerator` over the
/// existing `MethodChannel` plus distinct [HapticFeedback] patterns.
class MethodChannelScanFeedbackService extends ScanFeedbackService {
  MethodChannelScanFeedbackService({
    MethodChannel? channel,
    TargetPlatform? platform,
    Duration errorHapticGap = const Duration(milliseconds: 110),
  }) : _channel =
           channel ?? const MethodChannel(DeviceSignalsService.channelName),
       _platform = platform,
       _errorHapticGap = errorHapticGap;

  static const String playScanToneMethod = 'playScanTone';
  static const String toneKindSuccess = 'success';
  static const String toneKindError = 'error';

  final MethodChannel _channel;
  final TargetPlatform? _platform;
  final Duration _errorHapticGap;

  @override
  Future<void> onQrRecognized() async {
    try {
      await HapticFeedback.lightImpact();
    } on MissingPluginException {
      // Ignore on unsupported embedders.
    } on PlatformException {
      // Ignore haptic failures.
    }
  }

  @override
  Future<void> onSuccess() async {
    await _invokeTone(toneKindSuccess);
    try {
      await HapticFeedback.mediumImpact();
    } on MissingPluginException {
      // Ignore on unsupported embedders.
    } on PlatformException {
      // Ignore haptic failures.
    }
  }

  @override
  Future<void> onError() async {
    await _invokeTone(toneKindError);
    try {
      await HapticFeedback.heavyImpact();
      await Future<void>.delayed(_errorHapticGap);
      await HapticFeedback.heavyImpact();
    } on MissingPluginException {
      // Ignore on unsupported embedders.
    } on PlatformException {
      // Ignore haptic failures.
    }
  }

  Future<void> _invokeTone(String kind) async {
    final platform = _platform ?? defaultTargetPlatform;
    if (platform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<bool>(playScanToneMethod, <String, dynamic>{
        'kind': kind,
      });
    } on MissingPluginException {
      // Ignore in tests or embedders without MainActivity channel registration.
    } on PlatformException {
      // Ignore audio hardware failures.
    }
  }
}
