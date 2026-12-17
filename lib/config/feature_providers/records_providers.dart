import 'package:provider/single_child_widget.dart';

/// Riwayat and Jadwal providers. Owner: the Riwayat and Jadwal track.
///
/// Empty for now: month history and summary are methods of
/// `AttendanceRepository`, which `home_providers.dart` provides. The track adds
/// its schedule and holiday repositories here.
List<SingleChildWidget> recordsProvidersDevelopment() => const [];

/// Same providers backed by the REST API.
List<SingleChildWidget> recordsProvidersRemote() => const [];
