import '../../../domain/models/profile_photo.dart';
import '../../../utils/result.dart';

/// Changes the employee's PIN (`POST /v1/pin/change`).
///
/// Kept apart from the profile: it holds no state. Errors to expect:
/// `OLD_PIN_MISMATCH` (stay on the form, do not sign out), `PIN_UNAVAILABLE`,
/// `PIN_LIMIT` (3 tries per 24 hours, successes count), `VALIDATION_ERROR`
/// with `field` `old_pin` or `new_pin`, `READ_ONLY`, `PIN_SCHEMA_PENDING`.
abstract class PinRepository {
  Future<Result<PinChangeResult>> changePin({
    required String oldPin,
    required String newPin,
  });
}
