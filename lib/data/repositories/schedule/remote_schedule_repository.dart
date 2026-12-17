import '../../../domain/models/attendance.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/schedule_dto.dart';
import 'schedule_repository.dart';

/// API-backed [ScheduleRepository] reading `GET /v1/schedule`.
class RemoteScheduleRepository implements ScheduleRepository {
  RemoteScheduleRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<Result<List<ScheduleDay>>> month({
    required int year,
    required int month,
  }) async {
    final lastDay = DateTime(year, month + 1, 0).day;
    final from = '${_pad(year, 4)}-${_pad(month, 2)}-01';
    final to = '${_pad(year, 4)}-${_pad(month, 2)}-${_pad(lastDay, 2)}';

    final result = await _apiClient.get(
      '/v1/schedule',
      queryParameters: {'from': from, 'to': to},
      fromJson: ScheduleResponseDto.fromJson,
    );

    switch (result) {
      case Ok<ScheduleResponseDto>(:final value):
        return Result.ok(
          List<ScheduleDay>.unmodifiable(
            value.days.map(
              (day) => ScheduleDay(
                date: day.date,
                source: day.source,
                shifts: List<ScheduleShift>.unmodifiable(
                  day.shifts.map(
                    (s) => ScheduleShift(
                      shift: s.shift,
                      start: s.start,
                      end: s.end,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      case Error<ScheduleResponseDto>(:final error):
        return Result.error(error);
    }
  }

  static String _pad(int value, int width) =>
      value.toString().padLeft(width, '0');
}
