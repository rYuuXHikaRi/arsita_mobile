import 'package:arsita_mobile/domain/models/attendance.dart';
import 'package:arsita_mobile/domain/models/leave.dart';

/// Domain-model fixtures with invented values, for view model and widget
/// tests of Riwayat, Jadwal and Pengajuan. The dates are in December 2026 and
/// match each other: the month history and the summary describe the same days.
abstract final class DomainFixtures {
  /// Four leave requests, one per status, newest first.
  static final List<LeaveRequest> leaveRequests = [
    LeaveRequest(
      id: 4,
      type: 'Izin',
      startDate: '2026-12-21',
      endDate: '2026-12-22',
      reason: 'Urusan keluarga',
      status: LeaveStatus.menunggu,
      statusText: 'Menunggu',
      rejectionReason: null,
      createdAt: DateTime.utc(2026, 12, 14, 6, 55),
    ),
    LeaveRequest(
      id: 3,
      type: 'Sakit',
      startDate: '2026-12-08',
      endDate: '2026-12-09',
      reason: 'Demam',
      status: LeaveStatus.disetujui,
      statusText: 'Disetujui',
      rejectionReason: null,
      createdAt: DateTime.utc(2026, 12, 7, 1, 10),
    ),
    LeaveRequest(
      id: 2,
      type: 'Tahunan',
      startDate: '2026-11-16',
      endDate: '2026-11-18',
      reason: 'Acara keluarga',
      status: LeaveStatus.ditolak,
      statusText: 'Ditolak',
      rejectionReason: 'Jadwal jaga penuh',
      createdAt: DateTime.utc(2026, 11, 10, 3, 0),
    ),
    LeaveRequest(
      id: 1,
      type: 'Dinas Luar',
      startDate: '2026-11-02',
      endDate: '2026-11-02',
      reason: 'Pelatihan di luar kota',
      status: LeaveStatus.dibatalkan,
      statusText: 'Dibatalkan',
      rejectionReason: null,
      createdAt: DateTime.utc(2026, 10, 28, 2, 30),
    ),
  ];

  /// Scans of 1 to 3 December 2026, newest first (WIB times shown as UTC
  /// minus 7 hours): day 1 complete, day 2 late with no check-out, day 3 two
  /// shifts.
  static final List<AttendanceHistoryRecord> attendanceMonth = [
    _scan(306, DateTime.utc(2026, 12, 3, 10, 0), 'pulang'),
    _scan(305, DateTime.utc(2026, 12, 3, 5, 0), 'masuk'),
    _scan(304, DateTime.utc(2026, 12, 3, 4, 30), 'pulang'),
    _scan(303, DateTime.utc(2026, 12, 3, 0, 58), 'masuk'),
    _scan(302, DateTime.utc(2026, 12, 2, 1, 20), 'masuk'),
    _scan(301, DateTime.utc(2026, 12, 1, 10, 5), 'pulang'),
    _scan(300, DateTime.utc(2026, 12, 1, 0, 55), 'masuk'),
  ];

  /// Summary of the same three days. The scheduled end is 17:00 WIB.
  static final AttendanceSummary attendanceSummary = AttendanceSummary(
    days: [
      AttendanceSummaryDay(
        date: '2026-12-01',
        firstIn: DateTime.utc(2026, 12, 1, 0, 55),
        scheduledEnd: DateTime.utc(2026, 12, 1, 10),
      ),
      AttendanceSummaryDay(
        date: '2026-12-02',
        firstIn: DateTime.utc(2026, 12, 2, 1, 20),
        scheduledEnd: DateTime.utc(2026, 12, 2, 10),
      ),
      AttendanceSummaryDay(
        date: '2026-12-03',
        firstIn: DateTime.utc(2026, 12, 3, 0, 58),
        scheduledEnd: null,
      ),
    ],
    daysPresent: 3,
  );

  static AttendanceHistoryRecord _scan(
    int id,
    DateTime scannedAt,
    String status,
  ) => AttendanceHistoryRecord(
    id: id,
    scannedAt: scannedAt,
    status: status,
    type: 'qr',
    autoClosed: false,
  );
}
