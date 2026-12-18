import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/repositories/pin/pin_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/pin_policy.dart';
import '../../../domain/models/profile_photo.dart';
import '../../../utils/result.dart';
import '../../core/strings/error_messages.dart';
import '../account_strings.dart';
import 'edit_profile_viewmodel.dart';

/// ViewModel for Reset PIN (`POST /v1/pin/change`).
///
/// Validates inputs per `scan.html:10804-10845`, sends `{old_pin, new_pin}`
/// once without persisting PINs, keeps the session on `OLD_PIN_MISMATCH`, and
/// honours `PIN_LIMIT` (`retry_after_seconds`) and server `VALIDATION_ERROR`.
class ResetPinViewModel extends ChangeNotifier {
  ResetPinViewModel({required PinRepository pinRepository})
    : _pinRepository = pinRepository {
    unawaited(loadPolicy());
  }

  final PinRepository _pinRepository;

  PinPolicy _policy = PinPolicy.fallback;

  /// Allowed length of the new PIN: what the server says, else 6 to 6.
  PinPolicy get policy => _policy;

  /// Reads the allowed PIN length. Any failure keeps the 6 to 6 fallback, so
  /// an older server never stops the form.
  Future<void> loadPolicy() async {
    final result = await _pinRepository.policy();
    if (_disposed) return;
    if (result case Ok<PinPolicy>(:final value) when value != _policy) {
      _policy = value;
      notifyListeners();
    }
  }

  final TextEditingController oldPinController = TextEditingController();
  final TextEditingController newPinController = TextEditingController();
  final TextEditingController confirmPinController = TextEditingController();

  static final RegExp _digitsOnly = RegExp(r'^\d+$');

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  String? _oldPinError;
  String? get oldPinError => _oldPinError;

  String? _newPinError;
  String? get newPinError => _newPinError;

  String? _confirmPinError;
  String? get confirmPinError => _confirmPinError;

  int _lockoutSecondsRemaining = 0;
  int get lockoutSecondsRemaining => _lockoutSecondsRemaining;

  bool get isLockedOut => _lockoutSecondsRemaining > 0;
  bool get canSubmit => !_isSubmitting && !isLockedOut;

  Timer? _lockoutTimer;
  bool _disposed = false;

  void clearFieldErrors() {
    if (_oldPinError == null &&
        _newPinError == null &&
        _confirmPinError == null) {
      return;
    }
    _oldPinError = null;
    _newPinError = null;
    _confirmPinError = null;
    notifyListeners();
  }

  Future<AccountFeedback> submit() async {
    if (_disposed || !canSubmit) {
      return AccountFeedback(
        isSuccess: false,
        title: AccountStrings.pinFailedTitle,
        message: ErrorMessages.forCode(
          ApiErrorCode.pinLimit,
          retryAfterSeconds: _lockoutSecondsRemaining,
        ),
      );
    }

    _oldPinError = null;
    _newPinError = null;
    _confirmPinError = null;

    final oldPin = oldPinController.text.trim();
    final newPin = newPinController.text.trim();
    final confirmPin = confirmPinController.text.trim();

    if (oldPin.isEmpty || newPin.isEmpty || confirmPin.isEmpty) {
      notifyListeners();
      return const AccountFeedback(
        isSuccess: false,
        title: AccountStrings.pinOopsTitle,
        message: AccountStrings.pinAllRequired,
      );
    }

    if (!_digitsOnly.hasMatch(oldPin) || !_digitsOnly.hasMatch(newPin)) {
      _newPinError = _digitsOnly.hasMatch(newPin)
          ? null
          : AccountStrings.pinDigitsOnly;
      _oldPinError = _digitsOnly.hasMatch(oldPin)
          ? null
          : AccountStrings.pinDigitsOnly;
      notifyListeners();
      return const AccountFeedback(
        isSuccess: false,
        title: AccountStrings.pinInvalidTitle,
        message: AccountStrings.pinDigitsOnly,
      );
    }

    if (newPin.length < _policy.minLength) {
      final message = AccountStrings.pinMinLength(_policy.minLength);
      _newPinError = message;
      notifyListeners();
      return AccountFeedback(
        isSuccess: false,
        title: AccountStrings.pinTooShortTitle,
        message: message,
      );
    }

    if (newPin.length > _policy.maxLength) {
      final message = AccountStrings.pinMaxLength(_policy.maxLength);
      _newPinError = message;
      notifyListeners();
      return AccountFeedback(
        isSuccess: false,
        title: AccountStrings.pinTooLongTitle,
        message: message,
      );
    }

    if (newPin != confirmPin) {
      _confirmPinError = AccountStrings.pinMismatch;
      notifyListeners();
      return const AccountFeedback(
        isSuccess: false,
        title: AccountStrings.pinMismatchTitle,
        message: AccountStrings.pinMismatch,
      );
    }

    _isSubmitting = true;
    notifyListeners();

    final result = await _pinRepository.changePin(
      oldPin: oldPin,
      newPin: newPin,
    );
    if (_disposed) {
      return const AccountFeedback(
        isSuccess: false,
        title: AccountStrings.pinFailedTitle,
        message: ErrorMessages.generic,
      );
    }

    _isSubmitting = false;
    switch (result) {
      case Ok<PinChangeResult>(:final value):
        _clearControllers();
        notifyListeners();
        return AccountFeedback(
          isSuccess: true,
          title: AccountStrings.successTitle,
          message: value.message.isEmpty
              ? AccountStrings.pinChangedDefault
              : value.message,
        );
      case Error<PinChangeResult>(:final error):
        final message = _applyApiError(error);
        notifyListeners();
        return AccountFeedback(
          isSuccess: false,
          title: AccountStrings.pinFailedTitle,
          message: message,
        );
    }
  }

  String _applyApiError(Exception error) {
    if (error is! ApiException) {
      return ErrorMessages.generic;
    }

    switch (error.code) {
      case ApiErrorCode.oldPinMismatch:
        final msg = ErrorMessages.forException(error);
        _oldPinError = msg;
        return msg;
      case ApiErrorCode.validationError:
        final msg = error.message.isNotEmpty
            ? error.message
            : ErrorMessages.forException(error);
        if (error.field == 'old_pin') {
          _oldPinError = msg;
        } else if (error.field == 'new_pin') {
          _newPinError = msg;
        }
        return msg;
      case ApiErrorCode.pinLimit:
        _startLockoutTimer(error.retryAfterSeconds ?? 60);
        return ErrorMessages.forException(error);
      default:
        return ErrorMessages.forException(error);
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
        timer.cancel();
      } else {
        _lockoutSecondsRemaining--;
      }
      notifyListeners();
    });
  }

  void _clearControllers() {
    oldPinController.clear();
    newPinController.clear();
    confirmPinController.clear();
  }

  @override
  void dispose() {
    _disposed = true;
    _lockoutTimer?.cancel();
    _clearControllers();
    oldPinController.dispose();
    newPinController.dispose();
    confirmPinController.dispose();
    super.dispose();
  }
}
