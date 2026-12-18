import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../data/repositories/session/remote_session_repository.dart';
import '../../data/repositories/session/session_repository.dart';
import '../../data/repositories/server_status/remote_server_status_repository.dart';
import '../../data/repositories/server_status/server_status_repository.dart';
import '../demo_server_status_repository.dart';
import '../demo_session_repository.dart';
import '../../utils/wib_time.dart';

/// Sign-in and session providers. Owner: the Login and shell track.
///
/// Provides [SessionRepository]. Read by the router redirect and by every
/// screen that needs the signed-in user.
List<SingleChildWidget> authProvidersDevelopment() => [
  Provider<ServerStatusRepository>(create: (_) => DemoServerStatusRepository()),
  ChangeNotifierProvider<SessionRepository>(
    create: (context) =>
        DemoSessionRepository(serverClock: context.read<ServerClock>()),
  ),
];

/// Same providers backed by the REST API. Needs `ApiClient`, `ApiAuthBridge`,
/// `SecureStore`, `DeviceIdService` and `ServerClock` above it.
List<SingleChildWidget> authProvidersRemote() => [
  Provider<ServerStatusRepository>(
    create: (context) =>
        RemoteServerStatusRepository(apiClient: context.read()),
  ),
  ChangeNotifierProvider<SessionRepository>(
    create: (context) => RemoteSessionRepository(
      apiClient: context.read(),
      secureStore: context.read(),
      deviceIdService: context.read(),
      serverClock: context.read(),
      authBridge: context.read(),
    ),
  ),
];
