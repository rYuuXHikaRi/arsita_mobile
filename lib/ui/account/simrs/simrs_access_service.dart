import 'dart:math';

import '../../../data/services/api/api_client.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../data/services/api/models/json_helpers.dart';
import '../../../utils/result.dart';
import '../../core/strings/error_messages.dart';
import '../account_strings.dart';

/// Parsed summary of `GET /v1/simrs/access/me` (`api-contract.md:40`).
final class SimrsAccessInfo {
  const SimrsAccessInfo({
    required this.eligible,
    required this.eligibilityMessage,
    required this.employeeName,
    required this.qrRequired,
    required this.loginMode,
    required this.locationRequired,
  });

  factory SimrsAccessInfo.fromJson(Map<String, dynamic> json) {
    return SimrsAccessInfo(
      eligible: json['eligible'] == true,
      eligibilityMessage:
          JsonHelpers.optionalString(json, 'eligibility_message') ?? '',
      employeeName: JsonHelpers.optionalString(json, 'nama') ?? '',
      qrRequired: json['qr_required'] == true,
      loginMode: JsonHelpers.optionalString(json, 'login_mode') ?? 'qr',
      locationRequired: json['location_required'] == true,
    );
  }

  final bool eligible;
  final String eligibilityMessage;
  final String employeeName;
  final bool qrRequired;
  final String loginMode;
  final bool locationRequired;
}

/// Service abstraction kept inside `lib/ui/account/simrs/` per CR-T4-5
/// until a `SimrsRepository` lease is granted.
abstract class SimrsAccessService {
  bool get isDemoMode;

  Future<Result<SimrsAccessInfo>> fetchAccessInfo();

  /// Scan, doctor login and history actions follow D4: random result in demo
  /// mode, honest pending `503 SIMRS_UNAVAILABLE` outside demo mode.
  Future<Result<String>> runReservedAction();
}

class RemoteSimrsAccessService implements SimrsAccessService {
  RemoteSimrsAccessService({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  bool get isDemoMode => false;

  @override
  Future<Result<SimrsAccessInfo>> fetchAccessInfo() {
    return _apiClient.get(
      '/v1/simrs/access/me',
      fromJson: SimrsAccessInfo.fromJson,
    );
  }

  @override
  Future<Result<String>> runReservedAction() async {
    return Result.error(
      ApiException(
        code: ApiErrorCode.simrsUnavailable,
        message: ErrorMessages.forCode(ApiErrorCode.simrsUnavailable),
        httpStatus: 503,
      ),
    );
  }
}

class DemoSimrsAccessService implements SimrsAccessService {
  DemoSimrsAccessService({Random? random, bool? forcedSuccess})
    : _random = random ?? Random(),
      _forcedSuccess = forcedSuccess;

  final Random _random;
  final bool? _forcedSuccess;

  @override
  bool get isDemoMode => true;

  @override
  Future<Result<SimrsAccessInfo>> fetchAccessInfo() async {
    return const Result.ok(
      SimrsAccessInfo(
        eligible: true,
        eligibilityMessage: AccountStrings.simrsReadyNotice,
        employeeName: AccountStrings.simrsDemoEmployeeName,
        qrRequired: true,
        loginMode: 'qr',
        locationRequired: true,
      ),
    );
  }

  @override
  Future<Result<String>> runReservedAction() async {
    final ok = _forcedSuccess ?? _random.nextBool();
    if (ok) {
      return const Result.ok(AccountStrings.simrsDemoApproved);
    }
    return const Result.error(
      ApiException(
        code: ApiErrorCode.simrsUnavailable,
        message: AccountStrings.simrsDemoFailed,
      ),
    );
  }
}
