# T2 report: Riwayat and Jadwal
Date: 2026-12-17   Branch: `track/t2-records`   Worktree: `~/arsita-wt/s2`   Seat: S2

Nothing is committed. `tool/verify.sh` was not run and no APK was built (gate G3 human step).

## What changed

- **Audit (`02-audit/riwayat.md`, `02-audit/jadwal.md`):** Documented 15 Riwayat parity rows (`R-01`–`R-15`), 10 Jadwal parity rows (`J-01`–`J-10`), placeholder replacements, kit/token gaps, and the evidence-backed decision not to replace `BuildAttendanceMonthUseCase` with `GET /v1/attendance/monthly`.
- **Schedule repository (`lib/data/repositories/schedule/`):**
  - `schedule_repository.dart`: `ScheduleDay` and abstract `ScheduleRepository.month(year, month)` reusing `ScheduleShift`.
  - `remote_schedule_repository.dart`: calls `GET /v1/schedule?from=YYYY-MM-01&to=YYYY-MM-<lastDay>` using `ScheduleResponseDto`.
  - `demo_schedule_repository.dart`: deterministic Mon–Thu Shift 1 (`07:30–14:30`), Fri `shift: null` (`07:30–16:30`), Sat–Sun empty.
  - `testing/fakes/fake_schedule_repository.dart`: configurable fake for tests.
- **Holiday repository & HUT Sitanala config (`lib/data/repositories/holiday/`):**
  - `holiday_repository.dart`: `HolidayEntry` and abstract `HolidayRepository.holidaysForYear(int year)` (D2 hybrid).
  - `asset_holiday_repository.dart`: reads bundled `assets/data/holidays-id.json` (`2025–2027`), caches in memory, returns empty list for years outside the file.
  - `sitanala_config.dart`: single `SitanalaConfig.foundingDate = DateTime(1951, 7, 28)` config value (no date literal in widgets).
  - `testing/fakes/fake_holiday_repository.dart`: configurable fake for tests.
- **Attendance month use case (`lib/domain/use_cases/build_attendance_month_use_case.dart`):**
  - Pure function combining history, schedule, leave, today (server WIB instant), holidays, and `SitanalaSpecialDate` into `AttendanceMonth` / `AttendanceMonthDay`.
  - Chronological `masuk`/`pulang` pairing keyed by check-in WIB date (cross-month night shifts stay on check-in date; orphan `pulang` ignored), two shifts in a day aggregated into one cell with both sessions preserved, `1..240` min lateness (`no schedule -> not late`), `auto_closed` treated as missing check-out, today's open shift marked `inProgress`/`inProgressLate` (not missing yet), leave priority `Disetujui > Menunggu > Ditolak > Dibatalkan`, and cell priority `attendance > leave > holiday > sitanala > sunday > future > emptyPast`.
- **Riwayat & Jadwal UI (`lib/ui/records/`):**
  - `records_strings.dart`: all Indonesian copy, holiday emoji mapper, leave display labels, shift labels (`Shift N` / `Jumat` / `Khusus`).
  - `widgets/dashed_cell_box.dart`: dashed border box for future/empty/no-schedule and pending/cancelled leave cells.
  - `riwayat/`: `RiwayatViewModel` (with `_requestToken` stale-response guard, next-month day-1 checkout fetch, non-fatal schedule/leave degradation), `RiwayatScreen`, `RiwayatDayDetailDialog`, `RiwayatHolidayDetailDialog`.
  - `jadwal/`: `JadwalViewModel` (with `_requestToken` stale-response guard and approved-only leave overlay), `JadwalScreen` (omitting the dead `Libur` legend entry per `ui-design.md:L21`), `JadwalDayDetailDialog`.
- **Wiring (`lib/config/feature_providers/records_providers.dart`, `lib/routing/feature_routes/records_routes.dart`):**
  - Registered `ScheduleRepository` (demo & remote), `HolidayRepository`, and `BuildAttendanceMonthUseCase`.
  - Replaced both `PlaceholderOverlayScreen` routes (`/riwayat`, `/jadwal`) with `RouteViewModelHost` + `RiwayatScreen` / `JadwalScreen` inside `ArsitaOverlayPage`.

## Evidence list

Every UI element, rule, and string traces to:
- **Riwayat dialog, month bar, summary card, legends, calendar grid, banners:** `scan.html:L8285-8352` (HTML), `L1270-1584`, `L2365-2965`, `L3061-3153`, `L3317-4052`, `L4346-4579`, `_web-behaviour/riwayat.md`, `.agents/Design/screenshots/history.png`.
- **Riwayat day detail (`#popupTime`) & `buildKetHtml`:** `scan.html:L8408-8417`, `L1468-1559`, `L3751-3754`, `L10192-10320`, `L10585-10684`, `history-day-late.png`, `history-day-leave.png`.
- **Holiday data, icons, detail modal (`#popupDetailLibur`):** `assets/data/holidays-id.json`, `scan.html:L8355-8369`, `L3405-3550`, `L9008-9474`, `L9788-9826`, `history-holidays.png`.
- **HUT Sitanala (28 July 1951):** `scan.html:L8335-8348`, `L3961-4052`, `L4491-4508`, `L9533-9625`.
- **Attendance rules, lateness, session pairing, night shift:** `scan.html:L10028-10372`, `.agents/plan/05-records.md:L20-29`, `.agents/docs/api-contract.md:L41-73`.
- **Jadwal dialog, legend (3 items), grid, day detail (`#popupJadwalTime`), leave codes:** `scan.html:L8372-8405`, `L1670-1907`, `L2232-2277`, `L4226-4261`, `L11401-11600`, `_web-behaviour/jadwal.md`, `.agents/rules/ui-design.md:L21`, `schedule.png`, `schedule-day.png`.
- **Period picker:** `scan.html:L14568-14690`, `_web-behaviour/period-picker.md`.
- **Decision on `GET /v1/attendance/monthly`:** `../Rust_REST-API/source/src/recap.rs:L1-4, L53-64, L217, L223-237, L280-292`, `.agents/docs/api-contract.md:L52`.

