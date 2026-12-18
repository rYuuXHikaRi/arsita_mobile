/// Standardized error codes from the ARSITA REST API and client transport.
abstract final class ApiErrorCode {
  // Client transport codes
  static const String offline = 'CLIENT_OFFLINE';
  static const String timeout = 'CLIENT_TIMEOUT';
  static const String unreadableResponse = 'CLIENT_UNREADABLE_RESPONSE';
  static const String missingConfiguration = 'CLIENT_MISSING_CONFIGURATION';

  /// The server answered, but not with the file the app asked for: wrong
  /// content type, wrong file signature, or more bytes than the app accepts.
  /// The body is dropped and never shown.
  static const String notADocument = 'CLIENT_NOT_A_DOCUMENT';

  // Contract HTTP error codes
  static const String invalidInput = 'INVALID_INPUT';
  static const String invalidRequest = 'INVALID_REQUEST';
  static const String sessionExpired = 'SESSION_EXPIRED';
  static const String invalidPin = 'INVALID_PIN';
  static const String deviceMismatch = 'DEVICE_MISMATCH';
  static const String invalidQr = 'INVALID_QR';
  static const String outsideRadius = 'OUTSIDE_RADIUS';
  static const String locationInactive = 'LOCATION_INACTIVE';
  static const String gpsBlocked = 'GPS_BLOCKED';
  static const String leaveNotPending = 'LEAVE_NOT_PENDING';
  static const String notFound = 'NOT_FOUND';
  static const String methodNotAllowed = 'METHOD_NOT_ALLOWED';
  static const String qrUsed = 'QR_USED';
  static const String qrInactive = 'QR_INACTIVE';
  static const String scanCooldown = 'SCAN_COOLDOWN';
  static const String minWork = 'MIN_WORK';
  static const String leaveOverlap = 'LEAVE_OVERLAP';
  static const String unsupportedMediaType = 'UNSUPPORTED_MEDIA_TYPE';
  static const String pinLimit = 'PIN_LIMIT';
  static const String payrollPending = 'PAYROLL_PENDING';
  static const String unavailable = 'UNAVAILABLE';
  static const String readOnly = 'READ_ONLY';
  static const String txDeadlock = 'TX_DEADLOCK';
  static const String leaveSchemaPending = 'LEAVE_SCHEMA_PENDING';

  // Added 2026-12-17 from the Rust README (api-contract.md, error table).
  static const String validationError = 'VALIDATION_ERROR';
  static const String fieldNotEditable = 'FIELD_NOT_EDITABLE';
  static const String notEligible = 'NOT_ELIGIBLE';
  static const String profileSchemaPending = 'PROFILE_SCHEMA_PENDING';
  static const String pinUnavailable = 'PIN_UNAVAILABLE';
  static const String oldPinMismatch = 'OLD_PIN_MISMATCH';
  static const String pinSchemaPending = 'PIN_SCHEMA_PENDING';
  static const String photoRequired = 'PHOTO_REQUIRED';
  static const String photoTooLarge = 'PHOTO_TOO_LARGE';
  static const String photoInvalid = 'PHOTO_INVALID';
  static const String photoNotFound = 'PHOTO_NOT_FOUND';
  static const String nipMissing = 'NIP_MISSING';
  static const String slipNotVerified = 'SLIP_NOT_VERIFIED';
  static const String slipTypeUnsupported = 'SLIP_TYPE_UNSUPPORTED';
  static const String slipSchemaPending = 'SLIP_SCHEMA_PENDING';
  static const String slipUnavailable = 'SLIP_UNAVAILABLE';
  // `POST /v1/payslip/pdf` (Rust branch feat/payslip-pdf, 2026-12-19).
  static const String slipUpstreamRefused = 'SLIP_UPSTREAM_REFUSED';
  static const String slipNotFound = 'SLIP_NOT_FOUND';
  static const String slipUpstreamFailed = 'SLIP_UPSTREAM_FAILED';
  static const String simrsUnavailable = 'SIMRS_UNAVAILABLE';
  static const String manualDisabled = 'MANUAL_DISABLED';
}

/// Typed exception returned inside [Result.error] for API and transport failures.
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.retryAfterSeconds,
    this.httpStatus,
    this.field,
    this.reason,
  });

  const ApiException.offline()
    : code = ApiErrorCode.offline,
      message =
          'Tidak dapat terhubung ke server. Periksa koneksi internet atau jaringan RS Anda.',
      retryAfterSeconds = null,
      httpStatus = null,
      field = null,
      reason = null;

  const ApiException.timeout()
    : code = ApiErrorCode.timeout,
      message = 'Koneksi ke server melebihi batas waktu. Silakan coba lagi.',
      retryAfterSeconds = null,
      httpStatus = null,
      field = null,
      reason = null;

  const ApiException.unreadableResponse({this.httpStatus})
    : code = ApiErrorCode.unreadableResponse,
      message = 'Respons dari server tidak dapat dibaca.',
      retryAfterSeconds = null,
      field = null,
      reason = null;

  /// A 2xx answer that is not the file the app asked for (see
  /// [ApiErrorCode.notADocument]).
  const ApiException.notADocument({this.httpStatus})
    : code = ApiErrorCode.notADocument,
      message = 'Respons dari server bukan dokumen yang diminta.',
      retryAfterSeconds = null,
      field = null,
      reason = null;

  final String code;
  final String message;
  final int? retryAfterSeconds;
  final int? httpStatus;

  /// Name of the request field a `VALIDATION_ERROR` or `FIELD_NOT_EDITABLE`
  /// is about (the server's field name, for example `nik`); `null` otherwise.
  final String? field;

  /// Fixed token the server adds to some errors (for example the four
  /// `DEVICE_MISMATCH` reasons); `null` when absent. It only picks the app's
  /// own wording in `ErrorMessages`; it never decides sign-out (that is by [code])
  /// and the server's `message` text is never shown.
  final String? reason;

  bool get isSessionLost =>
      code == ApiErrorCode.sessionExpired ||
      code == ApiErrorCode.deviceMismatch;

  bool get isNetworkFailure =>
      code == ApiErrorCode.offline || code == ApiErrorCode.timeout;

  @override
  String toString() =>
      'ApiException(code: $code, reason: $reason, httpStatus: $httpStatus, retryAfterSeconds: $retryAfterSeconds)';
}
