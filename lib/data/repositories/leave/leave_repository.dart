import '../../../domain/models/leave.dart';
import '../../../utils/result.dart';

/// Source of truth for leave requests (`/v1/leave`).
///
/// Errors come back as `ApiException` inside [Result.error]. The ones a screen
/// must handle: `LEAVE_OVERLAP` (409) on [submit], `LEAVE_NOT_PENDING` (404) on
/// [cancel], and `LEAVE_SCHEMA_PENDING` (503) on any call.
abstract class LeaveRepository {
  /// Leave type names the server accepts, in server order.
  Future<Result<List<String>>> types();

  /// Every request of the employee, newest first.
  Future<Result<List<LeaveRequest>>> list();

  /// Sends a new request. The new request has status `Menunggu`.
  Future<Result<LeaveSubmitResult>> submit(LeaveSubmission submission);

  /// Cancels a pending request: `Menunggu` becomes `Dibatalkan`.
  Future<Result<void>> cancel(int id);
}
