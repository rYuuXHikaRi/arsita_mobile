import 'package:flutter/foundation.dart';

import '../../../data/repositories/simrs/simrs_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/simrs_access.dart';
import '../../../utils/result.dart';
import '../../core/strings/error_messages.dart';
import '../account_strings.dart';
import 'edit_profile_viewmodel.dart';

/// ViewModel for Akses SIMRS (`scan_simrs.html`, `Design/05-akun/akses-simrs/*`).
class SimrsAccessViewModel extends ChangeNotifier {
  SimrsAccessViewModel({required SimrsRepository simrsRepository})
    : _simrsRepository = simrsRepository;

  final SimrsRepository _simrsRepository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isBusy = false;
  bool get isBusy => _isBusy;

  bool _hasAttempted = false;
  bool get hasAttempted => _hasAttempted;

  SimrsAccessInfo? _info;
  SimrsAccessInfo? get info => _info;

  String _statusMessage = AccountStrings.simrsChecking;
  String get statusMessage => _statusMessage;

  String _eligibilityNote = AccountStrings.simrsPreparing;
  String get eligibilityNote => _eligibilityNote;

  bool get canScan => !_isLoading && !_isBusy && (_info?.eligible ?? false);
  bool get isDemoMode => _simrsRepository.isDemoMode;

  String get primaryButtonLabel => _hasAttempted
      ? AccountStrings.simrsScanAgain
      : AccountStrings.simrsStartScan;

  bool _disposed = false;

  Future<void> loadAccess() async {
    if (_disposed || _isLoading) return;
    _isLoading = true;
    _statusMessage = AccountStrings.simrsChecking;
    _eligibilityNote = AccountStrings.simrsPreparing;
    notifyListeners();

    final result = await _simrsRepository.fetchAccessInfo();
    if (_disposed) return;

    _isLoading = false;
    switch (result) {
      case Ok<SimrsAccessInfo>(:final value):
        _info = value;
        if (value.eligible) {
          _statusMessage = AccountStrings.simrsReadyNotice;
          _eligibilityNote = value.eligibilityMessage.isNotEmpty
              ? value.eligibilityMessage
              : AccountStrings.simrsReadyNotice;
        } else {
          final msg = value.eligibilityMessage.isNotEmpty
              ? value.eligibilityMessage
              : AccountStrings.simrsPendingNotice;
          _statusMessage = msg;
          _eligibilityNote = msg;
        }
      case Error<SimrsAccessInfo>(:final error):
        _info = null;
        final msg = error is ApiException
            ? ErrorMessages.forException(error)
            : ErrorMessages.generic;
        _statusMessage = msg;
        _eligibilityNote = msg;
    }
    notifyListeners();
  }

  Future<AccountFeedback> startScan() async {
    if (_disposed || !canScan) {
      return const AccountFeedback(
        isSuccess: false,
        title: AccountStrings.simrsTitle,
        message: AccountStrings.simrsPendingNotice,
      );
    }
    _isBusy = true;
    _hasAttempted = true;
    notifyListeners();

    final result = await _simrsRepository.runReservedAction();
    if (_disposed) {
      return const AccountFeedback(
        isSuccess: false,
        title: AccountStrings.simrsTitle,
        message: AccountStrings.simrsPendingNotice,
      );
    }

    _isBusy = false;
    switch (result) {
      case Ok<String>(:final value):
        _statusMessage = value;
        notifyListeners();
        return AccountFeedback(
          isSuccess: true,
          title: AccountStrings.simrsApprovedTitle,
          message: value,
        );
      case Error<String>(:final error):
        final message = _simrsRepository.isDemoMode
            ? (error is ApiException
                  ? error.message
                  : AccountStrings.simrsDemoFailed)
            : AccountStrings.simrsPendingNotice;
        _statusMessage = message;
        notifyListeners();
        return AccountFeedback(
          isSuccess: false,
          title: AccountStrings.simrsTitle,
          message: message,
        );
    }
  }

  Future<AccountFeedback> openHistory() async {
    if (_simrsRepository.isDemoMode) {
      final result = await _simrsRepository.runReservedAction();
      return switch (result) {
        Ok<String>(:final value) => AccountFeedback(
          isSuccess: true,
          title: AccountStrings.simrsHistoryTitle,
          message: value,
        ),
        Error<String>(:final error) => AccountFeedback(
          isSuccess: false,
          title: AccountStrings.simrsHistoryTitle,
          message: error is ApiException
              ? error.message
              : AccountStrings.simrsDemoFailed,
        ),
      };
    }

    return const AccountFeedback(
      isSuccess: false,
      title: AccountStrings.simrsHistoryTitle,
      message: AccountStrings.simrsPendingNotice,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
