import '../../../domain/models/leave.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/leave_dto.dart';
import 'leave_repository.dart';

/// API-backed [LeaveRepository].
class RemoteLeaveRepository implements LeaveRepository {
  RemoteLeaveRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<Result<List<String>>> types() async {
    final result = await _apiClient.get(
      '/v1/leave/types',
      fromJson: LeaveTypesResponseDto.fromJson,
    );
    return switch (result) {
      Ok<LeaveTypesResponseDto>(:final value) => Result.ok(
        List<String>.unmodifiable(value.types),
      ),
      Error<LeaveTypesResponseDto>(:final error) => Result.error(error),
    };
  }

  @override
  Future<Result<List<LeaveRequest>>> list() async {
    final result = await _apiClient.get(
      '/v1/leave',
      fromJson: LeaveListResponseDto.fromJson,
    );
    return switch (result) {
      Ok<LeaveListResponseDto>(:final value) => Result.ok(
        List<LeaveRequest>.unmodifiable(
          value.requests.map(
            (r) => LeaveRequest(
              id: r.id,
              type: r.type,
              startDate: r.startDate,
              endDate: r.endDate,
              reason: r.reason,
              status: LeaveStatus.fromApi(r.status),
              statusText: r.status,
              rejectionReason: r.rejectionReason,
              createdAt: r.createdAt,
            ),
          ),
        ),
      ),
      Error<LeaveListResponseDto>(:final error) => Result.error(error),
    };
  }

  @override
  Future<Result<LeaveSubmitResult>> submit(LeaveSubmission submission) async {
    final result = await _apiClient.post(
      '/v1/leave',
      body: {
        'type': submission.type,
        'start_date': submission.startDate,
        'end_date': submission.endDate,
        'reason': submission.reason,
      },
      fromJson: LeaveSubmitResponseDto.fromJson,
    );
    return switch (result) {
      Ok<LeaveSubmitResponseDto>(:final value) => Result.ok(
        LeaveSubmitResult(
          id: value.id,
          status: LeaveStatus.fromApi(value.status),
        ),
      ),
      Error<LeaveSubmitResponseDto>(:final error) => Result.error(error),
    };
  }

  @override
  Future<Result<void>> cancel(int id) async {
    // The contract gives no body for this call, so any JSON object counts as
    // success. An empty body is reported as unreadable by ApiClient.
    final result = await _apiClient.post<Object?>(
      '/v1/leave/$id/cancel',
      fromJson: (_) => null,
    );
    return switch (result) {
      Ok<Object?>() => const Result.ok(null),
      Error<Object?>(:final error) => Result.error(error),
    };
  }
}
