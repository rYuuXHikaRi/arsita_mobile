import 'dart:async';

import '../../../domain/models/payslip_document.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/payslip_dto.dart';
import 'payslip_repository.dart';

/// API-backed [PayslipRepository]: `POST /v1/payslip` (ticket) and
/// `POST /v1/payslip/pdf` (the file).
///
/// PINs are forwarded once per request and never kept or logged. The app talks
/// only to the Rust API: the PDF comes through it, never from the web.
class RemotePayslipRepository implements PayslipRepository {
  RemotePayslipRepository({
    required ApiClient apiClient,
    this.documentTimeout = defaultDocumentTimeout,
    this.maxDocumentBytes = defaultMaxDocumentBytes,
  }) : _apiClient = apiClient;

  /// Whole request, answer body included (plan 06b).
  static const Duration defaultDocumentTimeout = Duration(seconds: 30);

  /// Largest PDF the app accepts (plan 06b). A sample page is about 63 KB.
  static const int defaultMaxDocumentBytes = 5 * 1024 * 1024;

  static const String _pdfContentType = 'application/pdf';

  /// `%PDF-`
  static const List<int> _pdfSignature = [0x25, 0x50, 0x44, 0x46, 0x2D];

  final ApiClient _apiClient;
  final Duration documentTimeout;
  final int maxDocumentBytes;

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

  @override
  Future<Result<PayslipDocument>> fetchDocument({
    required String period,
    required String pin,
  }) async {
    final result = await _apiClient.postForBytes(
      '/v1/payslip/pdf',
      body: {'period': period, 'pin': pin},
      contentType: _pdfContentType,
      signature: _pdfSignature,
      maxBytes: maxDocumentBytes,
      timeout: documentTimeout,
    );
    return switch (result) {
      Ok(:final value) => Result.ok(
        PayslipDocument(period: period, bytes: value),
      ),
      Error(:final error) => Result.error(error),
    };
  }
}
