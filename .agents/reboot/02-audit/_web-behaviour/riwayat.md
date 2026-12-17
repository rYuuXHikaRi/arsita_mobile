# Web behaviour: Riwayat Presensi (`scan.html`)

Source method: measured in Microsoft Edge 159.0.4402.55 headless at `390x844` (`mobile: true`, `deviceScaleFactor: 3`) via CDP `getComputedStyle()` / `getBoundingClientRect()`, verified against CSS/JS source and `.agents/Design/screenshots/history*.png`.

## Element order

### 1. Riwayat calendar dialog (`#popupCalendar`, `scan.html:L8285-8352`)
1. `<h3>Riwayat Presensi</h3>` (`L8287`)
2. `#calendarNav` (`L8288-8293`):
   - `<button id="prevMonth">&lt;</button>`
   - `<span id="calendarMonthYear" class="period-picker-trigger" role="button" tabindex="0">` (e.g. `DESEMBER 2026`, CSS `::after` chevron `\f078`)
   - `<button id="nextMonth">&gt;</button>`
3. `#rekapHadirRiwayat.riwayat-hadir-card` (`L8294-8308`):
   - Left: `.riwayat-hadir-icon` (`fa-solid fa-user-check`) + `.riwayat-hadir-text` (`<b>Rekap Kehadiran</b>`, `<small id="rekapHadirLabel">Memuat bulan terpilih...</small>`)
   - Right: `.riwayat-hadir-total` (`<b id="rekapHadirJumlah">0</b>`, `<span>Total Kehadiran</span>`)
4. `.legend-riwayat` (`L8310-8315`), 2x2 grid:
   - `Lengkap` (`.dot-complete`)
   - `Telat masuk` (`.dot-late`)
   - `Belum absen pulang` (`.dot-incomplete`)
   - `Tidak ada absen` (`.dot-empty`)
5. `#legendCutiRiwayat.legend-cuti-riwayat` (`L8317`, `display: none` when empty; `display: grid` 2-col chips `<KODE> = <Label>` when leave types exist in month on days without check-in, `L9922-9958`).
6. `#calendar` (`L8318`): 7-col grid (`L926-934`, `L10375-10689`):
   - Header row: `Min`, `Sen`, `Sel`, `Rab`, `Kam`, `Jum`, `Sab`
   - Leading blank `.calendar-day.gray` cells (`firstDay.getDay()`, Sunday = 0)
   - Day cells `1..lastDay`: `.calendar-day` + class `.calendar-weeks-4|5|6` on `#calendar`
7. `#liburNasionalRiwayat.btn-libur-ringkas` (`L8320-8333`, hidden unless holidays > 0 in month):
   - Left: `.btn-libur-flag` (`🇮🇩`) + `<b id="liburNasionalRingkasTitle">Terdapat <N> Hari Libur Nasional</b>` + `<small id="liburNasionalPeriode"><Bulan> <Tahun></small>`
   - Right: `.btn-libur-detail-text`: `Lihat Detail` + `<i class="fa-solid fa-chevron-right">`
8. `#sitanalaRiwayat.btn-sitanala-ringkas` (`L8335-8348`, hidden unless `month === 7` and `year > 1951`):
   - Left: `.btn-sitanala-icon` (`🎂`) + `<b id="sitanalaRiwayatTitle">HUT Sitanala ke-<year-1951></b>` + `<small id="sitanalaRiwayatPeriode">28 Juli <year> • Hari Spesial Sitanala</small>`
   - Right: `Lihat Detail` + `<i class="fa-solid fa-chevron-right">`
9. `<button class="btn-close-popup" id="btnCloseCalendar">Tutup</button>` (`L8350`)

### 2. Day detail dialog (`#popupTime`, `scan.html:L8408-8417`)
1. `<h3 id="popupDate"></h3>` (`d/m/yyyy` from `dateObj.toLocaleDateString("id-ID")`, or full weekday+date when opened via `#sitanalaRiwayat`, `L9578-9583`)
2. `<p>Status: <span id="popupStatus" class="status-label ...">-</span></p>`
3. `<p>Masuk: <span id="popupMasuk">-</span></p>` (`HH:MM` or `-`, `L10038-10044`)
4. `<p>Pulang: <span id="popupPulang">-</span></p>` (`HH:MM` or `-`)
5. `<div id="popupKet" class="popup-ket-box">-</div>` (see dynamic cards below)
6. `<button class="btn-close-popup" id="btnCloseTime">Tutup</button>`