## Reuse statement

- **Reused kit components:** `ArsitaDialog` (plain style), `ArsitaOverlayPage`, `ArsitaCard`, `CalendarMonthBar`, `PeriodPickerDialog`, `MonthCalendarGrid<T>`, `LegendRow`, `StatusBadge`, `LabeledValueRow`, `LeaveTypeStyle` (`LeaveSurface.riwayat` and `LeaveSurface.jadwal`), `AsyncStateBody`, `EmptyView`, `RouteViewModelHost`, `AppColors`, `AppText`, `AppSpacing`, `AppRadii`, `AppSizes`, `AppStrings`, `ErrorMessages`, `WibTime`.
- **Created in `lib/ui/records/`:** `RecordsStrings` (feature strings file), `DashedCellBox` (shared dashed-border cell wrapper for Riwayat & Jadwal, composed from `AppColors`/`AppRadii`), `RiwayatScreen`, `RiwayatDayDetailDialog`, `RiwayatHolidayDetailDialog`, `JadwalScreen`, `JadwalDayDetailDialog`, `RiwayatViewModel`, `JadwalViewModel`.
- **Change requests filed (`05-registry/change-requests.md`):**
  - `CR-T2-1` (`done (kit-v1.1)`): `holiday*`, `sitanala*`, `calendarGrayBorder`, `statusLeavePending*`, `statusLeaveCancelled*` tokens added in `AppColors` and swapped into `riwayat_screen.dart`, `riwayat_day_detail_dialog.dart`, `riwayat_holiday_detail_dialog.dart`, `jadwal_screen.dart`, `dashed_cell_box.dart`, and `records_strings.dart`.
  - `CR-T2-2` (`done (kit-v1.1)`): `StatusBadge.attendance(incomplete)` updated to blue (`#DBEAFE/#1E40AF`, `scan.html:L3751-3754`) in kit; local override removed from `riwayat_day_detail_dialog.dart`.
  - `CR-T2-3` (`done (kit-v1.1)`): `MonthCalendarGrid.leadingBlankBuilder` added in kit; `RiwayatScreen` and `JadwalScreen` now render `CalendarGrayBlankCell` for leading blank slots (verified in widget tests).
  - `CR-T2-4` (`open` — handled at merge time per `NOTICE-1`): update `test/ui/shell/arsita_shell_test.dart` (owned by T5) for the replaced `/riwayat` and `/jadwal` placeholders and required providers.

## Decisions confirmed / defaulted

- **D2 (hybrid holidays & HUT Sitanala):** Confirmed bundled `assets/data/holidays-id.json` behind abstract `HolidayRepository(year)` and single `SitanalaConfig.foundingDate` config value (`1951-07-28`); years outside `2025–2027` return `[]` and hide the holiday banner.
- **No `GET /v1/attendance/monthly` replacement:** Kept `BuildAttendanceMonthUseCase` over `AttendanceRepository` + `ScheduleRepository` + `LeaveRepository` (documented with `src/recap.rs` evidence in `02-audit/riwayat.md`).
- **Null shift label (confirmed by user):** `"Jumat"` when `shift == null` on a Friday, otherwise `"Khusus"`.
- **Web vs plan rules:** `BuildAttendanceMonthUseCase` follows `05-records.md` for `no schedule -> not late`, `today open shift -> not missing yet`, and `two shifts in a day -> detail lists both`; `RiwayatScreen` follows `scan.html:L4491-4508` for July 28 HUT Sitanala white cell styling.

## Verified (commands actually run)

- After `kit-v1.1` swap (`2026-12-17`):
  - `grep -rn "TODO(kit-request" lib/ test/`: zero matches (`ZERO_TODOS`).
  - `/home/ryuumasuta/develop/flutter-3.32.8/bin/dart format lib/ui/records/ test/ui/records/`: `Formatted 14 files (0 changed)` on final check.
  - `tool/check_tokens.sh`: `OK: token guard passed (12 files with baseline violations).` (`0` violations in all T2 files).
  - `tool/flutterw analyze`: `No issues found! (ran in 2.4s)`
  - `tool/flutterw test test/data/repositories/schedule/ test/data/repositories/holiday/ test/domain/use_cases/build_attendance_month_use_case_test.dart test/ui/records/`: **38 passed, 0 failed** (`All tests passed!`), including `CalendarGrayBlankCell` assertions and `320x568` at text scale `1.3` tests for both `RiwayatScreen` and `JadwalScreen`.
- Earlier full-suite baseline (before `kit-v1.1` rebase):
  - Full `tool/flutterw test`: **437 passed, 3 failed** — all 3 failures were in T5-owned `test/ui/shell/arsita_shell_test.dart` (`ProviderNotFoundException` + `'Segera hadir'` assertions for `/riwayat` and `/jadwal`, tracked in `CR-T2-4`).

## Not verified / needs human (gate G3)

- `tool/verify.sh` and release APK build (forbidden to agents; `arsita_shell_test.dart` needs `CR-T2-4` at merge time for full `flutter test` to pass).
- Visual comparison of `kit-v1.1` holiday, Sitanala, blue `status-belum` badge, and dashed gray leading cells on a phone/emulator against the web / screenshots (`history.png`, `schedule.png`).
- Comparing a real month of a test account against the web / Rust API.
