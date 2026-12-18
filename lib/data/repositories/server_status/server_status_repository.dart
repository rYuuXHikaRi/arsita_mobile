import '../../../domain/models/server_health.dart';
import '../../../utils/result.dart';

/// Asks the server whether it is reachable and accepts writes
/// (`GET /health`, no login needed). Holds no state.
///
/// An [Error] means the server could not be reached or did not answer in the
/// expected shape.
abstract class ServerStatusRepository {
  Future<Result<ServerHealth>> check();
}
