import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/payslip_dto.dart';
import 'payslip_repository.dart';

/// API-backed [PayslipRepository] calling `POST /v1/payslip`.
///
/// PINs are forwarded once per request and never kept or logged.
class RemotePayslipRepository implements PayslipRepository {
  RemotePayslipRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<Result<PayslipTicket>> requestTicket({
    required String period,
    required String pin,
  }) async {
    final result = await _apiClient.post(
      '/v1/payslip',
      body: {'period': period, 'pin': pin},
      fromJson: PayslipTicketDto.fromJson,
    );
    return switch (result) {
      Ok<PayslipTicketDto>(:final value) => Result.ok(
        PayslipTicket(
          type: value.type,
          period: value.period,
          expiresAtEpochSeconds: value.exp,
          url: value.url,
        ),
      ),
      Error<PayslipTicketDto>(:final error) => Result.error(error),
    };
  }

  // TODO(D5): Reserved link download hook (`fetchPayslipBytes(PayslipTicket)`).
  // Kept unimplemented per Decision D5; never call the PHP host here yet.
}
