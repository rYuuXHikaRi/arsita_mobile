/// Status of a leave request, from `GET /v1/leave`.
///
/// The contract names four values: `Menunggu`, `Disetujui`, `Ditolak` and
/// `Dibatalkan`. Any other text maps to [unknown] so a new server value never
/// crashes the list; [LeaveRequest.statusText] still holds what the server sent.
enum LeaveStatus {
  menunggu,
  disetujui,
  ditolak,
  dibatalkan,
  unknown;

  static LeaveStatus fromApi(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'menunggu' => LeaveStatus.menunggu,
      'disetujui' => LeaveStatus.disetujui,
      'ditolak' => LeaveStatus.ditolak,
      'dibatalkan' => LeaveStatus.dibatalkan,
      _ => LeaveStatus.unknown,
    };
  }
}

/// One leave request of the signed-in employee.
///
/// Dates are `YYYY-MM-DD` text, as the API sends them (no time zone to get
/// wrong); [createdAt] is a UTC instant.
final class LeaveRequest {
  const LeaveRequest({
    required this.id,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    required this.statusText,
    required this.rejectionReason,
    required this.createdAt,
  });

  final int id;

  /// One of the names from `GET /v1/leave/types`.
  final String type;
  final String startDate;
  final String endDate;
  final String reason;
  final LeaveStatus status;

  /// The status exactly as the server wrote it.
  final String statusText;

  /// Set when the status is `Ditolak`.
  final String? rejectionReason;
  final DateTime createdAt;

  /// Only a pending request can be cancelled (`LEAVE_NOT_PENDING` otherwise).
  bool get canCancel => status == LeaveStatus.menunggu;
}

/// Payload of `POST /v1/leave`.
final class LeaveSubmission {
  const LeaveSubmission({
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });

  /// One of the names from `GET /v1/leave/types`.
  final String type;

  /// `YYYY-MM-DD`.
  final String startDate;

  /// `YYYY-MM-DD`.
  final String endDate;
  final String reason;
}

/// Answer of `POST /v1/leave`.
final class LeaveSubmitResult {
  const LeaveSubmitResult({required this.id, required this.status});

  final int id;
  final LeaveStatus status;
}