### 3. Holiday detail dialog (`#popupDetailLibur`, `scan.html:L8355-8369`)
1. `.detail-libur-head`: icon `🇮🇩`, `<h3>Hari Libur Nasional</h3>`, `<small id="detailLiburPeriode"><Bulan> <Tahun></small>`
2. `#detailLiburList`: list of `.detail-libur-item` (or `.detail-libur-empty`: `"Tidak ada hari libur nasional pada bulan ini."`, `L9424-9426`). Each item has `.detail-libur-icon` (PNG `/absen_qr/assets/icon/{natal,yesus,pancasila}.png` with emoji fallback, or keyword emoji `L9063-9183`) + `<b><name></b>`, `<span><weekday, dd MMMM yyyy></span>`, `<small>Libur Nasional | Cuti Bersama</small>`.
3. `<button class="btn-close-popup" id="closeDetailLibur">Tutup</button>`

## States, transitions, and business rules

1. **Opening & month navigation** (`scan.html:L11601-11608, L10708-10728`):
   - Opens at current month/year. `<` and `>` decrement/increment month with year wrap and reload. Tapping `#calendarMonthYear` opens Period Picker (`period-picker.md`).
   - `loadAttendanceCalendar(month, year)` (`L9961-10019`) fetches:
     1. `apiGet("attendance/history")`
     2. `apiGet("attendance/cuti_history")` (errors swallowed -> `[]`)
     3. `apiGet("attendance/jadwal?bulan=<m>&tahun=<y>")` (errors swallowed -> fallback shifts)
     4. Local `data/holidays-id.json` (24h `localStorage` cache, `L9224-9404`).
   - *Closing:* `#btnCloseCalendar`, `#btnCloseTime`, `#closeDetailLibur` or tapping backdrop closes the respective popup (`L9515-9529, L10691-10705`).
2. **Session grouping & date mapping** (`L10323-10372`):
   - Sorts history chronologically; `masuk` opens a session (`{masuk, pulang: null}`), next `pulang` closes it (for QR auto checkouts `type === "auto"` & `loc_\d+`, ignores `pulangId <= masukId` or duration `< 3 hours`).
   - `mapSessionsToDates`: keys sessions by check-in date `YYYY-MM-DD` (night shifts crossing midnight belong to check-in date).
   - `rekapHadirJumlah`: counts distinct dates in selected `YYYY-MM` with `masuk != null` (`L9900-9913`).
3. **Lateness calculation** (`L10028-10189`):
   - Primary shift from `jadwal` API for that date; fallback shifts: `shift1: 07:30-14:30`, `shift2: 14:30-21:30`, `shift3: 21:30-07:30` (120 min early tolerance, closest start time).
   - Late if `diff = floor((masuk - jadwalStart) / 60s)` is in `1..240` minutes (`MAX_TELAT_MINUTES = 240`).
4. **Cell priority & visual state** (`L10454-10580`):
   1. Has `masuk` or `pulang`:
      - Complete & on time (`complete`): green gradient, no badge.
      - Complete & late (`late`): orange gradient, badge `TL`.
      - Incomplete & on time (`incomplete`): blue gradient (`#1d4ed8 -> #3b82f6 !important`, `L3721`), badge `BL`.
      - Incomplete & late (`incomplete-late`): blue-to-orange gradient (`#1d4ed8 0%, #3b82f6 52%, #f97316 100% !important`, `L3730`), badge `BL/TL`.
      - If Sunday or national holiday (`.tanggal-merah-dengan-presensi`), day number turns `#dc2626 !important` (`L4395-4418`), holiday mini-badge top-right (`L4346`).
   2. No attendance + has leave (`cutiItem`, priority: Disetujui > Menunggu Persetujuan > Ditolak > Dibatalkan, `L9690-9785`):
      - Leave-type gradient (`.cuti-{ct,cm,cs,ci,ch,cu,dl,lain}`), bottom-right `.cuti-history-badge` (`CT`, `CM`, `CS`, `CI`, `CH`, `CU`, `DL`, `CK`), top-right `.cuti-history-status` icon (`""` for approved, `"⏳"` pending, `"×"` rejected, `"—"` cancelled; moved bottom-left if holiday/Sitanala present, `L4423-4429`).
   3. No attendance + national holiday: pink/rose cell (`.hari-libur-nasional`), top-right mini-badge, `#be123c` day number.
   4. No attendance + Sitanala July 28 (`year > 1951`): white/cream card (`L4491-4508` overrides `L3872`), `🎂` top-right mini-badge.
   5. Sunday (no attendance/leave/holiday): `#fffafa` bg, `#dc2626` text (`L3566-3576`).
   6. Future date (`dateObj > todayDate`, non-Sunday, no leave/holiday/Sitanala): `.gray` (`#efe7df` dashed, `#a58a76` text, **not clickable**, `L10582`).
   7. Past/today empty: `.empty-past` (`#fffaf5` bg, `#ead9c8` border, `#7a3b12` text, clickable).
