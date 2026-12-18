import 'package:arsita_mobile/data/repositories/server_status/server_status_repository.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/domain/models/server_health.dart';
import 'package:arsita_mobile/utils/result.dart';

/// Scriptable [ServerStatusRepository]: set [next] before the call.
class FakeServerStatusRepository implements ServerStatusRepository {
  Result<ServerHealth> next = const Result.ok(
    ServerHealth(writesEnabled: true),
  );
  int checkCalls = 0;

  void setUnreachable() => next = Result.error(
    const ApiException(code: ApiErrorCode.offline, message: 'offline'),
  );

  void setReadOnly() =>
      next = const Result.ok(ServerHealth(writesEnabled: false));

  @override
  Future<Result<ServerHealth>> check() async {
    checkCalls++;
    return next;
  }
}
