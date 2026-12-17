import 'package:arsita_mobile/config/demo_attendance_repository.dart';
import 'package:arsita_mobile/domain/models/attendance.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter_test/flutter_test.dart';

ScanSubmission get _scan => const ScanSubmission(
  token: 'DEMO',
  scanId: 'id',
  lat: 0,
  lng: 0,
  accuracy: 5,
  isMock: false,
);

T _ok<T>(Result<T> r) => (r as Ok<T>).value;

void main() {
  late ServerClock clock;
  late DemoAttendanceRepository repo;

  setUp(() {
    clock = ServerClock();
    repo = DemoAttendanceRepository(serverClock: clock);
  });

  test('monthHistory is empty before any scan', () async {
    final now = WibTime.toWibWall(clock.now());
    expect(
      _ok(await repo.monthHistory(year: now.year, month: now.month)),
      isEmpty,
    );
  });

  test('monthHistory holds scans of the current month only', () async {
    await repo.submitScan(_scan);
    final now = WibTime.toWibWall(clock.now());
    expect(
      _ok(await repo.monthHistory(year: now.year, month: now.month)),
      hasLength(1),
    );
    expect(_ok(await repo.monthHistory(year: now.year - 1, month: 1)), isEmpty);
  });

  test('summary counts a day once, even after check-out', () async {
    await repo.submitScan(_scan); // masuk
    await repo.submitScan(_scan); // pulang
    final today = WibTime.formatIsoDate(clock.now());
    final summary = _ok(await repo.summary(from: today, to: today));
    expect(summary.daysPresent, 1);
    expect(summary.days.single.date, today);
    expect(summary.days.single.scheduledEnd, isNotNull);
  });

  test('summary outside the range is empty', () async {
    await repo.submitScan(_scan);
    final summary = _ok(
      await repo.summary(from: '2000-01-01', to: '2000-01-31'),
    );
    expect(summary.daysPresent, 0);
    expect(summary.days, isEmpty);
  });
}
