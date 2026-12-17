import '../../../../domain/models/simrs_access.dart';
import 'json_helpers.dart';

/// Parsed response of `GET /v1/simrs/access/me` (`api-contract.md:40`).
final class SimrsAccessDto {
  const SimrsAccessDto(this.info);

  factory SimrsAccessDto.fromJson(Map<String, dynamic> json) {
    return SimrsAccessDto(
      SimrsAccessInfo(
        eligible: json['eligible'] == true,
        eligibilityMessage:
            JsonHelpers.optionalString(json, 'eligibility_message') ?? '',
        employeeName: JsonHelpers.optionalString(json, 'nama') ?? '',
        qrRequired: json['qr_required'] == true,
        loginMode: JsonHelpers.optionalString(json, 'login_mode') ?? 'qr',
        locationRequired: json['location_required'] == true,
      ),
    );
  }

  final SimrsAccessInfo info;
}
