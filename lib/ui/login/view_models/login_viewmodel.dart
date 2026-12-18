import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/server_status/server_status_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/server_health.dart';
import '../../../utils/result.dart';
import '../../core/strings/error_messages.dart';
import '../login_strings.dart';

/// What the server checker found before the user types the PIN.
enum ServerCheckState { checking, ready, unreachable, readOnly }

/// ViewModel driving [LoginScreen] (6-digit PIN entry, error states, and PIN lockout countdown).
class LoginViewModel extends ChangeNotifier {
  LoginViewModel({
    required SessionRepository sessionRepository,
    ServerStatusRepository? serverStatusRepository,
  }) : _sessionRepository = sessionRepository,
       _serverStatusRepository = serverStatusRepository {
    _hydrateSessionLostReason();
    if (serverStatusRepository != null) unawaited(checkServer());
  }

  static const int pinLength = 6;

  final SessionRepository _sessionRepository;
  final ServerStatusRepository? _serverStatusRepository;

  ServerCheckState _serverState = ServerCheckState.ready;

  /// Result of the last server check. Stays `ready` when there is no checker.
  ServerCheckState get serverState => _serverState;

  /// Asks `GET /health` whether the server is reachable and accepts writes.
  /// Runs when the screen opens, on "Periksa Ulang" and after a login attempt
  /// that failed to reach the server. Never blocks the keypad: a wrong
  /// answer here must not stop someone from trying to sign in.
  Future<void> checkServer() async {
    final repository = _serverStatusRepository;
    if (repository == null || _disposed) return;
    _serverState = ServerCheckState.checking;
    notifyListeners();
    final result = await repository.check();
    if (_disposed) return;
    _serverState = switch (result) {
      Ok<ServerHealth>(:final value) =>
        value.writesEnabled
            ? ServerCheckState.ready
            : ServerCheckState.readOnly,
      Error<ServerHealth>() => ServerCheckState.unreachable,
    };
    notifyListeners();
  }

  String _pin = '';
  String get pin => _pin;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  bool _loginSuccess = false;
  bool get loginSuccess => _loginSuccess;

  String? _errorTitle;
  String? get errorTitle => _errorTitle;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _boundDeviceId;
  String? get boundDeviceId => _boundDeviceId;

  int _lockoutSecondsRemaining = 0;
  int get lockoutSecondsRemaining => _lockoutSecondsRemaining;

  bool get isKeypadDisabled => _isSubmitting || _lockoutSecondsRemaining > 0;

  Timer? _lockoutTimer;
  bool _disposed = false;

  void _hydrateSessionLostReason() {
    final reason = _sessionRepository.sessionLostReason;
    if (reason == null) return;
    _applyApiError(reason);
  }

  void appendDigit(String digit) {
    if (_disposed || isKeypadDisabled) return;
    if (digit.length != 1 ||
        digit.codeUnitAt(0) < 48 ||
        digit.codeUnitAt(0) > 57) {
      return;
    }
    if (_pin.length >= pinLength) return;

    _pin += digit;
    _loginSuccess = false;
    notifyListeners();

    if (_pin.length == pinLength) {
      unawaited(_submitCurrentPin());
    }
  }

  void backspace() {
    if (_disposed || isKeypadDisabled || _pin.isEmpty) return;
    _pin = _pin.substring(0, _pin.length - 1);
    notifyListeners();
  }

  void clearPin() {
    if (_disposed || isKeypadDisabled || _pin.isEmpty) return;
    _pin = '';
    notifyListeners();
  }

  Future<void> _submitCurrentPin() async {
    if (_disposed || _isSubmitting || _pin.length != pinLength) return;

    _isSubmitting = true;
    _errorTitle = null;
    _errorMessage = null;
    _boundDeviceId = null;
    _loginSuccess = false;
    notifyListeners();

    final submitted = _pin;
    final result = await _sessionRepository.loginWithPin(submitted);
    if (_disposed) return;

    _isSubmitting = false;
    switch (result) {
      case Ok<void>():
        _pin = '';
        _loginSuccess = true;
        _sessionRepository.clearSessionLostReason();
      case Error<void>(:final error):
        _pin = '';
        if (error is ApiException) {
          _applyApiError(error);
          if (error.isNetworkFailure) unawaited(checkServer());
        } else {
          _errorTitle = LoginStrings.errorTitleDefault;
          _errorMessage = ErrorMessages.generic;
        }
    }
    notifyListeners();
  }

  void _applyApiError(ApiException error) {
    switch (error.code) {
      case ApiErrorCode.invalidPin:
        _errorTitle = LoginStrings.errorTitleDefault;
        _errorMessage = ErrorMessages.forException(error);
      case ApiErrorCode.pinLimit:
        final seconds =
            (error.retryAfterSeconds != null && error.retryAfterSeconds! > 0)
            ? error.retryAfterSeconds!
            : 60;
        _startLockoutTimer(seconds);
        _errorTitle = LoginStrings.errorTitlePinLimit;
        _errorMessage = ErrorMessages.forCode(
          ApiErrorCode.pinLimit,
          retryAfterSeconds: _lockoutSecondsRemaining,
        );
      case ApiErrorCode.deviceMismatch:
        _errorTitle = LoginStrings.errorTitleDeviceMismatch;
        _errorMessage = ErrorMessages.forException(error);
        _boundDeviceId = _sessionRepository.deviceId;
      case ApiErrorCode.sessionExpired:
        _errorTitle = LoginStrings.errorTitleSessionExpired;
        _errorMessage = ErrorMessages.forException(error);
      default:
        _errorTitle = LoginStrings.errorTitleDefault;
        _errorMessage = ErrorMessages.forException(error);
    }
  }

  void _startLockoutTimer(int seconds) {
    _lockoutTimer?.cancel();
    _lockoutSecondsRemaining = seconds > 0 ? seconds : 0;
    if (_lockoutSecondsRemaining == 0) return;

    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_disposed) {
        timer.cancel();
        return;
      }
      if (_lockoutSecondsRemaining <= 1) {
        _lockoutSecondsRemaining = 0;
        _errorTitle = null;
        _errorMessage = null;
        timer.cancel();
      } else {
        _lockoutSecondsRemaining--;
        _errorMessage = ErrorMessages.forCode(
          ApiErrorCode.pinLimit,
          retryAfterSeconds: _lockoutSecondsRemaining,
        );
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _lockoutTimer?.cancel();
    super.dispose();
  }
}
