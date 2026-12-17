import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../data/repositories/holiday/asset_holiday_repository.dart';
import '../../data/repositories/holiday/holiday_repository.dart';
import '../../data/repositories/schedule/demo_schedule_repository.dart';
import '../../data/repositories/schedule/remote_schedule_repository.dart';
import '../../data/repositories/schedule/schedule_repository.dart';
import '../../domain/use_cases/build_attendance_month_use_case.dart';

/// Riwayat and Jadwal providers. Owner: the Riwayat and Jadwal track.
List<SingleChildWidget> recordsProvidersDevelopment() => [
  Provider<ScheduleRepository>(create: (_) => const DemoScheduleRepository()),
  Provider<HolidayRepository>(create: (_) => AssetHolidayRepository()),
  Provider<BuildAttendanceMonthUseCase>(
    create: (_) => const BuildAttendanceMonthUseCase(),
  ),
];

/// Same providers backed by the REST API. Needs `ApiClient` above it.
List<SingleChildWidget> recordsProvidersRemote() => [
  Provider<ScheduleRepository>(
    create: (context) => RemoteScheduleRepository(apiClient: context.read()),
  ),
  Provider<HolidayRepository>(create: (_) => AssetHolidayRepository()),
  Provider<BuildAttendanceMonthUseCase>(
    create: (_) => const BuildAttendanceMonthUseCase(),
  ),
];
