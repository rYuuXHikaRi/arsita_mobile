import 'package:arsita_mobile/domain/models/attendance.dart';
import 'package:arsita_mobile/ui/home/daily_quotes.dart';
import 'package:arsita_mobile/ui/home/home_strings.dart';
import 'package:arsita_mobile/ui/home/view_models/home_viewmodel.dart';
import 'package:arsita_mobile/ui/scan/view_models/scan_viewmodel.dart';
import 'package:arsita_mobile/utils/wib_time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_attendance_repository.dart';
import '../../../testing/fakes/fake_profile_repository.dart';
import '../../../testing/fakes/fake_session_repository.dart';

void main() {
  group('HomeViewModel', () {
    late FakeAttendanceRepository attendanceRepo;
    late FakeProfileRepository profileRepo;
    late FakeSessionRepository sessionRepo;
    late ServerClock clock;

    setUp(() {
      attendanceRepo = FakeAttendanceRepository();
      profileRepo = FakeProfileRepository();
      sessionRepo = FakeSessionRepository();
      clock = ServerClock(
        fallbackWallClock: () => DateTime.utc(2026, 12, 14, 2, 0),
      );
    });

    test(
      'computes Jam Masuk, Jam Pulang, and night-shift line from history and open_since',
      () async {
        final openSince = WibTime.parse('2026-12-13T21:30:00');
        attendanceRepo.setToday(
          TodayScheduleStatus(
            status: TodayAttendanceStatus.sudahMasuk,
            openSince: openSince,
            lastScan: openSince,
            earliestCheckout: openSince.add(const Duration(hours: 3)),
            scheduleDate: '2026-12-14',
            scheduleSource: 'divisi',
            shifts: [
              ScheduleShift(
                shift: 3,
                start: openSince,
                end: WibTime.parse('2026-12-14T07:30:00'),
              ),
            ],
          ),
        );
        attendanceRepo.setHistory([
          AttendanceHistoryRecord(
            id: 99,
            scannedAt: openSince,
            status: 'masuk',
            type: 'qr',
            autoClosed: false,
          ),
        ]);

        final vm = HomeViewModel(
          attendanceRepository: attendanceRepo,
          profileRepository: profileRepo,
          sessionRepository: sessionRepo,
          serverClock: clock,
        );
        addTearDown(vm.dispose);

        await vm.load();

        expect(vm.jamMasuk, '21:30');
        expect(vm.jamPulang, isNull);
        expect(vm.nightShiftStartDate, '2026-12-13');
        expect(vm.dailyQuote, isNotNull);
      },
    );

    test(
      'Presensi Lengkap disables button only when 1 shift is sudahPulang',
      () async {
        attendanceRepo.setToday(
          TodayScheduleStatus(
            status: TodayAttendanceStatus.sudahPulang,
            openSince: null,
            lastScan: WibTime.parse('2026-12-14T17:02:00'),
            earliestCheckout: null,
            scheduleDate: '2026-12-14',
            scheduleSource: 'individu',
            shifts: [
              ScheduleShift(
                shift: 1,
                start: WibTime.parse('2026-12-14T08:00:00'),
                end: WibTime.parse('2026-12-14T17:00:00'),
              ),
            ],
          ),
        );

        final vmOneShift = HomeViewModel(
          attendanceRepository: attendanceRepo,
          profileRepository: profileRepo,
          sessionRepository: sessionRepo,
          serverClock: clock,
        );
        addTearDown(vmOneShift.dispose);
        await vmOneShift.load();
        expect(vmOneShift.scanButtonMode, HomeScanButtonMode.complete);

        // Two shifts: stays enabled because the server decides.
        attendanceRepo.setToday(
          TodayScheduleStatus(
            status: TodayAttendanceStatus.sudahPulang,
            openSince: null,
            lastScan: WibTime.parse('2026-12-14T14:00:00'),
            earliestCheckout: null,
            scheduleDate: '2026-12-14',
            scheduleSource: 'divisi',
            shifts: [
              ScheduleShift(
                shift: 1,
                start: WibTime.parse('2026-12-14T07:00:00'),
                end: WibTime.parse('2026-12-14T14:00:00'),
              ),
              ScheduleShift(
                shift: 2,
                start: WibTime.parse('2026-12-14T14:00:00'),
                end: WibTime.parse('2026-12-14T21:00:00'),
              ),
            ],
          ),
        );

        final vmTwoShifts = HomeViewModel(
          attendanceRepository: attendanceRepo,
          profileRepository: profileRepo,
          sessionRepository: sessionRepo,
          serverClock: clock,
        );
        addTearDown(vmTwoShifts.dispose);
        await vmTwoShifts.load();
        expect(vmTwoShifts.scanButtonMode, HomeScanButtonMode.ready);
      },
    );

    test(
      'handleScanOutcome updates button for stopped and cooldown states',
      () async {
        final vm = HomeViewModel(
          attendanceRepository: attendanceRepo,
          profileRepository: profileRepo,
          sessionRepository: sessionRepo,
          serverClock: clock,
        );
        addTearDown(vm.dispose);

        await vm.load();
        expect(vm.scanButtonMode, HomeScanButtonMode.ready);

        await vm.handleScanOutcome(
          const ScanScreenOutcome(kind: ScanReturnKind.stopped),
        );
        expect(vm.scanButtonMode, HomeScanButtonMode.retry);

        await vm.handleScanOutcome(
          const ScanScreenOutcome(
            kind: ScanReturnKind.cooldown,
            message: 'Tunggu',
            cooldownSeconds: 20,
          ),
        );
        expect(vm.scanButtonMode, HomeScanButtonMode.cooldown);
        expect(vm.cooldownSeconds, 20);
      },
    );
  });

  group('HomeViewModel forgotten clock-out', () {
    late FakeAttendanceRepository attendanceRepo;
    final now = WibTime.parse('2026-12-21T12:34:00');

    setUp(() => attendanceRepo = FakeAttendanceRepository());

    HomeViewModel buildViewModel() {
      final vm = HomeViewModel(
        attendanceRepository: attendanceRepo,
        profileRepository: FakeProfileRepository(),
        sessionRepository: FakeSessionRepository(),
        serverClock: ServerClock(fallbackWallClock: () => now),
      );
      addTearDown(vm.dispose);
      return vm;
    }

    TodayScheduleStatus today(
      TodayAttendanceStatus status, {
      DateTime? openSince,
      bool? openForgotten,
    }) {
      return TodayScheduleStatus(
        status: status,
        openSince: openSince,
        lastScan: openSince,
        earliestCheckout: null,
        scheduleDate: '2026-12-21',
        scheduleSource: 'individu',
        shifts: [
          ScheduleShift(
            shift: 1,
            start: WibTime.parse('2026-12-21T07:30:00'),
            end: WibTime.parse('2026-12-21T14:30:00'),
          ),
        ],
        openForgotten: openForgotten,
      );
    }

    AttendanceHistoryRecord record(
      int id,
      String at,
      String status, {
      bool autoClosed = false,
    }) {
      return AttendanceHistoryRecord(
        id: id,
        scannedAt: WibTime.parse(at),
        status: status,
        type: 'qr',
        autoClosed: autoClosed,
      );
    }

    // The server flag and the fallback for an API without it.
    for (final flag in [true, null]) {
      test('3 days old: date, notice, ready (open_forgotten: $flag)', () async {
        attendanceRepo.setToday(
          today(
            TodayAttendanceStatus.sudahMasuk,
            openSince: WibTime.parse('2026-12-18T20:33:00'),
            openForgotten: flag,
          ),
        );
        final vm = buildViewModel();

        await vm.load();

        expect(vm.jamMasuk, '18 Des 20:33');
        expect(vm.jamPulang, isNull);
        expect(vm.isCheckOutForgotten, isTrue);
        expect(vm.nightShiftStartDate, isNull);
        expect(vm.scanButtonMode, HomeScanButtonMode.ready);
      });
    }

    for (final flag in [false, null]) {
      test('overnight under 13 h: no notice (open_forgotten: $flag)', () async {
        attendanceRepo.setToday(
          today(
            TodayAttendanceStatus.sudahMasuk,
            openSince: WibTime.parse('2026-12-20T23:45:00'),
            openForgotten: flag,
          ),
        );
        final vm = buildViewModel();

        await vm.load();

        expect(vm.jamMasuk, '23:45');
        expect(vm.isCheckOutForgotten, isFalse);
        expect(vm.nightShiftStartDate, '2026-12-20');
      });
    }

    // A plain closing check-out (its check-in is older than the history
    // window, or is yesterday's) and one the server marked.
    final closings = {
      'check-in before yesterday': [record(2, '2026-12-21T12:34:00', 'pulang')],
      'check-in yesterday': [
        record(1, '2026-12-20T07:30:00', 'masuk'),
        record(2, '2026-12-21T12:34:00', 'pulang'),
      ],
      'auto_closed': [
        record(2, '2026-12-21T12:34:00', 'pulang', autoClosed: true),
      ],
    };
    for (final MapEntry(key: name, value: records) in closings.entries) {
      testWidgets('after a closing scan ($name): no Pulang, ready', (
        tester,
      ) async {
        attendanceRepo.setToday(today(TodayAttendanceStatus.belum));
        attendanceRepo.setHistory(records);
        final vm = buildViewModel();

        await vm.handleScanOutcome(
          const ScanScreenOutcome(
            kind: ScanReturnKind.autoClosed,
            cooldownSeconds: 10,
          ),
        );

        expect(vm.jamMasuk, isNull);
        expect(vm.jamPulang, isNull);
        expect(vm.scanButtonMode, HomeScanButtonMode.cooldown);

        await tester.pump(const Duration(seconds: 10));
        expect(vm.scanButtonMode, HomeScanButtonMode.ready);
      });
    }

    test('a normal check-out today still gives complete', () async {
      attendanceRepo.setToday(today(TodayAttendanceStatus.sudahPulang));
      attendanceRepo.setHistory([
        record(1, '2026-12-21T07:25:00', 'masuk'),
        record(2, '2026-12-21T12:30:00', 'pulang'),
      ]);
      final vm = buildViewModel();

      await vm.load();

      expect(vm.jamMasuk, '07:25');
      expect(vm.jamPulang, '12:30');
      expect(vm.scanButtonMode, HomeScanButtonMode.complete);
    });
  });

  group('DailyQuotes', () {
    test('picks greeting by WIB hour (04-11, 11-15, 15-18, 18-04)', () {
      expect(
        DailyQuotes.forContext(
          nowInstant: WibTime.parse('2026-12-14T08:00:00'),
          userName: 'Siti',
          shiftNumber: 1,
          checkedOut: false,
        ).greeting,
        'Selamat pagi, Siti',
      );
      expect(
        DailyQuotes.forContext(
          nowInstant: WibTime.parse('2026-12-14T12:00:00'),
          userName: 'Siti',
          shiftNumber: 1,
          checkedOut: false,
        ).greeting,
        'Selamat siang, Siti',
      );
      expect(
        DailyQuotes.forContext(
          nowInstant: WibTime.parse('2026-12-14T16:00:00'),
          userName: 'Siti',
          shiftNumber: 2,
          checkedOut: false,
        ).greeting,
        'Selamat sore, Siti',
      );
      expect(
        DailyQuotes.forContext(
          nowInstant: WibTime.parse('2026-12-14T22:00:00'),
          userName: 'Siti',
          shiftNumber: 3,
          checkedOut: false,
        ).greeting,
        'Selamat malam, Siti',
      );
    });

    test('resolves shift from shiftNames map, then check-in time fallback', () {
      expect(HomeStrings.shiftNames, {1: 'Pagi', 2: 'Sore', 3: 'Malam'});
      expect(
        DailyQuotes.resolveShiftKey(
          nowInstant: WibTime.parse('2026-12-14T15:00:00'),
          shiftNumber: 2,
        ),
        'sore',
      );
      expect(
        DailyQuotes.resolveShiftKey(
          nowInstant: WibTime.parse('2026-12-14T16:00:00'),
          shiftNumber: null,
          checkInTime: WibTime.parse('2026-12-14T07:20:00'),
        ),
        'pagi',
      );
      expect(
        DailyQuotes.resolveShiftKey(
          nowInstant: WibTime.parse('2026-12-14T20:00:00'),
          shiftNumber: null,
          checkInTime: WibTime.parse('2026-12-14T14:25:00'),
        ),
        'sore',
      );
      expect(
        DailyQuotes.resolveShiftKey(
          nowInstant: WibTime.parse('2026-12-14T23:00:00'),
          shiftNumber: null,
          checkInTime: WibTime.parse('2026-12-14T21:15:00'),
        ),
        'malam',
      );
    });

    test('detects late check-in and supports national holiday quote pool', () {
      expect(
        DailyQuotes.isLateCheckIn(
          checkInTime: WibTime.parse('2026-12-14T07:45:00'),
          scheduledStart: WibTime.parse('2026-12-14T07:30:00'),
        ),
        isTrue,
      );
      final holidayEntry = DailyQuotes.forContext(
        nowInstant: WibTime.parse('2026-12-25T08:00:00'),
        userName: 'Budi',
        shiftNumber: 1,
        checkedOut: false,
        isHoliday: true,
      );
      expect(holidayEntry.quote, isIn(DailyQuotes.holidayMasukQuotes));
    });
  });
}
