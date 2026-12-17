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
  static const String vibrateMethod = 'vibrate';
  static const String toneKindSuccess = 'success';
  static const String toneKindError = 'error';
  static const String vibrateKindTap = 'tap';

  final MethodChannel _channel;
  final TargetPlatform? _platform;
  final Duration _errorHapticGap;

  bool get _isAndroid =>
      (_platform ?? defaultTargetPlatform) == TargetPlatform.android;

  @override
  Future<void> onQrRecognized() async {
    if (await _vibrate(vibrateKindTap)) return;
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
    if (await _vibrate(toneKindSuccess)) return;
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
    if (await _vibrate(toneKindError)) return;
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

  /// Runs the phone's real vibrator through `MainActivity`. Returns false when
  /// it did not vibrate, so the caller falls back to [HapticFeedback], which
  /// follows the phone's touch vibration setting and is often silent.
  Future<bool> _vibrate(String kind) async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>(vibrateMethod, <String, dynamic>{
            'kind': kind,
          }) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<void> _invokeTone(String kind) async {
    if (!_isAndroid) return;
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
