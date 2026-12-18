import 'package:arsita_mobile/data/repositories/pin/pin_repository.dart';
import 'package:arsita_mobile/domain/models/pin_policy.dart';
import 'package:arsita_mobile/domain/models/profile_photo.dart';
import 'package:arsita_mobile/utils/result.dart';

/// Configurable fake [PinRepository]. Records the calls; never keeps a PIN
/// longer than the test needs.
class FakePinRepository implements PinRepository {
  Result<PinChangeResult> nextResult = const Result.ok(
    PinChangeResult(
      message: 'PIN berhasil diperbarui',
      revokedOtherSessions: 0,
    ),
  );
  final List<({String oldPin, String newPin})> calls = [];

  @override
  Future<Result<PinChangeResult>> changePin({
    required String oldPin,
    required String newPin,
  }) async {
    calls.add((oldPin: oldPin, newPin: newPin));
    return nextResult;
  }

  /// What [policy] answers. Defaults to the web's 6 to 6.
  Result<PinPolicy> nextPolicy = const Result.ok(PinPolicy.fallback);
  int policyCalls = 0;

  @override
  Future<Result<PinPolicy>> policy() async {
    policyCalls++;
    return nextPolicy;
  }
}
