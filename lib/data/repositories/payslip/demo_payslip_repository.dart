import '../../../utils/result.dart';
import '../../services/api/api_exception.dart';
import 'payslip_repository.dart';

/// Demo-mode [PayslipRepository] (`AppConfig.useFakeRepositories`).
///
/// Defaults to `503 SLIP_SCHEMA_PENDING` (or a configurable result) so demo
/// mode never fabricates real salary data, while keeping the period -> PIN
/// flow testable.
class DemoPayslipRepository implements PayslipRepository {
  DemoPayslipRepository({this.simulatePending = true});

  final bool simulatePending;

  @override
  Future<Result<PayslipTicket>> requestTicket({
    required String period,
    required String pin,
  }) async {
    if (simulatePending) {
      return const Result.error(
        ApiException(
          code: ApiErrorCode.slipSchemaPending,
          message: 'Slip gaji belum tersedia',
          httpStatus: 503,
        ),
      );
    }
    return Result.ok(
      PayslipTicket(
        type: 'blu',
        period: period,
        expiresAtEpochSeconds: 0,
        url: 'reserved://demo-payslip/$period',
      ),
    );
  }
}
