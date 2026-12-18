import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/payslip/payslip_repository.dart';
import '../../../data/repositories/profile/profile_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/payslip_document.dart';
import '../../../utils/result.dart';
import '../../../utils/wib_time.dart';
import '../../core/strings/app_strings.dart';
import '../../core/strings/error_messages.dart';
import '../payslip_preview_request.dart';
import '../payslip_strings.dart';

/// Current step of the Slip Gaji flow (`scan.html:8551-8650`).
enum PayslipStep { period, pin }

/// Alert emitted when a payslip request fails.
final class PayslipFeedback {
  const PayslipFeedback({
    required this.isError,
    required this.title,
    required this.message,
  });

  final bool isError;
  final String title;
  final String message;
}

/// ViewModel for Slip Gaji (period step + 6-digit PIN step). After a correct PIN
/// it fetches the PDF and hands it to the preview ([consumePreview]).
///
/// The PIN lives only in [_pin] during entry and is cleared after every
/// submission attempt, when returning to the period step, and on close/dispose.
class PayslipViewModel extends ChangeNotifier {
  PayslipViewModel({
    required PayslipRepository payslipRepository,
    required ProfileRepository profileRepository,
    DateTime Function()? nowProvider,
  }) : _payslipRepository = payslipRepository,
       _profileRepository = profileRepository {
    final now = WibTime.toWibWall(
      (nowProvider ?? () => DateTime.now().toUtc())(),
    );
    _month = now.month;
    _year = now.year;
    _profileRepository.addListener(_onProfileChanged);
  }

  static const int pinLength = 6;

  final PayslipRepository _payslipRepository;
  final ProfileRepository _profileRepository;

  PayslipStep _step = PayslipStep.period;
  PayslipStep get step => _step;

  late int _month;
  int get month => _month;

  late int _year;
  int get year => _year;

  String get nip => _profileRepository.profile?.nip ?? '';

  String get periodCode => PayslipStrings.formatPeriodCode(_year, _month);

  String get monthName => AppStrings.monthNames[_month - 1];

  String get periodDisplay => AppStrings.monthYear(_year, _month);

  String _pin = '';
  String get pin => _pin;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  String? _periodErrorMessage;
  String? get periodErrorMessage => _periodErrorMessage;

  String? _pinErrorMessage;
  String? get pinErrorMessage => _pinErrorMessage;

  int _lockoutSecondsRemaining = 0;
  int get lockoutSecondsRemaining => _lockoutSecondsRemaining;

  bool get isKeypadDisabled => _isSubmitting || _lockoutSecondsRemaining > 0;

  PayslipPreviewRequest? _pendingPreview;

  /// The preview to open now, once. The dialog moves to the preview route and
  /// the payslip bytes travel with it; this view model keeps no copy.
  PayslipPreviewRequest? consumePreview() {
    final request = _pendingPreview;
    _pendingPreview = null;
    return request;
  }

  PayslipFeedback? _pendingFeedback;
  PayslipFeedback? consumeFeedback() {
    final feedback = _pendingFeedback;
    _pendingFeedback = null;
    return feedback;
  }

  Timer? _lockoutTimer;
  int _attemptGeneration = 0;
  bool _disposed = false;

  void _onProfileChanged() {
    if (!_disposed) notifyListeners();
  }

  Future<void> initialize() async {
    if (_profileRepository.profile == null) {
      await _profileRepository.loadProfile();
    }
  }

  void setPeriod({required int month, required int year}) {
    if (month < 1 || month > 12) return;
    _month = month;
    _year = year;
    _periodErrorMessage = null;
    notifyListeners();
  }

  void proceedToPin() {
    if (_disposed || _isSubmitting) return;
    _forgetPin();
    _periodErrorMessage = null;
    _pinErrorMessage = null;
    _step = PayslipStep.pin;
    notifyListeners();
  }

  void backToPeriod() {
    if (_disposed) return;
    _forgetPin();
    _pinErrorMessage = null;
    _step = PayslipStep.period;
    notifyListeners();
  }

