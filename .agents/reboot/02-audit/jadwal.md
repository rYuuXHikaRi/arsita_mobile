# Audit: jadwal (web vs app)

Owner track: T2 (`05-registry/ownership.md`). Reference: `_web-behaviour/jadwal.md`, `_web-behaviour/period-picker.md`, `.agents/Design/screenshots/schedule*.png`, and `../Web/client_web/scan.html`.

## Parity table

| Id | Property | Web value (source) | App value now (file:line) | Status | Fix / reason |
| --- | --- | --- | --- | --- | --- |
| J-01 | Entry point & dialog container | Bottom nav `#navJadwal` opens `#popupJadwal` overlay (`scan.html:L8372-8394, L1670-1698, L2250-2259`): plain card `max-width: 430px`, `padding: 14px`, `border-radius: 22px`, gradient `#fff/#fff8f1`, scrim `rgba(35,20,12,0.72)` | `records_routes.dart` -> `JadwalScreen` inside `ArsitaOverlayPage` + `ArsitaDialog(style: ArsitaDialogStyle.plain)` | ok | T2.5, T2.7 |
| J-02 | Dialog title | `<h3>Jadwal Kerja</h3>`, `20px`, `w900`, `#5a2d12` (`L8374, L1700-1713`) | `ArsitaDialog(title: RecordsStrings.jadwalTitle, style: ArsitaDialogStyle.plain)` (`AppText.title`) | ok | T2.5 |
| J-03 | Month navigation bar | `#jadwalCalendarNav` (`L8376-8381, L1716-1747, L4528-4579`): `bg-arsita.jpg` + `#7a3b12`, `38x38` `<`/`>` buttons, uppercase `BULAN TAHUN` pill trigger with chevron | `CalendarMonthBar` (`calendar_month_bar.dart`) | deviation (approved) | T2.5: 48 dp touch targets per `ui-design.md` |
| J-04 | Period picker dialog | `arsitaOpenPeriodPicker("jadwal")` (`L14597-14690`): title `"Pilih Periode Jadwal"`, `"Bulan"` + `"Tahun"` selects, `"Tampilkan"` / `"Batal"` | `PeriodPickerDialog.show` (`period_picker_dialog.dart`) | deviation (approved) | T2.5: 11 sp caption floor and 48 dp targets per `ui-design.md` |
| J-05 | Jadwal legend | `.legend-jadwal` (`L8383-8388, L1749-1786, L2270-2277`): 2x2 grid with `Jadwal Kerja` (`.dot-jadwal` `#1d4ed8->#60a5fa`), `Tidak Ada Jadwal` (`.dot-nojadwal` `#efe7df` + `#bfa894`), `Cuti / Izin` (`.dot-cuti` `#d97706->#fde047`), `Libur` (`.dot-libur`) | `LegendRow` with 3 items (`Jadwal Kerja`, `Tidak Ada Jadwal`, `Cuti / Izin`) | deviation (approved) | T2.5: omitted dead `Libur` item (`ui-design.md:L21`, `T2-records.md:L45`); 11 sp caption floor |
| J-06 | Calendar grid & cell states | `#jadwalCalendar` (`L8390, L1788-1874, L2261-2268, L4226-4261, L11427-11492`): 7-col Sunday-first `Min..Sab`; leading `.gray` cells; priority: (1) leave `.cuti.cuti-<cls>` + bottom-right `.cuti-badge` (`CT`..`CK`, using Jadwal light palette for `DL`/`CH`/`CU`/`lain`, clickable), (2) work shift `.has-jadwal` (`#1d4ed8->#60a5fa`, white text, clickable), (3) `.no-jadwal` (`#efe7df` dashed `#d5c5b6`, `#a58a76`, not clickable) | `MonthCalendarGrid<JadwalCalendarDay>` + `LeaveTypeStyle(surface: LeaveSurface.jadwal)` + `DashedCellBox` | deviation (approved) / open CR-T2-1, CR-T2-3 | T2.5: 48 dp min cell height (`ui-design.md`); dashed border uses `calendarEmptyBorder` & leading blanks `SizedBox.shrink()` pending CR-T2-1/CR-T2-3 |
| J-07 | API merge: schedule + approved leave | Web `attendance/jadwal` returns `tipe_cuti` inline (`L11453`). Rust `GET /v1/schedule?from&to` returns `{days:[{date, source, shifts:[{shift, start, end}]}]}` without leave (`api-contract.md:L41`); `shift` is `1`/`2`/`3`/`null` (`api-contract.md:L58, L167`) | `ScheduleRepository` (`RemoteScheduleRepository` / `DemoScheduleRepository`) + `LeaveRepository.list()` merged in `JadwalViewModel` | ok | T2.2, T2.5: approved leave (`LeaveStatus.disetujui`) overlays schedule; `shift == null` renders `"Jumat"` on Friday, else `"Khusus"` |
| J-08 | Day detail dialog (`#popupJadwalTime`) | `L8395-8405, L1876-1907, L11464-11484`: plain card; heading `d/m/yyyy`; 3 rows with white pill values: `Shift:` (`item.shift` or `item.tipe_cuti`), `Masuk:` (`HH:MM` or `-`), `Pulang:` (`HH:MM` or `-`); `"Tutup"` button | `JadwalDayDetailDialog` (`ArsitaDialog(plain)`, `LabeledValueRow` + white pill `valueWidget`) | ok | T2.5: supports multiple shifts on a single day |
| J-09 | Loading, error, empty, stale month | Failure calls browser `alert('Gagal mengambil jadwal')` (`L11407`); no loading state | `AsyncStateBody` + `JadwalViewModel._requestToken` stale guard | deviation (approved) | T2.5: themed loading, error with retry, empty-month notice, stale responses discarded |
| J-10 | Tokens & Indonesian copy | Inline HTML/CSS/JS | `RecordsStrings` (`records_strings.dart`) + `AppStrings` | ok | T2.8: zero violations in `tool/check_tokens.sh` |

## Placeholder table

| Entry point | Today | Target | Owner track |
| --- | --- | --- | --- |
| Bottom nav `"Jadwal"` (`/jadwal`, `records_routes.dart:L18-23`) | `PlaceholderOverlayScreen(title: 'Jadwal Kerja')` (`"Segera hadir"`) | Jadwal Kerja calendar overlay + Period Picker + Day Detail | T2 |

## Kit / token gaps found during audit

1. **Missing `AppColors` token:** dashed border colour `#D5C5B6` (`scan.html:L1831`) for `.no-jadwal` / `.gray` cells (also shared with Riwayat).
2. **`MonthCalendarGrid` leading blank cells (`month_calendar_grid.dart:L96`):** renders `SizedBox.shrink()` instead of `.gray` dashed placeholder boxes (`scan.html:L11439-11443`, `schedule.png`).
3. **Shift `null` label:** `api-contract.md:L58` notes `shift` is `null` on the special Friday range; `03-kit/README.md:L36` says `"Shift N"` / `"Khusus"`, while `.agents/plan/05-records.md:L28` says `null` on a Friday is `"Jumat"`. Needs human confirmation (or use `"Jumat"` on Friday, `"Khusus"` otherwise).
