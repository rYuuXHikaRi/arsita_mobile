import 'package:arsita_mobile/data/repositories/payslip/demo_payslip_pdf.dart';
import 'package:arsita_mobile/data/repositories/payslip/payslip_repository.dart';
import 'package:arsita_mobile/domain/models/payslip_document.dart';
import 'package:arsita_mobile/utils/result.dart';

/// Configurable fake [PayslipRepository] for widget and unit tests.
class FakePayslipRepository implements PayslipRepository {
  Result<PayslipTicket> nextResult = const Result.ok(
    PayslipTicket(
      type: 'blu',
      period: '2026-12',
      expiresAtEpochSeconds: 1797500000,
      url: 'reserved://fake-ticket',
    ),
  );

  final List<({String period, String pin})> calls = [];

  /// Answer of [fetchDocument]; `null` means the bundled demo PDF for the
  /// requested period.
  Result<PayslipDocument>? nextDocumentResult;

  final List<({String period, String pin})> documentCalls = [];

  @override
  Future<Result<PayslipTicket>> requestTicket({
    required String period,
    required String pin,
  }) async {
    calls.add((period: period, pin: pin));
    return nextResult;
  }

  @override
  Future<Result<PayslipDocument>> fetchDocument({
    required String period,
    required String pin,
  }) async {
    documentCalls.add((period: period, pin: pin));
    return nextDocumentResult ??
        Result.ok(PayslipDocument(period: period, bytes: demoPayslipPdf()));
  }
}
