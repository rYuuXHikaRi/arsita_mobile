import 'package:flutter/foundation.dart';

import '../../../data/repositories/leave/leave_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/leave.dart';
import '../../../utils/result.dart';
import '../../../utils/wib_time.dart';
import '../../core/strings/error_messages.dart';
import '../leave_strings.dart';

/// Active step inside the Pengajuan overlay.
enum LeaveStep { chooser, manual, form, history, detail }

/// ViewModel managing the Pengajuan flow (chooser, manual info, leave form,
/// history, and request detail/cancellation).
class LeaveViewModel extends ChangeNotifier {
  LeaveViewModel({
    required LeaveRepository leaveRepository,
    required ServerClock serverClock,
  }) : _leaveRepository = leaveRepository,
       _serverClock = serverClock {
    _selectedYear = currentWibYear;
  }

  static const int minFilterYear = 2020;

  final LeaveRepository _leaveRepository;
  final ServerClock _serverClock;

  bool _disposed = false;

  LeaveStep _step = LeaveStep.chooser;
  LeaveStep get step => _step;

  // Leave types (always from server, never hardcoded)
  List<String> _leaveTypes = const [];
  List<String> get leaveTypes => _leaveTypes;

  bool _isLoadingTypes = false;
  bool get isLoadingTypes => _isLoadingTypes;

  String? _typesError;
  String? get typesError => _typesError;

  // Form fields
  String? _selectedType;
  String? get selectedType => _selectedType;

  DateTime? _startDate;
  DateTime? get startDate => _startDate;

  DateTime? _endDate;
  DateTime? get endDate => _endDate;

  String _reason = '';
  String get reason => _reason;

  // Field validation errors
  String? _typeError;
  String? get typeError => _typeError;

  String? _startDateError;
  String? get startDateError => _startDateError;

  String? _endDateError;
  String? get endDateError => _endDateError;

  String? _reasonError;
  String? get reasonError => _reasonError;

  // Submission state
  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  String? _submitError;
  String? get submitError => _submitError;

  // History state
  late int _selectedYear;
  int get selectedYear => _selectedYear;

  int get currentWibYear => WibTime.toWibWall(_serverClock.now()).year;

  List<int> get yearOptions {
    final top = currentWibYear >= minFilterYear
        ? currentWibYear
        : minFilterYear;
    return [for (var y = top; y >= minFilterYear; y--) y];
  }

  List<LeaveRequest> _allRequests = const [];
  List<LeaveRequest> get allRequests => _allRequests;

  List<LeaveRequest> get filteredRequests {
    return _allRequests.where((r) {
      final year = _parseYear(r.startDate);
      return year == _selectedYear;
    }).toList();
  }

  bool _isLoadingHistory = false;
  bool get isLoadingHistory => _isLoadingHistory;

  String? _historyError;
  String? get historyError => _historyError;

  // Detail & cancel state
  LeaveRequest? _selectedRequest;
  LeaveRequest? get selectedRequest => _selectedRequest;

  bool _isCancelling = false;
  bool get isCancelling => _isCancelling;

  String? _cancelError;
  String? get cancelError => _cancelError;

  // One-shot toast message
  String? _toastMessage;
  String? get toastMessage => _toastMessage;

  String? consumeToast() {
    final msg = _toastMessage;
    _toastMessage = null;
    return msg;
  }

