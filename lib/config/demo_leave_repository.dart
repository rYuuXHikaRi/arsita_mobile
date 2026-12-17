import '../data/repositories/leave/leave_repository.dart';
import '../data/services/api/api_exception.dart';
import '../domain/models/leave.dart';
import '../ui/core/strings/error_messages.dart';
import '../utils/result.dart';
import '../utils/wib_time.dart';

/// In-memory [LeaveRepository] for demo builds. It behaves like the server for
/// the cases a screen must handle: an overlapping range is refused
/// (`LEAVE_OVERLAP`) and only a pending request can be cancelled
/// (`LEAVE_NOT_PENDING`). Nothing is kept outside memory. The three starting
/// requests are invented.
class DemoLeaveRepository implements LeaveRepository {
  DemoLeaveRepository({ServerClock? serverClock})
    : _serverClock = serverClock ?? ServerClock() {
    final now = _serverClock.now();
    _requests.addAll([
      LeaveRequest(
        id: 3,
        type: 'Izin',
        startDate: '2026-12-19',
        endDate: '2026-12-20',
        reason: 'Urusan keluarga',
        status: LeaveStatus.menunggu,
        statusText: 'Menunggu',
        rejectionReason: null,
        createdAt: now,
      ),
      LeaveRequest(
        id: 2,
        type: 'Sakit',
        startDate: '2026-11-03',
        endDate: '2026-11-04',
        reason: 'Demam',
        status: LeaveStatus.disetujui,
        statusText: 'Disetujui',
        rejectionReason: null,
        createdAt: now.subtract(const Duration(days: 40)),
      ),
      LeaveRequest(
        id: 1,
        type: 'Tahunan',
        startDate: '2026-10-12',
        endDate: '2026-10-14',
        reason: 'Acara keluarga',
        status: LeaveStatus.ditolak,
        statusText: 'Ditolak',
        rejectionReason: 'Jadwal jaga penuh',
        createdAt: now.subtract(const Duration(days: 70)),
      ),
    ]);
    _nextId = 4;
  }

  /// The types named in the API contract.
  static const List<String> demoTypes = [
    'Tahunan',
    'Melahirkan',
    'Sakit',
    'Izin',
    'Haji',
    'Umroh',
    'Dinas Luar',
  ];

  final ServerClock _serverClock;
  final List<LeaveRequest> _requests = [];
  late int _nextId;

  @override
  Future<Result<List<String>>> types() async => const Result.ok(demoTypes);

  @override
  Future<Result<List<LeaveRequest>>> list() async =>
      Result.ok(List<LeaveRequest>.unmodifiable(_requests));

  @override
  Future<Result<LeaveSubmitResult>> submit(LeaveSubmission submission) async {
    final overlaps = _requests.any(
      (r) =>
          (r.status == LeaveStatus.menunggu ||
              r.status == LeaveStatus.disetujui) &&
          submission.startDate.compareTo(r.endDate) <= 0 &&
          submission.endDate.compareTo(r.startDate) >= 0,
    );
    if (overlaps) return _error(ApiErrorCode.leaveOverlap, 409);

    final id = _nextId++;
    _requests.insert(
      0,
      LeaveRequest(
        id: id,
        type: submission.type,
        startDate: submission.startDate,
        endDate: submission.endDate,
        reason: submission.reason,
        status: LeaveStatus.menunggu,
        statusText: 'Menunggu',
        rejectionReason: null,
        createdAt: _serverClock.now(),
      ),
    );
    return Result.ok(LeaveSubmitResult(id: id, status: LeaveStatus.menunggu));
  }

  @override
  Future<Result<void>> cancel(int id) async {
    final index = _requests.indexWhere((r) => r.id == id);
    if (index < 0 || !_requests[index].canCancel) {
      return _error(ApiErrorCode.leaveNotPending, 404);
    }
    final old = _requests[index];
    _requests[index] = LeaveRequest(
      id: old.id,
      type: old.type,
      startDate: old.startDate,
      endDate: old.endDate,
      reason: old.reason,
      status: LeaveStatus.dibatalkan,
      statusText: 'Dibatalkan',
      rejectionReason: old.rejectionReason,
      createdAt: old.createdAt,
    );
    return const Result.ok(null);
  }

  Result<T> _error<T>(String code, int status) => Result.error(
    ApiException(
      code: code,
      message: ErrorMessages.forCode(code),
      httpStatus: status,
    ),
  );
}