  void appendDigit(String digit) {
    if (_disposed || _step != PayslipStep.pin || isKeypadDisabled) return;
    if (digit.length != 1 ||
        digit.codeUnitAt(0) < 48 ||
        digit.codeUnitAt(0) > 57) {
      return;
    }
    if (_pin.length >= pinLength) return;

    _pin += digit;
    _pinErrorMessage = null;
    notifyListeners();

    if (_pin.length == pinLength) {
      unawaited(submitCurrentPin());
    }
  }

  void backspace() {
    if (_disposed ||
        _step != PayslipStep.pin ||
        isKeypadDisabled ||
        _pin.isEmpty) {
      return;
    }
    _pin = _pin.substring(0, _pin.length - 1);
    notifyListeners();
  }

  void clearPin() {
    if (_disposed ||
        _step != PayslipStep.pin ||
        isKeypadDisabled ||
        _pin.isEmpty) {
      return;
    }
    _pin = '';
    notifyListeners();
  }

  Future<void> submitCurrentPin() async {
    if (_disposed ||
        _step != PayslipStep.pin ||
        _isSubmitting ||
        _lockoutSecondsRemaining > 0 ||
        _pin.length != pinLength) {
      return;
    }

    final submittedPin = _pin;
    // Clear the in-memory PIN immediately so it never lingers across awaits.
    _pin = '';
    final generation = ++_attemptGeneration;
    _isSubmitting = true;
    _pinErrorMessage = null;
    notifyListeners();

    final period = periodCode;
    final result = await _payslipRepository.fetchDocument(
      period: period,
      pin: submittedPin,
    );
    if (_disposed || generation != _attemptGeneration) {
      _isSubmitting = false;
      return;
    }

    _isSubmitting = false;
    switch (result) {
      case Ok<PayslipDocument>(:final value):
        _step = PayslipStep.period;
        _pendingPreview = PayslipPreviewRequest(
          period: period,
          document: value,
        );
      case Error<PayslipDocument>(:final error):
        if (error is ApiException && _meansNoPayslip(error.code)) {
          // No payslip for that period, or an answer that is not one: the
          // preview says so.
          _step = PayslipStep.period;
          _pendingPreview = PayslipPreviewRequest(
            period: period,
            document: null,
          );
        } else {
          _applyError(error);
        }
    }
    notifyListeners();
  }

  void _applyError(Exception error) {
    final code = error is ApiException ? error.code : '';
    final message = error is ApiException
        ? ErrorMessages.forException(error)
        : ErrorMessages.generic;

    if (code == ApiErrorCode.invalidPin) {
      // Wrong PIN: stay on the PIN step, clear dots, never sign out.
      _pinErrorMessage = message;
      return;
    }

    if (code == ApiErrorCode.pinLimit) {
      final seconds = error is ApiException
          ? (error.retryAfterSeconds ?? 60)
          : 60;
      _startLockoutTimer(seconds);
      _pinErrorMessage = message;
      return;
    }

    // All other errors (SLIP_SCHEMA_PENDING, SLIP_UNAVAILABLE, PAYROLL_PENDING,
    // NIP_MISSING, SLIP_NOT_VERIFIED, SLIP_TYPE_UNSUPPORTED, READ_ONLY, ...):
    // return to period step and surface the error (scan.html:12735).
    _step = PayslipStep.period;
    _periodErrorMessage = message;
    _pendingFeedback = PayslipFeedback(
      isError: true,
      title: PayslipStrings.errorTitle,
      message: message,
    );
  }

  /// Codes after which the preview opens in its "not found" state instead of
  /// the error alert.
  static bool _meansNoPayslip(String code) =>
      code == ApiErrorCode.notADocument || code == ApiErrorCode.slipNotFound;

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

  void _forgetPin() {
    _pin = '';
    _attemptGeneration++;
  }

  @override
  void dispose() {
    _disposed = true;
    _pendingPreview = null;
    _forgetPin();
    _lockoutTimer?.cancel();
    _profileRepository.removeListener(_onProfileChanged);
    super.dispose();
  }
}
