import '../data/repositories/server_status/server_status_repository.dart';
import '../domain/models/server_health.dart';
import '../utils/result.dart';

/// [ServerStatusRepository] for demo builds: there is no server, so it always
/// says "reachable, writes on".
class DemoServerStatusRepository implements ServerStatusRepository {
  @override
  Future<Result<ServerHealth>> check() async =>
      const Result.ok(ServerHealth(writesEnabled: true));
}
