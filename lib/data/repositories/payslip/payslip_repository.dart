import '../../../domain/models/payslip_document.dart';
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
  /// Never fetched by the app: [PayslipRepository.fetchDocument] replaces it.
  final String url;
}

/// Source of truth for payslip ticket requests (`POST /v1/payslip`).
abstract class PayslipRepository {
  /// Requests a signed payslip ticket for [period] (`YYYY-MM`) using [pin].
  ///
  /// Superseded by [fetchDocument]; remove it once the API change ships.
  ///
  /// The PIN is never persisted or logged.
  Future<Result<PayslipTicket>> requestTicket({
    required String period,
    required String pin,
  });

  /// Fetches the payslip PDF for [period] (`YYYY-MM`) with one request that
  /// carries [period] and [pin] (`POST /v1/payslip/pdf`, plan 06b "Chosen
  /// design"). The API calls the web; the app never contacts it.
  ///
  /// A file that is not a PDF, is too big or is cut short is an
  /// [ApiErrorCode.notADocument] error, never a document. The PIN is not kept
  /// and not logged; the download saves the returned bytes, so no second
  /// request (and no PIN) is needed.
  Future<Result<PayslipDocument>> fetchDocument({
    required String period,
    required String pin,
  });
}
