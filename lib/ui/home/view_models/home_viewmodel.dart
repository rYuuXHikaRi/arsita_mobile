import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/attendance/attendance_repository.dart';
import '../../../data/repositories/profile/profile_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/attendance.dart';
import '../../../utils/result.dart';
import '../../../utils/wib_time.dart';
import '../../scan/view_models/scan_viewmodel.dart';
import '../daily_quotes.dart';
import '../home_strings.dart';

enum HomeScanButtonMode { ready, retry, cooldown, complete }

enum HomeStatusKind {
  idle,
  processing,
  success,
  locationError,
  deviceError,
  otherError,
  stopped,
  cooldown,
}

/// ViewModel driving the attendance home screen (`Beranda`).
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required AttendanceRepository attendanceRepository,
    required ProfileRepository profileRepository,
    required SessionRepository sessionRepository,
    required ServerClock serverClock,
    bool Function(DateTime instant)? isHolidayLookup,
  }) : _attendanceRepository = attendanceRepository,
       _profileRepository = profileRepository,
       _sessionRepository = sessionRepository,
       _serverClock = serverClock,
       _isHolidayLookup = isHolidayLookup;

  final AttendanceRepository _attendanceRepository;
  final ProfileRepository _profileRepository;
  final SessionRepository _sessionRepository;
  final ServerClock _serverClock;
  final bool Function(DateTime instant)? _isHolidayLookup;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isOffline = false;
  bool get isOffline => _isOffline || _sessionRepository.isOfflineNotice;

  TodayScheduleStatus? _todayStatus;
  TodayScheduleStatus? get todayStatus => _todayStatus;

  String? _jamMasuk;
  String? get jamMasuk => _jamMasuk;

  String? _jamPulang;
  String? get jamPulang => _jamPulang;

  DateTime? _jamMasukInstant;
  DateTime? get jamMasukInstant => _jamMasukInstant;

  String? _nightShiftStartDate;
  String? get nightShiftStartDate => _nightShiftStartDate;

  int _cooldownSeconds = 0;
  int get cooldownSeconds => _cooldownSeconds;

  HomeStatusKind _statusKind = HomeStatusKind.idle;
  HomeStatusKind get statusKind => _statusKind;

  String _statusMessage = HomeStrings.statusIdleMessage;
  String get statusMessage => _statusMessage;

  String _statusHint = HomeStrings.statusIdleHint;
  String get statusHint => _statusHint;

  bool _showStatusCard = true;
  bool get showStatusCard => _showStatusCard;

  bool _hadFailedOrStoppedAttempt = false;
  Timer? _cooldownTimer;
  Timer? _hideCardTimer;
  bool _disposed = false;

  bool get isCompleteOneShift {
    final today = _todayStatus;
    if (today == null) return false;
    return today.status == TodayAttendanceStatus.sudahPulang &&
        today.shifts.length <= 1;
  }

  HomeScanButtonMode get scanButtonMode {
    if (_cooldownSeconds > 0) return HomeScanButtonMode.cooldown;
    if (isCompleteOneShift) return HomeScanButtonMode.complete;
    if (_hadFailedOrStoppedAttempt) return HomeScanButtonMode.retry;
    return HomeScanButtonMode.ready;
  }

  bool get showDailyQuote {
    final today = _todayStatus;
    if (today == null) return false;
    return today.status != TodayAttendanceStatus.belum || _jamMasuk != null;
  }

  DailyQuoteEntry? get dailyQuote {
    if (!showDailyQuote) return null;
    final today = _todayStatus;
    final firstShift = (today != null && today.shifts.isNotEmpty)
        ? today.shifts.first
        : null;
    final now = _serverClock.now();
    return DailyQuotes.forContext(
      nowInstant: now,
      userName: _profileRepository.profile?.name ?? HomeStrings.defaultUserName,
      shiftNumber: firstShift?.shift,
      checkedOut: today?.status == TodayAttendanceStatus.sudahPulang,
      checkInTime: _jamMasukInstant,
      scheduledStart: firstShift?.start,
      isHoliday: _isHolidayLookup?.call(now) ?? false,
    );
  }

  /// Loads today's schedule status, recent history (including yesterday for night shifts), and profile.
  Future<void> load({bool preserveStatusBanner = false}) async {
    if (_disposed) return;
    _isLoading = _todayStatus == null;
    _errorMessage = null;
    notifyListeners();

    await _profileRepository.loadProfile();
    if (_disposed) return;

    final now = _serverClock.now();
    final todayIso = WibTime.formatIsoDate(now);
    final yesterdayIso = WibTime.formatIsoDate(
      now.subtract(const Duration(days: 1)),
    );

    final results = await Future.wait([
      _attendanceRepository.today(),
      _attendanceRepository.history(
        from: yesterdayIso,
        to: todayIso,
        perPage: 50,
      ),
    ]);
    if (_disposed) return;

    final todayResult = results[0] as Result<TodayScheduleStatus>;
    final historyResult = results[1] as Result<List<AttendanceHistoryRecord>>;

    _isLoading = false;

    switch (todayResult) {
      case Error<TodayScheduleStatus>(:final error):
        if (error is ApiException && error.isNetworkFailure) {
          _isOffline = true;
          _errorMessage = error.message;
        } else if (error is ApiException) {
          _isOffline = false;
          _errorMessage = error.message;
        } else {
          _errorMessage = HomeStrings.loadAttendanceError;
        }
        notifyListeners();
        return;
      case Ok<TodayScheduleStatus>(:final value):
        _isOffline = false;
        _todayStatus = value;
        _computeTiles(
          today: value,
          records: historyResult is Ok<List<AttendanceHistoryRecord>>
              ? historyResult.value
              : const [],
        );
        if (!preserveStatusBanner) {
          if (isCompleteOneShift) {
            _showStatusCard = false;
          } else {
            _resetStatusCardToIdle();
          }
        }
    }

    notifyListeners();
  }

  void _computeTiles({
    required TodayScheduleStatus today,
    required List<AttendanceHistoryRecord> records,
  }) {
    final openSince = today.openSince;
    String? nightStart;
    if (openSince != null) {
      final openDate = WibTime.formatIsoDate(openSince);
      if (openDate != today.scheduleDate) {
        nightStart = openDate;
      }
    }
    _nightShiftStartDate = nightStart;

    // Sort chronologically (oldest first) for pairing.
    final sorted = List<AttendanceHistoryRecord>.from(records)
      ..sort((a, b) => a.scannedAt.compareTo(b.scannedAt));

    final todayRecords = sorted
        .where((r) => WibTime.formatIsoDate(r.scannedAt) == today.scheduleDate)
        .toList();

    DateTime? masukInstant;
    String? masuk;
    String? pulang;

    if (nightStart != null && openSince != null) {
      masukInstant = openSince;
      masuk = WibTime.formatTime(openSince);
      final afterOpen = sorted.where(
        (r) => r.isCheckOut && r.scannedAt.isAfter(openSince),
      );
      if (afterOpen.isNotEmpty) {
        pulang = WibTime.formatTime(afterOpen.last.scannedAt);
      }
    } else {
      final checkIns = todayRecords.where((r) => r.isCheckIn).toList();
      final checkOuts = todayRecords.where((r) => r.isCheckOut).toList();

      if (today.status == TodayAttendanceStatus.sudahMasuk &&
          openSince != null) {
        masukInstant = openSince;
        masuk = WibTime.formatTime(openSince);
        pulang = null;
      } else if (checkIns.isNotEmpty) {
        masukInstant = today.shifts.length > 1
            ? checkIns.last.scannedAt
            : checkIns.first.scannedAt;
        masuk = WibTime.formatTime(masukInstant);
        if (checkOuts.isNotEmpty) {
          pulang = WibTime.formatTime(checkOuts.last.scannedAt);
        }
      } else if (checkOuts.isNotEmpty) {
        // Cross-midnight checkout on a shift closed today where yesterday's entry is in sorted.
        final yesterdayCheckIns = sorted.where((r) => r.isCheckIn).toList();
        if (yesterdayCheckIns.isNotEmpty &&
            yesterdayCheckIns.last.scannedAt.isBefore(
              checkOuts.last.scannedAt,
            )) {
          masukInstant = yesterdayCheckIns.last.scannedAt;
          masuk = WibTime.formatTime(masukInstant);
        }
        pulang = WibTime.formatTime(checkOuts.last.scannedAt);
      }
    }

    _jamMasukInstant = masukInstant;
    _jamMasuk = masuk;
    _jamPulang = pulang;
  }

  /// Processes the outcome returned from [ScanScreen], refreshes home, and updates button/card states.
  Future<void> handleScanOutcome(ScanScreenOutcome? outcome) async {
    if (_disposed || outcome == null) return;

    switch (outcome.kind) {
      case ScanReturnKind.success:
        _hadFailedOrStoppedAttempt = false;
        _statusKind = HomeStatusKind.success;
        _statusMessage = outcome.message ?? HomeStrings.statusSuccessDefault;
        _statusHint = HomeStrings.statusSuccessHint;
        _showStatusCard = true;
        if ((outcome.cooldownSeconds ?? 0) > 0) {
          _startCooldown(outcome.cooldownSeconds!);
        }
        await load(preserveStatusBanner: true);
        if (isCompleteOneShift) {
          _hideCardTimer?.cancel();
          // TODO(kit-request CR-T1-1): replace with AppMotion.scanCompleteHide (1800ms, scan.html:14114).
          _hideCardTimer = Timer(const Duration(milliseconds: 1800), () {
            if (!_disposed) {
              _showStatusCard = false;
              notifyListeners();
            }
          });
        }
      case ScanReturnKind.autoClosed:
        _hadFailedOrStoppedAttempt = false;
        _statusKind = HomeStatusKind.success;
        _statusMessage = outcome.message ?? HomeStrings.statusAutoClosedDefault;
        _statusHint = HomeStrings.statusAutoClosedHint;
        _showStatusCard = true;
        if ((outcome.cooldownSeconds ?? 0) > 0) {
          _startCooldown(outcome.cooldownSeconds!);
        }
        await load(preserveStatusBanner: true);
      case ScanReturnKind.cooldown:
        _hadFailedOrStoppedAttempt = true;
        _statusKind = HomeStatusKind.cooldown;
        final seconds = outcome.cooldownSeconds ?? 30;
        _statusMessage =
            outcome.message ?? HomeStrings.statusCooldownMessage(seconds);
        _statusHint = HomeStrings.statusCooldownHint;
        _showStatusCard = true;
        _startCooldown(seconds);
        notifyListeners();
      case ScanReturnKind.stopped:
        _hadFailedOrStoppedAttempt = true;
        _statusKind = HomeStatusKind.stopped;
        _statusMessage = HomeStrings.statusStoppedMessage;
        _statusHint = HomeStrings.statusStoppedHint;
        _showStatusCard = true;
        notifyListeners();
      case ScanReturnKind.failed:
        _hadFailedOrStoppedAttempt = true;
        _statusKind = outcome.isLocationError
            ? HomeStatusKind.locationError
            : (outcome.isDeviceError
                  ? HomeStatusKind.deviceError
                  : HomeStatusKind.otherError);
        _statusMessage = outcome.message ?? HomeStrings.statusFailedDefault;
        _statusHint = outcome.isLocationError
            ? HomeStrings.statusLocationErrorHint
            : (outcome.isDeviceError
                  ? HomeStrings.statusDeviceErrorHint
                  : HomeStrings.statusOtherErrorHint);
        _showStatusCard = true;
        notifyListeners();
      case ScanReturnKind.uncertain:
        _hadFailedOrStoppedAttempt = true;
        _statusKind = HomeStatusKind.otherError;
        _statusMessage = HomeStrings.statusUncertainMessage;
        _statusHint = HomeStrings.statusUncertainHint;
        _showStatusCard = true;
        await load(preserveStatusBanner: true);
    }
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    _cooldownSeconds = seconds > 0 ? seconds : 0;
    if (_cooldownSeconds == 0) return;

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_disposed) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        _cooldownSeconds = 0;
        timer.cancel();
        if (_statusKind == HomeStatusKind.cooldown) {
          _resetStatusCardToIdle();
        }
      } else {
        _cooldownSeconds--;
        if (_statusKind == HomeStatusKind.cooldown) {
          _statusMessage = HomeStrings.statusCooldownMessage(_cooldownSeconds);
        }
      }
      notifyListeners();
    });
  }

  void _resetStatusCardToIdle() {
    _statusKind = HomeStatusKind.idle;
    _statusMessage = HomeStrings.statusIdleMessage;
    _statusHint = HomeStrings.statusIdleHint;
    _showStatusCard = true;
  }

  @override
  void dispose() {
    _disposed = true;
    _cooldownTimer?.cancel();
    _hideCardTimer?.cancel();
    super.dispose();
  }
}
