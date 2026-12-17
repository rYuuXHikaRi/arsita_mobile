import '../../../utils/result.dart';

/// Signed ticket returned by `POST /v1/payslip` (`api-contract.md:51`).
///
/// Kept in the payslip repository package so T4 does not modify F0-owned
/// `lib/domain/models/**`.
final class PayslipTicket {
  const PayslipTicket({
    required this.type,
    required this.period,
    required this.expiresAtEpochSeconds,
    required this.url,
  });

  final String type;
  final String period;
  final int expiresAtEpochSeconds;

  /// Signed URL on the PHP host (`SLIP_BASE_URL`), valid for 60 seconds.
  /// Reserved per Decision D5: never fetched in this prototype.
  final String url;
}

/// Source of truth for payslip ticket requests (`POST /v1/payslip`).
abstract class PayslipRepository {
  /// Requests a signed payslip ticket for [period] (`YYYY-MM`) using [pin].
  ///
  /// The PIN is never persisted or logged.
  Future<Result<PayslipTicket>> requestTicket({
    required String period,
    required String pin,
  });

  // TODO(D5): Reserved for fetching the signed PDF link (`ticket.url`) and
  // rendering the payslip preview once open question 14 in `api-requirements.md`
  // (whether the app may call `SLIP_BASE_URL` on the PHP host) is decided.
  // No HTTP call to the PHP host, no PDF viewer, and no new package yet.
}
