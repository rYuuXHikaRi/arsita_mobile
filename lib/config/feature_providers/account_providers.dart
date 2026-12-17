import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../data/repositories/pin/pin_repository.dart';
import '../../data/repositories/pin/remote_pin_repository.dart';
import '../../data/repositories/profile/profile_repository.dart';
import '../../data/repositories/profile/remote_profile_repository.dart';
import '../demo_pin_repository.dart';
import '../demo_profile_repository.dart';

/// Account and payslip providers. Owner: the Akun and Slip Gaji track.
///
/// Provides [ProfileRepository]. The payslip track adds its repository here.
List<SingleChildWidget> accountProvidersDevelopment() => [
  ChangeNotifierProvider<ProfileRepository>(
    create: (_) => DemoProfileRepository(),
  ),
  Provider<PinRepository>(create: (_) => DemoPinRepository()),
];

/// Same providers backed by the REST API. Needs `ApiClient` above it.
List<SingleChildWidget> accountProvidersRemote() => [
  ChangeNotifierProvider<ProfileRepository>(
    create: (context) => RemoteProfileRepository(apiClient: context.read()),
  ),
  Provider<PinRepository>(
    create: (context) => RemotePinRepository(apiClient: context.read()),
  ),
];
