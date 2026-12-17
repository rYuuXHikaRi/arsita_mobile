import 'dart:math';

import '../../../domain/models/simrs_access.dart';
import '../../../utils/result.dart';
import '../../services/api/api_exception.dart';
import 'simrs_repository.dart';

/// Demo-mode [SimrsRepository] (`AppConfig.useFakeRepositories`).
///
/// Follows Decision D4: unbuilt SIMRS scan/history steps produce a random
/// success or failure in demo mode (or a deterministic [forcedSuccess] in tests).
class DemoSimrsRepository implements SimrsRepository {
  DemoSimrsRepository({Random? random, bool? forcedSuccess})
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
        eligibilityMessage:
            'Tekan Mulai Scan, lalu arahkan kamera ke QR Akses SIMRS.',
        employeeName: 'Pegawai Simulasi',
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
      return const Result.ok(
        'Simulasi berhasil: akses SIMRS disetujui (mode demo).',
      );
    }
    return const Result.error(
      ApiException(
        code: ApiErrorCode.simrsUnavailable,
        message: 'Simulasi gagal: pemindaian QR SIMRS tidak dapat diproses.',
      ),
    );
  }
}
