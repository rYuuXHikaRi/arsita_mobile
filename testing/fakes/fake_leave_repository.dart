import 'package:arsita_mobile/data/repositories/leave/leave_repository.dart';
import 'package:arsita_mobile/domain/models/leave.dart';
import 'package:arsita_mobile/utils/result.dart';

/// Configurable in-memory fake [LeaveRepository] for unit and widget tests.
///
/// Set a `next...Result` to make the next call of that method fail or return
/// something specific; it is used once per call until cleared.
class FakeLeaveRepository implements LeaveRepository {
  FakeLeaveRepository({
    List<String>? initialTypes,
    List<LeaveRequest>? initialRequests,
  }) : _types = List.of(initialTypes ?? const ['Tahunan', 'Sakit', 'Izin']),
       _requests = List.of(initialRequests ?? const []);

  final List<String> _types;
  final List<LeaveRequest> _requests;

  final List<LeaveSubmission> submissions = [];
  final List<int> cancelledIds = [];

  Result<List<String>>? nextTypesResult;
  Result<List<LeaveRequest>>? nextListResult;
  Result<LeaveSubmitResult>? nextSubmitResult;
  Result<void>? nextCancelResult;

  int typesCalls = 0;
  int listCalls = 0;
  int submitCalls = 0;
  int cancelCalls = 0;

  void setRequests(List<LeaveRequest> requests) {
    _requests
      ..clear()
      ..addAll(requests);
  }

  @override
  Future<Result<List<String>>> types() async {
    typesCalls++;
    return nextTypesResult ?? Result.ok(List<String>.unmodifiable(_types));
  }

  @override
  Future<Result<List<LeaveRequest>>> list() async {
    listCalls++;
    return nextListResult ??
        Result.ok(List<LeaveRequest>.unmodifiable(_requests));
  }

  @override
  Future<Result<LeaveSubmitResult>> submit(LeaveSubmission submission) async {
    submitCalls++;
    submissions.add(submission);
    return nextSubmitResult ??
        Result.ok(
          LeaveSubmitResult(
            id: 100 + submitCalls,
            status: LeaveStatus.menunggu,
          ),
        );
  }

  @override
  Future<Result<void>> cancel(int id) async {
    cancelCalls++;
    cancelledIds.add(id);
    return nextCancelResult ?? const Result.ok(null);
  }
}
