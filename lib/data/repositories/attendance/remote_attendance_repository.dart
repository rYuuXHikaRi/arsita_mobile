import '../../../domain/models/attendance.dart';
import '../../../utils/iso_date.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_exception.dart';
import '../../services/api/models/attendance_dto.dart';
import '../../services/api/models/schedule_dto.dart';
import 'attendance_repository.dart';

/// API-backed [AttendanceRepository] talking to the ARSITA Rust server.
class RemoteAttendanceRepository implements AttendanceRepository {
  RemoteAttendanceRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<Result<TodayScheduleStatus>> today() async {
    final result = await _apiClient.get(
      '/v1/schedule/today',
      fromJson: ScheduleTodayResponseDto.fromJson,
    );

    switch (result) {
      case Ok<ScheduleTodayResponseDto>(:final value):
        return Result.ok(
          TodayScheduleStatus(
            status: TodayAttendanceStatus.fromApi(value.status),
            openSince: value.openSince,
            lastScan: value.lastScan,
            earliestCheckout: value.earliestCheckout,
            scheduleDate: value.schedule.date,
            scheduleSource: value.schedule.source,
            shifts: value.schedule.shifts
                .map(
                  (s) =>
                      ScheduleShift(shift: s.shift, start: s.start, end: s.end),
                )
                .toList(),
            openForgotten: value.openForgotten,
          ),
        );
      case Error<ScheduleTodayResponseDto>(:final error):
        return Result.error(error);
    }
  }

  @override
  Future<Result<List<AttendanceHistoryRecord>>> history({
    required String from,
    required String to,
    int page = 1,
    int perPage = 20,
  }) async {
    final result = await _apiClient.get(
      '/v1/attendance/history',
      queryParameters: {
        'from': from,
        'to': to,
        'page': '$page',
        'per_page': '$perPage',
      },
      fromJson: AttendanceHistoryResponseDto.fromJson,
    );

    switch (result) {
      case Ok<AttendanceHistoryResponseDto>(:final value):
        return Result.ok(
          value.records
              .map(
                (r) => AttendanceHistoryRecord(
                  id: r.id,
                  scannedAt: r.scannedAt,
                  status: r.status,
                  type: r.type,
                  autoClosed: r.autoClosed,
                ),
              )
              .toList(),
        );
      case Error<AttendanceHistoryResponseDto>(:final error):
        return Result.error(error);
    }
  }

  /// Most pages [monthHistory] reads. A month holds a few hundred scans at
  /// most, so reaching this means the server keeps answering `has_more`.
  static const int _maxHistoryPages = 20;
  static const int _historyPageSize = 100;

  @override
  Future<Result<List<AttendanceHistoryRecord>>> monthHistory({
    required int year,
    required int month,
  }) async {
    final lastDay = DateTime(year, month + 1, 0).day;
    final from = '${_pad(year, 4)}-${_pad(month, 2)}-01';
    final to = '${_pad(year, 4)}-${_pad(month, 2)}-${_pad(lastDay, 2)}';

    final records = <AttendanceHistoryRecord>[];
    for (var page = 1; page <= _maxHistoryPages; page++) {
      final result = await _apiClient.get(
        '/v1/attendance/history',
        queryParameters: {
          'from': from,
          'to': to,
          'page': '$page',
          'per_page': '$_historyPageSize',
        },
        fromJson: AttendanceHistoryResponseDto.fromJson,
      );
      switch (result) {
        case Ok<AttendanceHistoryResponseDto>(:final value):
          records.addAll(
            value.records.map(
              (r) => AttendanceHistoryRecord(
                id: r.id,
                scannedAt: r.scannedAt,
                status: r.status,
                type: r.type,
                autoClosed: r.autoClosed,
              ),
            ),
          );
          if (!value.hasMore) {
            return Result.ok(
              List<AttendanceHistoryRecord>.unmodifiable(records),
            );
          }
        case Error<AttendanceHistoryResponseDto>(:final error):
          return Result.error(error);
      }
    }
    return const Result.error(ApiException.unreadableResponse());
  }

  static String _pad(int value, int width) =>
      value.toString().padLeft(width, '0');

  @override
  Future<Result<AttendanceSummary>> summary({
    required String from,
    required String to,
  }) async {
    final result = await _apiClient.get(
      '/v1/attendance/summary',
      queryParameters: {'from': from, 'to': to},
      fromJson: AttendanceSummaryResponseDto.fromJson,
    );

    switch (result) {
      case Ok<AttendanceSummaryResponseDto>(:final value):
        return Result.ok(
          AttendanceSummary(
            days: List<AttendanceSummaryDay>.unmodifiable(
              value.days.map(
                (d) => AttendanceSummaryDay(
                  date: d.date,
                  firstIn: d.firstIn,
                  scheduledEnd: d.scheduledEnd,
                ),
              ),
            ),
            daysPresent: value.daysPresent,
          ),
        );
      case Error<AttendanceSummaryResponseDto>(:final error):
        return Result.error(error);
    }
  }

  @override
  Future<Result<MonthlyRecap>> monthlyRecap({
    required int year,
    required int month,
  }) async {
    final result = await _apiClient.get(
      '/v1/attendance/monthly',
      queryParameters: {'month': IsoDate.month(year, month)},
      fromJson: MonthlyRecapResponseDto.fromJson,
    );

    switch (result) {
      case Ok<MonthlyRecapResponseDto>(:final value):
        return Result.ok(
          MonthlyRecap(
            lateMinutesByDate: Map<String, int>.unmodifiable({
              for (final day in value.days) day.date: day.lateMinutes,
            }),
          ),
        );
      case Error<MonthlyRecapResponseDto>(:final error):
        return Result.error(error);
    }
  }

  @override
  Future<Result<ScanResult>> submitScan(ScanSubmission submission) async {
    final dto = AttendanceScanRequestDto(
      token: submission.token,
      scanId: submission.scanId,
      lat: submission.lat,
      lng: submission.lng,
      accuracy: submission.accuracy,
      provider: submission.provider,
      isMock: submission.isMock,
    );

    final result = await _apiClient.post(
      '/v1/attendance/scan',
      body: dto.toJson(),
      fromJson: AttendanceScanResponseDto.fromJson,
    );

    switch (result) {
      case Ok<AttendanceScanResponseDto>(:final value):
        return Result.ok(
          ScanResult(
            attendanceId: value.attendanceId,
            status: value.status,
            scannedAt: value.scannedAt,
            autoClosed: value.autoClosed,
            message: value.message,
            retryAfterSeconds: value.retryAfterSeconds,
          ),
        );
      case Error<AttendanceScanResponseDto>(:final error):
        return Result.error(error);
    }
  }
}
