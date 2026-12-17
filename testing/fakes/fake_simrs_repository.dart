import 'package:arsita_mobile/data/repositories/simrs/simrs_repository.dart';
import 'package:arsita_mobile/domain/models/simrs_access.dart';
import 'package:arsita_mobile/utils/result.dart';

/// Configurable fake [SimrsRepository] for unit and widget tests.
class FakeSimrsRepository implements SimrsRepository {
  FakeSimrsRepository({this.isDemoMode = true});

  @override
  final bool isDemoMode;

  Result<SimrsAccessInfo> nextAccessResult = const Result.ok(
    SimrsAccessInfo(
      eligible: true,
      eligibilityMessage:
          'Tekan Mulai Scan, lalu arahkan kamera ke QR Akses SIMRS.',
      employeeName: 'Pegawai Uji',
      qrRequired: true,
      loginMode: 'qr',
      locationRequired: true,
    ),
  );

  Result<String> nextActionResult = const Result.ok(
    'Simulasi berhasil: akses SIMRS disetujui (mode demo).',
  );

  int fetchCalls = 0;
  int actionCalls = 0;

  @override
  Future<Result<SimrsAccessInfo>> fetchAccessInfo() async {
    fetchCalls++;
    return nextAccessResult;
  }

  @override
  Future<Result<String>> runReservedAction() async {
    actionCalls++;
    return nextActionResult;
  }
}
