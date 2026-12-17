/// Eligibility and access mode summary returned by `GET /v1/simrs/access/me`
/// (`api-contract.md:40`).
final class SimrsAccessInfo {
  const SimrsAccessInfo({
    required this.eligible,
    required this.eligibilityMessage,
    required this.employeeName,
    required this.qrRequired,
    required this.loginMode,
    required this.locationRequired,
  });

  final bool eligible;
  final String eligibilityMessage;
  final String employeeName;
  final bool qrRequired;
  final String loginMode;
  final bool locationRequired;
}
