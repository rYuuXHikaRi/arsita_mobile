import 'package:flutter/services.dart';

import 'device_signals_service.dart';

/// Blocks screenshots, screen recording and the recent-apps thumbnail while a
/// private page (the payslip preview) is open.
abstract class ScreenSecurityService {
  const ScreenSecurityService();

  /// Turns the protection on or off. Returns `true` when the phone confirmed.
  Future<bool> setSecure(bool secure);
}

/// [ScreenSecurityService] using `FLAG_SECURE` through `MainActivity.kt`.
class MethodChannelScreenSecurityService extends ScreenSecurityService {
  MethodChannelScreenSecurityService({MethodChannel? channel})
    : _channel =
          channel ?? const MethodChannel(DeviceSignalsService.channelName);

  static const String setSecureMethod = 'setSecureScreen';

  final MethodChannel _channel;

  @override
  Future<bool> setSecure(bool secure) async {
    try {
      final done = await _channel.invokeMethod<bool>(setSecureMethod, {
        'secure': secure,
      });
      return done ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
