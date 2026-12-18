import 'dart:typed_data';

/// One payslip as a PDF file, as the API passed it through.
///
/// It exists only in memory: the view model that shows it drops it on close,
/// and nothing here is written to disk, logged or put in a crash report. The
/// PIN that unlocked it is not part of it and is never kept.
final class PayslipDocument {
  const PayslipDocument({required this.period, required this.bytes});

  /// Month of the payslip, `YYYY-MM`.
  final String period;

  /// The whole PDF. Checked before it gets here: it started with `%PDF-`, came
  /// as `application/pdf` and was at most 5 MB.
  final Uint8List bytes;

  int get sizeInBytes => bytes.length;

  /// Never prints [bytes]: a payslip must not end up in a log.
  @override
  String toString() => 'PayslipDocument(period: $period, bytes: $sizeInBytes)';
}
