# Web behaviour: Jadwal Kerja (`scan.html`)

Source method: CSS/JS/HTML source + live headless **Microsoft Edge 159.0.4402.55** (`390x844`, `deviceScaleFactor: 3`, CDP `getComputedStyle()` / `getBoundingClientRect()`). Cross-checked against `.agents/Design/screenshots/schedule.png` and `schedule-day.png`.

## Element order

### 1. Jadwal calendar dialog (`#popupJadwal`, `scan.html:L8372-8394`)
1. `<h3>Jadwal Kerja</h3>` (`L8374`)
2. `#jadwalCalendarNav` (`L8376-8381`):
   - `<button id="jadwalPrevMonth">&lt;</button>`
   - `<span id="jadwalMonthYear" class="period-picker-trigger" role="button" tabindex="0">` (e.g. `DESEMBER 2026`, CSS `::after` chevron `\f078`)
   - `<button id="jadwalNextMonth">&gt;</button>`
3. `.legend-jadwal` (`L8383-8388`), 2x2 grid:
   - `Jadwal Kerja` (`.dot-jadwal`)
   - `Tidak Ada Jadwal` (`.dot-nojadwal`)
   - `Cuti / Izin` (`.dot-cuti`)
   - `Libur` (`.dot-libur`)
4. `#jadwalCalendar` (`L8390`): 7-col grid (`Min`..`Sab`, leading `.gray` cells, day cells `1..lastDay`).
5. `<button class="btn-close-popup" id="btnCloseJadwal">Tutup</button>` (`L8392`)

### 2. Jadwal day detail dialog (`#popupJadwalTime`, `scan.html:L8395-8405`)
1. `<h3 id="jadwalPopupDate"></h3>` (`d/m/yyyy` from `new Date(dateStr).toLocaleDateString('id-ID')`)
2. `<p>Shift: <b id="jadwalShift"></b></p>` (shift name, or `tipe_cuti` if leave)
3. `<p>Masuk: <b id="jadwalMasuk"></b></p>` (`HH:MM`, or `-` if leave)
4. `<p>Pulang: <b id="jadwalPulang"></b></p>` (`HH:MM`, or `-` if leave)
5. `<button onclick="document.getElementById('popupJadwalTime').style.display='none'">Tutup</button>` (`L8401-8403`)

## States, transitions, and business rules

1. **Opening & month navigation** (`scan.html:L11401-11620`):
   - `#navJadwal` sets `#popupJadwal` `display: flex`, sets `jadwalCurrentMonth`/`Year` to current month/year, calls `updateJadwalHeader()` and `loadJadwal(bulan, tahun)`.
   - `#jadwalPrevMonth` / `#jadwalNextMonth` step month with year wrap (`L11525-11545`).
   - Tapping `#jadwalMonthYear` opens shared Period Picker (`period-picker.md`).
   - `loadJadwal` calls `apiGet("attendance/jadwal?bulan=<bulan>&tahun=<tahun>")` (`L11402-11413`); on failure calls browser `alert('Gagal mengambil jadwal')` (`L11407`).
   - Closing: `#btnCloseJadwal` or backdrop click hides `#popupJadwal` (`L11557-11565`); inline `onclick` hides `#popupJadwalTime` (`L8401`).
2. **Cell classification** (`renderJadwalCalendar`, `L11427-11492`):
   - Priority 1 (`item && item.tipe_cuti`): `.calendar-day.cuti.cuti-<cls>`, shows day number + bottom-right `<span class="cuti-badge"><KODE></span>` (`CT`, `CM`, `CS`, `CI`, `CH`, `CU`, `DL`, `CK`, `L11568-11598`). Clickable -> opens `#popupJadwalTime` with `Shift = item.tipe_cuti`, `Masuk = "-"`, `Pulang = "-"`.
   - Priority 2 (`item && item.jam_masuk`): `.calendar-day.has-jadwal` (blue gradient). Clickable -> opens `#popupJadwalTime` with `Shift = item.shift`, `Masuk = HH:MM`, `Pulang = HH:MM`.
   - Priority 3 (else): `.calendar-day.no-jadwal` (beige dashed). **Not clickable**.
   - **Important:** `renderJadwalCalendar` NEVER renders a `.libur` cell class (`L11453-11489`), even though `.dot-libur` (`Libur`) appears in `.legend-jadwal` (`L8387`). Per `.agents/rules/ui-design.md:L21`, the app must not draw a legend entry that is never drawn on the calendar.

## Computed styles at 390x844 (Edge 159 live measurement + CSS)

Because 390 px <= 480 px, `@media (max-width: 480px)` rules at `scan.html:L2248-2277` apply. Live Edge 159 measurements at `390x844`:

