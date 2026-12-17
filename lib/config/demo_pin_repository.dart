import '../data/repositories/pin/pin_repository.dart';
import '../domain/models/profile_photo.dart';
import '../utils/result.dart';

/// [PinRepository] for demo mode: there is no PIN to check, so it always
/// succeeds. No PIN is kept. The real checks (`OLD_PIN_MISMATCH`, the quota)
/// belong to the server and show only with the real API.
class DemoPinRepository implements PinRepository {
  @override
  Future<Result<PinChangeResult>> changePin({
    required String oldPin,
    required String newPin,
  }) async {
    return const Result.ok(
      PinChangeResult(
        message: 'PIN berhasil diperbarui',
        revokedOtherSessions: 0,
      ),
    );
  }
}
