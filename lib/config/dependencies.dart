import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/repositories/integrity/integrity_repository.dart';
import '../data/repositories/location/location_repository.dart';
import '../data/repositories/location/location_repository_impl.dart';
import '../data/repositories/session/remote_session_repository.dart'
    show ApiAuthBridge;
import '../data/services/api/api_client.dart';
import '../data/services/device_id_service.dart';
import '../data/services/device_signals_service.dart';
import '../data/services/pdf_render_service.dart';
import '../data/services/pdf_save_service.dart';
import '../data/services/screen_security_service.dart';
import '../data/services/location_service.dart';
import '../data/services/secure_store.dart';
import '../domain/use_cases/check_location_use_case.dart';
import '../domain/use_cases/verify_integrity_use_case.dart';
import '../utils/wib_time.dart';
import 'app_config.dart';
import 'app_foreground_notifier.dart';
import 'feature_providers/account_providers.dart';
import 'feature_providers/auth_providers.dart';
import 'feature_providers/home_providers.dart';
import 'feature_providers/leave_providers.dart';
import 'feature_providers/records_providers.dart';

export 'app_config.dart';

List<SingleChildWidget> get _sharedProviders => [
  ChangeNotifierProvider<AppForegroundNotifier>(
    create: (_) => AppForegroundNotifier(),
  ),
  ChangeNotifierProvider<ServerClock>(create: (_) => ServerClock()),
  ChangeNotifierProvider<IntegrityRepository>(
    create: (_) => IntegrityRepository(),
  ),
  Provider<LocationService>(create: (_) => LocationService()),
  Provider<DeviceSignalsService>(create: (_) => DeviceSignalsService()),
  // Payslip preview: draw the PDF, save it where the user picks, and block
  // screenshots while it is open. Platform services, the same in demo and live.
  Provider<PdfRenderService>(create: (_) => PdfxRenderService()),
  Provider<PdfSaveService>(create: (_) => MethodChannelPdfSaveService()),
  Provider<ScreenSecurityService>(
    create: (_) => MethodChannelScreenSecurityService(),
  ),
  Provider<SecureStore>(create: (_) => FlutterSecureStore()),
  Provider<LocationRepository>(
    create: (context) => LocationRepositoryImpl(
      locationService: context.read(),
      deviceSignalsService: context.read(),
    ),
  ),
  Provider<CheckLocationUseCase>(
    create: (context) =>
        CheckLocationUseCase(locationRepository: context.read()),
  ),
  Provider<VerifyIntegrityUseCase>(
    create: (context) => VerifyIntegrityUseCase(
      checkLocationUseCase: context.read(),
      locationRepository: context.read(),
      integrityRepository: context.read(),
    ),
  ),
];

/// Dependencies using fake/local repositories for development and demos.
///
/// Order matters: a provider can only read the ones above it. Infrastructure
/// first, then each feature's list.
List<SingleChildWidget> get providersDevelopment => [
  Provider<AppConfig>.value(
    value: AppConfig.fromEnvironment(useFakeRepositories: true),
  ),
  ..._sharedProviders,
  ...authProvidersDevelopment(),
  ...accountProvidersDevelopment(),
  ...homeProvidersDevelopment(),
  ...recordsProvidersDevelopment(),
  ...leaveProvidersDevelopment(),
];

/// Dependencies using remote API repositories for production.
List<SingleChildWidget> get providersRemote {
  final config = AppConfig.fromEnvironment(useFakeRepositories: false);
  final baseUri = config.baseUri;

  return [
    Provider<AppConfig>.value(value: config),
    ..._sharedProviders,
    Provider<DeviceIdService>(
      create: (context) => DeviceIdService(
        secureStore: context.read(),
        appConfig: context.read(),
      ),
    ),
    if (baseUri != null) ...[
      Provider<ApiAuthBridge>(create: (_) => ApiAuthBridge()),
      Provider<ApiClient>(
        create: (context) {
          final bridge = context.read<ApiAuthBridge>();
          return ApiClient(
            baseUri: baseUri,
            tokenProvider: () => bridge.token,
            deviceIdProvider: () => bridge.deviceId,
            onSessionLost: (error) => bridge.onSessionLost?.call(error),
            serverClock: context.read<ServerClock>(),
          );
        },
        dispose: (_, client) => client.dispose(),
      ),
      ...authProvidersRemote(),
      ...accountProvidersRemote(),
      ...homeProvidersRemote(),
      ...recordsProvidersRemote(),
      ...leaveProvidersRemote(),
    ],
  ];
}
