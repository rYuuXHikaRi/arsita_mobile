import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../data/repositories/leave/leave_repository.dart';
import '../../data/repositories/leave/remote_leave_repository.dart';
import '../../utils/wib_time.dart';
import '../demo_leave_repository.dart';

/// Pengajuan (leave and manual attendance) providers. Owner: the Pengajuan
/// track.
///
/// Provides [LeaveRepository].
List<SingleChildWidget> leaveProvidersDevelopment() => [
  Provider<LeaveRepository>(
    create: (context) =>
        DemoLeaveRepository(serverClock: context.read<ServerClock>()),
  ),
];

/// Same providers backed by the REST API. Needs `ApiClient` above it.
List<SingleChildWidget> leaveProvidersRemote() => [
  Provider<LeaveRepository>(
    create: (context) => RemoteLeaveRepository(apiClient: context.read()),
  ),
];