5. **Day detail (`#popupTime`) content** (`L10585-10684`, `L10192-10216`):
   - *Important JS quirk:* `buildKetHtml` (`L10192-10216`) only destructures `{ judul, jamMasuk, jamPulang, quotes = "" }`, ignoring `kelengkapan`, `ketepatan`, `shift`, `jadwalMasuk`, `jadwalPulang`, `totalTelat`, `catatan` passed at `L10235-10319`. Thus `#popupKet` renders `.ket-title` + `Masuk` row + `Pulang` row, followed by `.popup-holiday-note` (if holiday), `.popup-sitanala-note` (if July 28), and `.popup-cuti-riwayat` (if leave).
   - Status titles in `getAttendanceStatus`: `"Tidak ada absen"` (`.status-kosong`), `"Absen Belum Lengkap"` (`.status-belum`), `"Belum Lengkap + Telat"` (`.status-telat`), `"Lengkap tapi Telat"` (`.status-telat`), `"Lengkap & Tepat"` (`.status-lengkap`).
   - *Note:* CSS defines `.status-belum` as red (`#fee2e2`/`#991b1b`, `L1500-1503`), even though the calendar cell for `incomplete` was later changed to blue (`L3721`).

## Computed styles at 390x844 (measured in Edge 159 + CSS cascade)

