import '../../domain/models/payslip_document.dart';

/// What the payslip dialog hands to the preview route after the PIN step.
///
/// [document] is `null` when the API answered with something that is not a
/// payslip: the preview then shows "Slip gaji tidak ditemukan". The request
/// travels in the router's `extra`, in memory only: it holds no PIN.
final class PayslipPreviewRequest {
  const PayslipPreviewRequest({required this.period, required this.document});

  /// Month, `YYYY-MM`.
  final String period;
  final PayslipDocument? document;
}
