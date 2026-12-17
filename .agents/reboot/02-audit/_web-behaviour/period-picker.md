# Web behaviour: Period Picker (shared, `scan.html`)

Source method: CSS/JS/HTML source + live headless **Microsoft Edge 159.0.4402.55** (`390x844`, `deviceScaleFactor: 3`, CDP `getComputedStyle()` / `getBoundingClientRect()`). Cross-checked against `.agents/Design/screenshots/history-period.png`.

## Element order (`scan.html:L14597-14711`)

Trigger: `#calendarMonthYear` (Riwayat) or `#jadwalMonthYear` (Jadwal) with `.period-picker-trigger` (`scan.html:L8290-8291`, `L8378-8379`). Both click and `Enter`/`Space` keydown open SweetAlert2 modal:
1. Title: `"Pilih Periode Riwayat"` (when `mode === "riwayat"`) or `"Pilih Periode Jadwal"` (when `mode === "jadwal"`) (`L14613-14615`).
2. `.arsita-period-picker` (2-column grid, `L14618-14631`):
   - Column 1 (`.arsita-period-field`): `<label for="arsitaPeriodMonth">Bulan</label>` + `<select id="arsitaPeriodMonth">` (`Januari`..`Desember`, values `1..12`, preselected to active month).
   - Column 2 (`.arsita-period-field`): `<label for="arsitaPeriodYear">Tahun</label>` + `<select id="arsitaPeriodYear">` (`startYear..endYear`, preselected to active year).
3. Action buttons (SweetAlert2, `L14633-14642`):
   - Confirm: `"Tampilkan"` (`.arsita-period-confirm`)
   - Cancel: `"Batal"` (`.arsita-period-cancel`)

## States, transitions, and validation

- **Year range** (`arsitaBuildYearOptions`, `L14568-14583`):
  `startYear = min(nowYear - 6, selectedYear - 3)` to `endYear = max(nowYear + 6, selectedYear + 3)` (at least a 13-year window around current year).
- **Confirm (`Tampilkan`)** (`L14662-14688`):
  - If `mode === "riwayat"`: sets `window.historyCurrentMonth`/`Year` and calls `loadAttendanceCalendar(month, year)`.
  - Else: sets `window.jadwalCurrentMonth`/`Year` and calls `updateJadwalHeader()` + `loadJadwal(month, year)`.
- **Cancel (`Batal`) / backdrop tap**: closes without reloading.

## Computed styles at 390x844 (Edge 159 live measurement + CSS)

Live Edge 159 measurements at `390x844`:

| Element | Computed style at 390x844 | Source |
| --- | --- | --- |
| `.period-picker-trigger` | `171.3 x 31 px` (measured on `#jadwalMonthYear`), `padding: 7px 11px; border-radius: 11px; gap: 7px; color: rgb(255, 255, 255); background: rgba(255, 255, 255, 0.1); font-weight: 900; font-size: 15px; text-transform: uppercase; letter-spacing: .45px`; `::after` `\f078` `8px` | Edge 159 + `scan.html:L4528-4579` |
| `.arsita-period-swal` | `326.1 x 249.1 px`, `border-radius: 22px`, `padding: 17px 16px 15px`, `color: rgb(84, 84, 84)`, `background-image: linear-gradient(rgb(255, 255, 255), rgb(255, 248, 241))` | Edge 159 + `scan.html:L4582-4589` |
| `.arsita-period-swal .swal2-title` | `293.8 x 36.3 px`, `padding: 15.2px 19px 0px`, `color: rgb(90, 45, 18)`, `font-size: 19px`, `font-weight: 900` | Edge 159 + `scan.html:L4591-4596` |
| `.arsita-period-picker` | 2-col grid (`1fr 1fr`), `gap: 9px` | `scan.html:L4604-4610` |
| `.arsita-period-field label` | `142.6 x 10.5 px`, `color: rgb(122, 59, 18)`, `font-size: 10px`, `font-weight: 900`, `padding: 0px`, uppercase | Edge 159 + `scan.html:L4617-4626` |
| `.arsita-period-field select` | `142.6 x 40.9 px`, `padding: 0px 10px`, `border-radius: 12px`, `border: 1px solid #e4cdb9`, `background: rgb(255, 255, 255)`, `color: rgb(90, 45, 18)`, `font-size: 14px`, `font-weight: 800` | Edge 159 + `scan.html:L4628-4644` |
| `.arsita-period-confirm` | `162.1 x 38 px`, `padding: 9px 15px`, `border-radius: 12px`, `background-image: linear-gradient(135deg, rgb(122, 59, 18), rgb(161, 77, 9))`, `color: rgb(255, 255, 255)`, `font-size: 12px`, `font-weight: 900` | Edge 159 + `scan.html:L4651-4664` |
| `.arsita-period-cancel` | `162.1 x 38 px`, `padding: 9px 15px`, `border-radius: 12px`, `background: rgb(239, 231, 223)`, `color: rgb(107, 66, 39)`, `font-size: 12px`, `font-weight: 900` | Edge 159 + `scan.html:L4651-4659, L4666-4669` |
| Button layout at 390px | Live Edge 159 confirms `confirm` and `cancel` sit side-by-side (`162.1 x 38 px` each inside the `326.1px` dialog), matching SweetAlert2's flex `.swal2-actions` | Edge 159 |

## Defects & UI-rule notes

- `BULAN`/`TAHUN` label (`10px`) and select/button heights (`43px`, `40px`) fall below `11 sp` and `48 dp` in `.agents/rules/ui-design.md`.
