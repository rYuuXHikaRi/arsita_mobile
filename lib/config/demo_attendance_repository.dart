import '../data/repositories/attendance/attendance_repository.dart';
import '../data/services/api/api_exception.dart';
import '../domain/models/attendance.dart';
import '../utils/result.dart';
import '../utils/wib_time.dart';

/// In-memory [AttendanceRepository] for demo builds; persists nothing outside memory.
class DemoAttendanceRepository implements AttendanceRepository {
  DemoAttendanceRepository({ServerClock? serverClock})
    : _serverClock = serverClock ?? ServerClock();

  final ServerClock _serverClock;
  final List<AttendanceHistoryRecord> _records = [];
  TodayAttendanceStatus _status = TodayAttendanceStatus.belum;
  DateTime? _openSince;
  DateTime? _lastScan;

  @override
  Future<Result<TodayScheduleStatus>> today() async {
    final now = _serverClock.now();
    final todayIso = WibTime.formatIsoDate(now);
    final wibToday = WibTime.toWibWall(now);
    final start = DateTime.utc(
      wibToday.year,
      wibToday.month,
      wibToday.day,
      8,
      0,
    ).subtract(WibTime.wibOffset);
    final end = DateTime.utc(
      wibToday.year,
      wibToday.month,
      wibToday.day,
      17,
      0,
    ).subtract(WibTime.wibOffset);

    return Result.ok(
      TodayScheduleStatus(
        status: _status,
        openSince: _openSince,
        lastScan: _lastScan,
        earliestCheckout: _openSince?.add(const Duration(hours: 3)),
        scheduleDate: todayIso,
        scheduleSource: 'individu',
        shifts: [ScheduleShift(shift: 1, start: start, end: end)],
      ),
    );
  }

  @override
  Future<Result<List<AttendanceHistoryRecord>>> history({
    required String from,
    required String to,
    int page = 1,
    int perPage = 20,
  }) async {
    if (page > 1) return const Result.ok([]);
    return Result.ok(List<AttendanceHistoryRecord>.unmodifiable(_records));
  }

  @override
  Future<Result<List<AttendanceHistoryRecord>>> monthHistory({
    required int year,
    required int month,
  }) async {
    final inMonth = _records.where((r) {
      final wall = WibTime.toWibWall(r.scannedAt);
      return wall.year == year && wall.month == month;
    });
    return Result.ok(List<AttendanceHistoryRecord>.unmodifiable(inMonth));
  }

  /// The demo has no server rule to ask, so Riwayat uses its own calculation.
  @override
  Future<Result<MonthlyRecap>> monthlyRecap({
    required int year,
    required int month,
  }) async => const Result.error(
    ApiException(code: ApiErrorCode.notFound, message: 'Tidak ditemukan'),
  );

  @override
  Future<Result<AttendanceSummary>> summary({
    required String from,
    required String to,
  }) async {
    // First check-in of each day with a scan, inside [from, to].
    final firstIn = <String, DateTime>{};
    for (final record in _records.where((r) => r.isCheckIn)) {
      final date = WibTime.formatIsoDate(record.scannedAt);
      if (date.compareTo(from) < 0 || date.compareTo(to) > 0) continue;
      final known = firstIn[date];
      if (known == null || record.scannedAt.isBefore(known)) {
        firstIn[date] = record.scannedAt;
      }
    }
    final dates = firstIn.keys.toList()..sort();
    return Result.ok(
      AttendanceSummary(
        days: [
          for (final date in dates)
            AttendanceSummaryDay(
              date: date,
              firstIn: firstIn[date]!,
              // The demo schedule ends at 17:00 WIB (see today()).
              scheduledEnd: DateTime.utc(
                int.parse(date.substring(0, 4)),
                int.parse(date.substring(5, 7)),
                int.parse(date.substring(8, 10)),
                17,
              ).subtract(WibTime.wibOffset),
            ),
        ],
        daysPresent: dates.length,
      ),
    );
  }

  @override
  Future<Result<ScanResult>> submitScan(ScanSubmission submission) async {
    final now = _serverClock.now();
    final nextStatus = _status == TodayAttendanceStatus.sudahMasuk
        ? 'pulang'
        : 'masuk';

    if (nextStatus == 'masuk') {
      _status = TodayAttendanceStatus.sudahMasuk;
      _openSince = now;
    } else {
      _status = TodayAttendanceStatus.sudahPulang;
      _openSince = null;
    }
    _lastScan = now;

    final id = _records.length + 1;
    _records.insert(
      0,
      AttendanceHistoryRecord(
        id: id,
        scannedAt: now,
        status: nextStatus,
        type: 'qr',
        autoClosed: false,
      ),
    );

    return Result.ok(
      ScanResult(
        attendanceId: id,
        status: nextStatus,
        scannedAt: now,
        autoClosed: false,
        message: nextStatus == 'masuk'
            ? 'Masuk simulasi berhasil (tidak tersimpan di server)'
            : 'Pulang simulasi berhasil (tidak tersimpan di server)',
        retryAfterSeconds: 30,
      ),
    );
  }
}
