import 'json_helpers.dart';

/// Parsed response of `POST /v1/payslip` (`api-contract.md:51`, `src/payslip.rs`).
///
/// The server returns a signed 60-second link (`url`) pointing to the PHP
/// host (`SLIP_BASE_URL`), not PDF bytes. Per Decision D5, the app stores this
/// model and leaves the link fetch and PDF preview reserved.
final class PayslipTicketDto {
  const PayslipTicketDto({
    required this.type,
    required this.period,
    required this.exp,
    required this.url,
  });

  factory PayslipTicketDto.fromJson(Map<String, dynamic> json) {
    return PayslipTicketDto(
      type: JsonHelpers.requireString(json, 'type'),
      period: JsonHelpers.requireString(json, 'period'),
      exp: JsonHelpers.requireInt(json, 'exp'),
      url: JsonHelpers.requireString(json, 'url'),
    );
  }

  final String type;
  final String period;
  final int exp;
  final String url;
}