| Element | Computed style at 390x844 | Source |
| --- | --- | --- |
| `#popupJadwal`, `#popupJadwalTime` | `background: rgba(35,20,12,0.72) !important`, `backdrop-filter: blur(3px)` | `scan.html:L1670-1679` |
| `#popupJadwal .popup-content` | `358.8 x 552 px`, `padding: 14px`, `border-radius: 22px`, `color: rgb(75, 42, 22)`, `background-image: linear-gradient(rgba(255, 255, 255, 0.97), rgba(255, 248, 241, 0.98))` | Edge 159 + `scan.html:L1681-1698, L2250-2259` |
| `#popupJadwalTime .popup-content` | `358.8 x 276 px`, `padding: 14px`, `border-radius: 22px`, `color: rgb(75, 42, 22)`, `background-image: linear-gradient(rgba(255, 255, 255, 0.97), rgba(255, 248, 241, 0.98))` | Edge 159 + `scan.html:L1681-1698, L2250-2259` |
| `#popupJadwal h3`, `#popupJadwalTime h3` | `328.8 x 24 px`, `font-size: 20px`, `font-weight: 900`, `color: rgb(90, 45, 18)` | Edge 159 + `scan.html:L1700-1713` |
| `#jadwalCalendarNav` | `328.8 x 54 px`, `padding: 8px`, `border-radius: 16px`, `color: rgb(255, 255, 255)`, `background-color: rgb(122, 59, 18)` + `bg-arsita.jpg` | Edge 159 + `scan.html:L1716-1728` |
| `#jadwalCalendarNav button` | `38 x 38 px`, `border-radius: 12px`, `background: rgba(255, 255, 255, 0.18)`, `color: rgb(255, 255, 255)`, `font-size: 18px`, `font-weight: 900` | Edge 159 + `scan.html:L1730-1740` |
| `#jadwalMonthYear` | `171.3 x 31 px`, `padding: 7px 11px`, `border-radius: 11px`, `background: rgba(255, 255, 255, 0.1)`, `color: rgb(255, 255, 255)`, `font-size: 15px`, `font-weight: 900`, uppercase | Edge 159 + `scan.html:L4528-4579` |
| `.legend-jadwal` chips | `161.4 x 29 px` each, `padding: 7px`, `border-radius: 12px`, `background: rgb(255, 255, 255)`, `color: rgb(90, 45, 18)`, `font-size: 10.5px`, `font-weight: 800` | Edge 159 + `scan.html:L1749-1769, L2270-2277` |
| `.dot-jadwal` / `.dot-nojadwal` / `.dot-cuti` | `13x13px`, `border-radius: 5px` (`.dot-jadwal`: `#1d4ed8 -> #60a5fa`, `.dot-nojadwal`: `#efe7df` + `#bfa894`, `.dot-cuti`: `#d97706 -> #fde047`) | `scan.html:L1347-1353, L1771-1786` |
| `#jadwalCalendar` | 7-col grid, `gap: 6px`; `.calendar-header` `11px`, `900`, `#7a3b12`, `padding: 5px 0` | `scan.html:L1788-1801, L2261-2263` |
| `#jadwalCalendar .calendar-day` | `41.8 x 45 px` (exceeds `min-height: 43px` due to padding/aspect), `font-size: 16px`, `font-weight: 900`, `border-radius: 13px`; `.has-jadwal`: `linear-gradient(135deg, rgb(29, 78, 216), rgb(96, 165, 250))`; `.no-jadwal`: `rgb(239, 231, 223)` / `rgb(165, 138, 118)`; `.cuti` sample (CT): `linear-gradient(135deg, rgb(153, 27, 27), rgb(252, 165, 165))` | Edge 159 + `scan.html:L1803-1857, L2265-2268, L4226-4252` |
| `#jadwalCalendar .cuti-badge` | `29 x 16 px`, `padding: 0px 5px`, `border-radius: 999px`, `font-size: 9px`, `font-weight: 900`, `color: rgb(255, 255, 255)`, `background: rgba(255, 255, 255, 0.3)` (`.72 !important` for DL/CH/CU/lain `L4255-4261`) | Edge 159 + `scan.html:L1859-1874, L4255-4261` |
| `#popupJadwalTime p` & `p b` pill | `p`: `328.8 x 51 px`, `padding: 10px 0px`, `font-size: 14px`, `font-weight: 400`, `color: rgb(90, 45, 18)`; `p b` pill: `64.6 x 31 px`, `padding: 6px 10px`, `border-radius: 999px`, `font-size: 14px`, `font-weight: 900`, `color: rgb(122, 59, 18)`, `background: rgb(255, 255, 255)` | Edge 159 + `scan.html:L1876-1907` |
| `#btnCloseJadwal`, `#popupJadwalTime button` | `328.8 x 41 px`, `padding: 11px 18px`, `border-radius: 14px`, `font-size: 13.3333px`, `font-weight: 900`, `color: rgb(255, 255, 255)`, `background: rgb(122, 59, 18)` | Edge 159 + `scan.html:L2232-2246` |

## Defects & API / UI-rule notes

- `.legend-jadwal` shows `Libur`, which is never drawn (`ui-design.md:L21`).
- Error alert uses native `alert('Gagal mengambil jadwal')` (`L11407`); app uses themed error state/dialog.
- Rust API `GET /v1/schedule?from&to` returns `{days:[{date, source, shifts:[{shift, start, end}]}]}` without `tipe_cuti` (`api-contract.md:L28`); leave overlay in Jadwal must come from `GET /v1/leave` (`api-contract.md:L35`). Also `shift` is an integer `1`/`2`/`3` or `null` (`api-contract.md:L94`), so display `"Shift <n>"` or `"Khusus"` per `03-kit/README.md:L35-36`.