  int? _parseYear(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.isEmpty) return null;
    return int.tryParse(parts.first);
  }

  String _formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void openManual() {
    if (_disposed) return;
    _step = LeaveStep.manual;
    notifyListeners();
  }

  Future<void> openCutiForm() async {
    if (_disposed) return;
    _step = LeaveStep.form;
    _submitError = null;
    notifyListeners();
    if (_leaveTypes.isEmpty || _typesError != null) {
      await loadTypes();
    }
  }

  Future<void> openHistory() async {
    if (_disposed) return;
    _step = LeaveStep.history;
    _cancelError = null;
    notifyListeners();
    await loadHistory();
  }

  void backToForm() {
    if (_disposed) return;
    _step = LeaveStep.form;
    _submitError = null;
    notifyListeners();
    if (_leaveTypes.isEmpty || _typesError != null) {
      loadTypes();
    }
  }

  void openDetail(LeaveRequest request) {
    if (_disposed) return;
    _selectedRequest = request;
    _cancelError = null;
    _step = LeaveStep.detail;
    notifyListeners();
  }

  void backToHistory() {
    if (_disposed) return;
    _selectedRequest = null;
    _cancelError = null;
    _step = LeaveStep.history;
    notifyListeners();
  }

  void setYear(int? year) {
    if (_disposed || year == null || year == _selectedYear) return;
    _selectedYear = year;
    notifyListeners();
  }

  void setType(String? type) {
    if (_disposed || _isSubmitting) return;
    _selectedType = type;
    _typeError = null;
    _submitError = null;
    notifyListeners();
  }

  void setStartDate(DateTime date) {
    if (_disposed || _isSubmitting) return;
    final normalized = DateTime(date.year, date.month, date.day);
    _startDate = normalized;
    _startDateError = null;
    _submitError = null;
    if (_endDate != null && _endDate!.isBefore(normalized)) {
      _endDate = null;
    }
    notifyListeners();
  }

  void setEndDate(DateTime date) {
    if (_disposed || _isSubmitting) return;
    _endDate = DateTime(date.year, date.month, date.day);
    _endDateError = null;
    _submitError = null;
    notifyListeners();
  }

  void setReason(String value) {
    if (_disposed || _isSubmitting) return;
    _reason = value;
    if (_reasonError != null && value.trim().isNotEmpty) {
      _reasonError = null;
    }
    _submitError = null;
    notifyListeners();
  }

  Future<void> loadTypes() async {
    if (_disposed || _isLoadingTypes) return;
    _isLoadingTypes = true;
    _typesError = null;
    notifyListeners();

    final result = await _leaveRepository.types();
    if (_disposed) return;

    _isLoadingTypes = false;
    switch (result) {
      case Ok<List<String>>(:final value):
        _leaveTypes = value;
        if (_selectedType != null && !value.contains(_selectedType)) {
          _selectedType = null;
        }
      case Error<List<String>>(:final error):
        _typesError = error is ApiException
            ? ErrorMessages.forException(error)
            : ErrorMessages.generic;
    }
    notifyListeners();
  }

  Future<void> loadHistory() async {
    if (_disposed) return;
    _isLoadingHistory = true;
    _historyError = null;
    notifyListeners();

    final result = await _leaveRepository.list();
    if (_disposed) return;

    _isLoadingHistory = false;
    switch (result) {
      case Ok<List<LeaveRequest>>(:final value):
        _allRequests = value;
      case Error<List<LeaveRequest>>(:final error):
        _historyError = error is ApiException
            ? ErrorMessages.forException(error)
            : ErrorMessages.generic;
    }
    notifyListeners();
  }

  bool _validateForm() {
    String? typeErr;
    String? startErr;
    String? endErr;
    String? reasonErr;

    if (_selectedType == null || _selectedType!.trim().isEmpty) {
      typeErr = LeaveStrings.validationTypeRequired;
    }
    if (_startDate == null) {
      startErr = LeaveStrings.validationStartRequired;
    }
    if (_endDate == null) {
      endErr = LeaveStrings.validationEndRequired;
    } else if (_startDate != null && _endDate!.isBefore(_startDate!)) {
      endErr = LeaveStrings.validationEndBeforeStart;
    }
    if (_reason.trim().isEmpty) {
      reasonErr = LeaveStrings.validationReasonRequired;
    }

    _typeError = typeErr;
    _startDateError = startErr;
    _endDateError = endErr;
    _reasonError = reasonErr;

    return typeErr == null &&
        startErr == null &&
        endErr == null &&
        reasonErr == null;
  }

  Future<bool> submit() async {
    if (_disposed || _isSubmitting) return false;

    _submitError = null;
    if (!_validateForm()) {
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    notifyListeners();

    final submission = LeaveSubmission(
      type: _selectedType!,
      startDate: _formatIsoDate(_startDate!),
      endDate: _formatIsoDate(_endDate!),
      reason: _reason.trim(),
    );

    final result = await _leaveRepository.submit(submission);
    if (_disposed) return false;

    _isSubmitting = false;
    switch (result) {
      case Ok<LeaveSubmitResult>():
        _selectedYear = _startDate!.year >= minFilterYear
            ? _startDate!.year
            : currentWibYear;
        _selectedType = null;
        _startDate = null;
        _endDate = null;
        _reason = '';
        _typeError = null;
        _startDateError = null;
        _endDateError = null;
        _reasonError = null;
        _submitError = null;
        _toastMessage = LeaveStrings.submitSuccessToast;
        _step = LeaveStep.history;
        notifyListeners();
        await loadHistory();
        return true;

      case Error<LeaveSubmitResult>(:final error):
        if (error is ApiException && error.code == ApiErrorCode.timeout) {
          _submitError = LeaveStrings.submitTimeoutCheck;
          notifyListeners();
          await loadHistory();
        } else if (error is ApiException) {
          _submitError = ErrorMessages.forException(error);
          notifyListeners();
        } else {
          _submitError = ErrorMessages.generic;
          notifyListeners();
        }
        return false;
    }
  }

  Future<bool> cancelSelected() async {
    final target = _selectedRequest;
    if (_disposed || _isCancelling || target == null || !target.canCancel) {
      return false;
    }

    _isCancelling = true;
    _cancelError = null;
    notifyListeners();

    final result = await _leaveRepository.cancel(target.id);
    if (_disposed) return false;

    _isCancelling = false;
    switch (result) {
      case Ok<void>():
        _toastMessage = LeaveStrings.cancelSuccessToast;
        _selectedRequest = null;
        _cancelError = null;
        _step = LeaveStep.history;
        notifyListeners();
        await loadHistory();
        return true;

      case Error<void>(:final error):
        if (error is ApiException) {
          _cancelError = ErrorMessages.forException(error);
          notifyListeners();
          if (error.code == ApiErrorCode.leaveNotPending) {
            await loadHistory();
            if (_disposed) return false;
            final refreshed = _allRequests
                .where((r) => r.id == target.id)
                .firstOrNull;
            if (refreshed != null) {
              _selectedRequest = refreshed;
            }
            notifyListeners();
          }
        } else {
          _cancelError = ErrorMessages.generic;
          notifyListeners();
        }
        return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
