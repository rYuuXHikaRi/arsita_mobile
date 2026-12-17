# T2: Riwayat and Jadwal (the two calendars)

Branch `track/t2-records` from `kit-v1`. Worktree `~/arsita-wt/t2`.

## Goal

Replace the two "Segera hadir" placeholders with the real calendars, one shared `MonthCalendarGrid`, two thin
screens on top of it.

## Sources

- `02-audit/_web-behaviour/` for riwayat and jadwal; `.agents/Design/03-riwayat/*`, `04-jadwal/*`
- `scan.html`: Riwayat HTML 8285–8371 and 8408–8419; JS 9008–10730 (holidays, leave map, status rules,
  `renderCalendar` 10375); Jadwal HTML 8372–8407; JS 11401–11698 (`renderJadwalCalendar` 11427,
  `kodeCuti` 11568); period picker 14568–14752
- `.agents/plan/05-records.md` for the attendance rules (late 1–240 min, day belongs to check-in date, night
  shift pairing, cell priority). **Those rules are web behaviour to confirm against the code above**; if the
  code differs, the code wins and the difference goes in the report
- API: schedule, attendance history and summary, leave list

## Owns / must not touch

Owns: section T2 in `05-registry/ownership.md`. Reads `LeaveRepository` and the extended
`AttendanceRepository` from F0. Does not edit the kit or the shell.

## Kit parts to use

`MonthCalendarGrid<T>`, `CalendarMonthBar`, `PeriodPickerDialog`, `ArsitaDialog` (day detail), `StatusBadge`,
`LabeledValueRow`, `LegendRow`, `InfoTile`, `LeaveTypeStyle`, `AsyncStateBody`, `ArsitaCard`.
If the grid cannot express a web cell state, file a change request; do not build a second grid.

## Tasks

- [x] T2.1 Fill `02-audit/riwayat.md` and `jadwal.md`.
- [x] T2.2 `ScheduleRepository` (month): abstract, remote, fake/demo, tests. DTO already exists
      (`schedule_dto.dart`); do not change it, request changes if needed.
- [x] T2.3 `BuildAttendanceMonthUseCase`: pure function from history, schedule, leave, today (server date) to
      one state per day. Table-driven tests: on time; late by 1, 240 and 241 minutes; night shift across
      months; missing check-out; `auto_closed`; two shifts in a day; each leave status; today; future;
      Sunday; no schedule.
- [x] T2.4 Riwayat screen: month bar, summary card (`days_present`), legend, leave chips, grid, day detail
      dialog (state, Masuk, Pulang, note box), anniversary mark (`arsitaGetSitanalaSpecialDate`, 9533), period
      picker. Stale responses for another month are ignored. Loading, error with retry, empty month.
- [x] T2.5 Jadwal screen: month bar, legend, grid, shift per day, day detail, approved leave laid over the
      schedule. Legend must not list a state that is never drawn (`ui-design.md`).
- [x] T2.6 Holidays per D2 (confirmed: hybrid). Abstract `HolidayRepository` with a bundled-asset implementation
      (`assets/data/holidays-id.json`, copied from the web by F0 after G1; an agent never types holiday data). The
      repository interface takes a year and returns rows, so a remote implementation can be added when the Rust API
      has `GET /v1/holidays` (see `api-requirements.md`); do not call an endpoint that is not in the contract.
      Years without rows return an empty list and the UI shows nothing for them. HUT Sitanala (web 9533–9625)
      uses one config value for the founding date in a config file, never a literal in a widget. Include a test
      for a year outside the file.
- [x] T2.7 Wiring: replace the placeholder routes in `records_routes.dart` and register providers (remote and
      demo) in `records_providers.dart`.
- [x] T2.8 Migrate your folders to tokens and strings (zero violations). Small-screen tests for both screens.
- [x] T2.9 `06-reports/T2-report.md`.

## Out of scope

Editing attendance, calling third-party holiday APIs, background sync.

## Accept

Analyze and tests green. Human: compare a month of a test account with the web or the database (G3).