| Element | Computed style & box at 390x844 | Source |
| --- | --- | --- |
| `#popupCalendar` | `390 x 844 px`; `rgba(35,20,12,0.72)`, `backdrop-filter: blur(3px)`, `padding: 8px 5px` | `scan.html:L1270-1273, L2739-2742` |
| `#popupCalendar .popup-content` | `368 x 640.7 px`; `padding: 11px 12px 10px`, `border-radius: 18px`, `overflow-y: auto`, `background: linear-gradient(180deg, rgba(255,255,255,.96), rgba(255,248,241,.98))`, `border: 1px solid rgba(121,59,2,.18)` | `scan.html:L1275-1285, L2744-2752, L3061-3065, L3306-3308` |
| `#popupCalendar h3` | `342 x 20.7 px`; `margin: 0 0 6px`, `font-size: 18px`, `font-weight: 700`, `color: #5a2d12`, `line-height: 1.15` | `scan.html:L1287-1292, L2754-2758` |
| `#calendarNav` | `342 x 46 px`; `margin-bottom: 6px`, `padding: 4px 6px`, `border-radius: 12px`, `bg-arsita.jpg` + `#7a3b12` multiply | `scan.html:L1294-1304, L2760-2765` |
| `#calendarNav button` | `31 x 31 px`, `border-radius: 9px`, `background: rgba(255,255,255,.18)`, `color: #fff`, `font-size: 15px`, `font-weight: 800` | `scan.html:L1306-1316, L2767-2772` |
| `#calendarMonthYear` | `171.3 x 31 px`; `padding: 7px 11px`, `border-radius: 11px`, `background: rgba(255,255,255,.10)`, `border: 1px solid rgba(255,255,255,.12)`, `font-size: 15px`, `font-weight: 900`, uppercase (`L4572` overrides `L2774`) | `scan.html:L4528-4579` |
| `.riwayat-hadir-card` | `342 x 52 px`; `margin: 0 0 6px`, `padding: 5px 7px`, `border-radius: 12px`, `background: linear-gradient(135deg, #fff7ed, #ffedd5)`, `border: 1px solid #e8cdb5` | `scan.html:L2365-2378, L2779-2784` |
| `.riwayat-hadir-icon` | `31 x 31 px`, `border-radius: 10px`, `font-size: 15px`, gradient `#7a3b12 -> #a16207` | `scan.html:L2387-2399, L2790-2795` |
| `.riwayat-hadir-text` | `b`: `11px`, `900`, `#5a2d12`; `small`: `8px`, `700`, `#8a684f` | `scan.html:L2401-2415, L2797-2804` |
| `.riwayat-hadir-total` | `min-width: 53px`, `padding: 4px 6px`, `border-radius: 10px`, `#fff`, `border: 1px solid #ead3c1`; `b`: `17px`, `900`, `#7a3b12`; `span`: `7px`, `900`, `#8a684f` | `scan.html:L2417-2443, L2806-2819` |
| `.legend-riwayat` | 2-col grid, `gap: 4px`, `margin: 4px 0 5px`, `font-size: 9px`; chip `169 x 20 px`, `padding: 3px 6px`, `border-radius: 8px`, `#fff`, `border: 1px solid rgba(121,59,2,.12)` | `scan.html:L2873-2886` |
| `.legend-dot` | `9 x 9 px`, `border-radius: 3px`; `.dot-incomplete` is `#1d4ed8 -> #3b82f6 !important` | `scan.html:L2888-2892, L3747-3749` |
| `.legend-cuti-chip` | `169 x 20 px`, `padding: 3px 5px`, `border-radius: 8px`, `font-size: 8px`, `font-weight: 900` | `scan.html:L2905-2915` |
| `#calendar` | 7-col grid, `gap: 5px`; header `44.6 x 19 px`, `10px`, `900`, `#7a3b12`, `padding: 4px 0` | `scan.html:L3067-3075` |
| `#calendar .calendar-day` | `44.6 x 51 px` (for 5-week month; `min-height`: `57px` 4w, `49px` 5w, `40px` 6w); `border-radius: 12px`; `.day-number`: `16px` (5w), `900` | `scan.html:L3077-3111` |
| `.status-badge` / `.cuti-history-badge` | `27 x 14 px`, `right: 4px; bottom: 3px`, `padding: 0 4px`, `border-radius: 999px`, `font-size: 8px`, `font-weight: 900` | `scan.html:L3113-3122` |
| `.holiday-mini-badge` / `.sitanala-mini-badge` | `right: 3px; top: 3px; width: 13px; height: 13px; border-radius: 4px; font-size: 7px/8px` | `scan.html:L4346-4390` |
| `#liburNasionalRiwayat` / `#sitanalaRiwayat` | `342 x 49 px`, `padding: 7px 9px`, `border-radius: 12px`, `b`: `9.5px`, `small`: `7.5px`, `.btn-libur-detail-text`: `8px` | `scan.html:L3317-3398, L3961-4042` |
| `#btnCloseCalendar` | `342 x 38 px`; `margin-top: 8px; padding: 7px 12px; border-radius: 11px; background: #7a3b12; color: #fff; font-size: 14px; font-weight: 800` | `scan.html:L1510-1516, L2954-2961, L3149-3153` |
| `#popupTime .popup-content` | **`385.2 x 420.3 px`** (`88%` + `padding: 20px` + `border: 1px`, content-box); `border-radius: 22px; background: #fffaf5`; `h3`: `18.72px/700`; `#popupStatus`: `132 x 27 px`, `12px/900`; `.popup-ket-box`: `padding: 10px; border-radius: 14px; font-size: 13px`; `#btnCloseTime`: `343.2 x 37 px`, `13.3px/800`, `border-radius: 14px` | `scan.html:L704-712, L1468-1559` |
| `#popupDetailLibur .popup-detail-libur-content` | `351 x 251 px`; `padding: 15px; border-radius: 22px; background: linear-gradient(180deg, #fff, #fff9f6)`; `.detail-libur-head-icon`: `44 x 44 px`; `h3`: `16px/700`; `small`: `9px/800`; `.detail-libur-item`: `319 x 56 px`; `#closeDetailLibur`: `319 x 36 px`, `12px/900` | `scan.html:L3405-3550` |

## Defects & API / UI-rule notes

- Many text sizes (`7px`–`10px` in rekap, legends, badges, holiday card, detail libur) and `31px`/`38px` buttons fall below `11 sp` and `48 dp` in `.agents/rules/ui-design.md`.
- `GET /v1/attendance/history` is paginated (`page`, `per_page <= 100`) and filtered by `from` & `to`, and `GET /v1/attendance/summary?from&to` provides `{days:[{date, first_in, scheduled_end}], days_present}` (`.agents/docs/api-contract.md:L32-33`).
- `holidays-id.json` is bundled locally on web (`data/holidays-id.json`, years 2025–2027, 57 entries); Decision D2 decides whether to bundle it in app. `HUT Sitanala` (July 28, 1951) is hardcoded client-side (`L9533-9547`).
