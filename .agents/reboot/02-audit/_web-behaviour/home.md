# Web behaviour: Beranda / Home (`scan.html`, `js/scan.js`)

Source method: measured in Microsoft Edge 159.0.4402.55 headless at `390x844` (`mobile: true`, `deviceScaleFactor: 3`) via CDP `getComputedStyle()` / `getBoundingClientRect()`, verified against CSS/JS source and `.agents/Design/screenshots/home-*.png`.

## Element order (`scan.html:L8134-8282`)

Inside `.container` (below `.header-bar`, above `.bottom-nav`):
1. `#scannerCameraWrap` (`scan.html:L8156-8233`) — **hidden by default** (`display: none !important` at `scan.html:L6238-6241`); only shown as a fullscreen fixed overlay when `.scan-fullscreen-active` is added (`scan.html:L6243-6262`). See `scan.md`.
2. `button#btnScan` (`scan.html:L8235`): primary scan CTA (`Mulai Scan`, `Stop Scan`, `Scan Lagi`, `Scan Lagi (<n> dtk)`, or `Presensi Lengkap`).
3. `.scan-status-card` (`scan.html:L8236-8245`):
   - Left: `.scan-status-icon#scanStatusIcon` (`<i class="fa-solid fa-camera">` initially, dynamically swapped by `updateStatusUI()` at `scan.html:L14208-14305`).
   - Right: `.scan-status-copy`:
     - *Note:* `.scan-status-label` is commented out in HTML (`scan.html:L8241`), so `statusLabel` is `null` in JS (`L14056`) and never rendered.
     - `#status`: primary status text (`Silakan klik Mulai Scan untuk absen`).
     - `<small>`: helper subtitle (`Setelah kamera terbuka, arahkan ke barcode presensi di dalam bingkai`).
   - **Hidden** when `btnScan` enters final `Presensi Lengkap` state (`scan.html:L14087-14089`, `L14378-14383`).
4. `.info-box` (`scan.html:L8247-8281`):
   - *Note:* `.presensi-card-head` ("Presensi Hari Ini") is commented out in HTML (`scan.html:L8248-8256`).
   - `.presensi-card-grid` (`L8258-8278`): 2-column grid:
     1. `.presensi-card-item.masuk` (`L8259-8267`): icon `fa-right-to-bracket`, `<small>Jam Masuk</small>`, `<strong id="jamMasuk">-</strong>`
     2. `.presensi-card-item.pulang` (`L8269-8277`): icon `fa-right-from-bracket`, `<small>Jam Pulang</small>`, `<strong id="jamPulang">-</strong>`
   - `#quoteHariIni.quote-hari-ini` (`L8280`): hidden (`display: none`) until `#jamMasuk` is present (`scan.html:L13951-13955`); when `.show` is added, renders `.quote-sapaan` + `.quote-isi` (`L13999-14007`).
   - `#labelShiftMalam` (`js/scan.js:L1025-1044`): appended inside `.info-box` if `res.shift === 'shift3' && res.tanggal_presensi`.

## States, transitions, and copy

Initial load calls `loadAttendanceToday()` (`js/scan.js:L968-1061, L1115`) via `apiGet("attendance/status_today")`:

1. **Invalid/empty response (`!res || res.status === false`)** (`js/scan.js:L976-989`):
   - `#jamMasuk` = `"Belum presensi"` (inline `color: red`, overridden by CSS `#5a2d12 !important` at `scan.html:L1010`), `#jamPulang` = `"Belum presensi"`.
   - `#btnScan`: enabled, `"Mulai Scan"`, inline `background: "green"`.
2. **Not yet checked in (`!waktuMasuk && !waktuPulang`)** (`js/scan.js:L992-1058`):
   - `#jamMasuk` = `"Belum presensi"`, `#jamPulang` = `"Belum presensi"`.
   - `#btnScan` = `"Mulai Scan"` (inline `background: "green"`), `#status` = `"Silakan klik Mulai Scan untuk absen"`.
   - `#quoteHariIni`: hidden.
3. **Checked in only (`waktuMasuk && !waktuPulang`)**:
   - `#jamMasuk` = `HH:MM:SS` or `HH:MM`? (`js/scan.js:L1064-1077` uses `toLocaleTimeString("id-ID", { hour12: false })` -> `HH.MM.SS` or `HH:MM` depending on locale, screenshot `home-complete.png` shows `07:24` in `HH:MM`? Wait: `L1070-1073` outputs `HH.MM.SS` in `id-ID` unless overridden; see Unverified).
   - `#jamPulang` = `"Belum presensi"`.
   - `#btnScan` = `"Mulai Scan"`.
   - `#quoteHariIni` becomes visible (`.show`, `scan.html:L13940-14008`):
     - `.quote-sapaan`: `"Selamat <pagi|siang|sore|malam>, <NamaPegawai> <emoji>"` (`L13553-13572`, `L14000-14002`).
     - `.quote-isi`: random quote picked once per day/state/user in `localStorage` (`arsitaPickQuote`, `L13574-13587`) from `quotesDinasPagiMasukV2` / `quotesDinasSoreMasukV2` / `quotesDinasMalamMasukV2` (`L13735-13823`), or `quotesHariLiburMasuk` if today is in `holidays-id.json` (`L13827-13898`).
4. **Both checked in and checked out (`waktuMasuk && waktuPulang`)** (`js/scan.js:L1048-1052`, `scan.html:L14082-14115`):
   - `#btnScan`: `disabled = true`, inline `opacity: 0.5`, inline `background: "gray"`, text `"Presensi Lengkap"`, class `.scan-complete`.
   - After a fresh checkout scan (`"Absen pulang berhasil"`), `.scan-status-card` remains visible for `1800 ms`, then `setCompleteState()` hides `.scan-status-card` (`display: none`, `scan.html:L14087-14089`). On page reload when already complete, `updateButtonUI()` hides `.scan-status-card` immediately (`L14378-14383`).
   - `#quoteHariIni` switches to `PulangV2` (or `quotesHariLiburPulang`).
5. **Status card variants** (`scan.html:L14140-14305`, `L16142-16246`):
   - Idle (`Scanner Presensi`): icon `fa-qrcode`, subtitle `"Setelah kamera terbuka, arahkan ke barcode presensi di dalam bingkai"`.
   - Processing (`.status-processing`): icon `fa-spinner fa-spin` + rotating ring (`L7853-7882`), subtitle `"Mohon tunggu, Sistem sedang mengirim absensi Anda."`.
   - Success (`.status-success`): icon `fa-circle-check`, green card (`L316-325`), subtitle `"Data presensi berhasil diproses"`.
   - Stopped (`.status-stopped`): icon `fa-circle-stop`, slate icon (`L310-313`), subtitle `"Tekan Scan Lagi untuk mencoba presensi kembali."`.
   - Cooldown (`btnScan[data-scan-cooldown-label]`): icon `fa-clock`, `#status` = `"Tunggu <N> detik sebelum bisa absen lagi."`, subtitle `"Scan kembali setelah hitung mundur selesai."`, button disabled `"Scan Lagi (<N> dtk)"` (`js/scan.js:L780-818`).
   - Location error (`.status-error.status-location-error`): icon `fa-location-dot`, amber card (`L7913-7930`), `#status` = `"Gagal mengambil lokasi. Mohon aktifkan lokasi/GPS Anda dan pastikan izin lokasi diberikan, lalu tekan Scan Lagi."`, subtitle `"Mohon aktifkan lokasi/GPS Anda terlebih dahulu, lalu coba presensi kembali."`. Sticky until user taps `Scan Lagi` (`L16290-16482, L17480-17502`).
   - Device error (`.status-error.status-device-error`): icon `fa-mobile-screen`, red icon (`L331-333`), subtitle `"Silakan logout kemudian login kembali, lalu coba presensi kembali."`. Sticky until user taps `Scan Lagi`.
   - Other error (`.status-error`): icon `fa-circle-exclamation`, red icon, subtitle `"Silakan periksa pesan di atas lalu coba kembali."`.

## Computed styles at 390x844 (measured in Edge 159 + CSS/JS)

| Element | Computed style & box at 390x844 | Source |
| --- | --- | --- |
| `#btnScan` (initial / idle) | `350 x 56 px`; `margin: 12px auto 0`; `padding: 12px 18px`; `border-radius: 18px`; **`background: rgb(0, 128, 0)` (`#008000`)** (inline JS `style.background = "green"` beats CSS `linear-gradient` at `L188` without `!important`); `color: #fff`; `font-size: 15px; font-weight: 900`; `box-shadow: 0 8px 18px rgba(90,45,18,.22)`; `::before` QR icon `17px` | `scan.html:L180-231`, `js/scan.js:L987, L1057` |
| `#btnScan.scan-stop` | Inline `style.background = "red"` (`js/scan.js:L706`) beats `L266` (no `!important`), while `::before` (`\f28d`) and `::after` (`"Stop Scan"`) replace text via `font-size: 0 !important` | `scan.html:L261-286`, `js/scan.js:L706` |
| `#btnScan.scan-retry` | **`background: linear-gradient(135deg, #15803d, #22c55e) !important`** (`!important` beats inline `style.background = "green"`); `::before` `\f2f9` + `::after` `"Scan Lagi"` (or `attr(data-scan-cooldown-label)` during cooldown) | `scan.html:L8081-8115` |
| `#btnScan.scan-complete` | `width: fit-content !important; min-width: 190px; min-height: 44px !important; padding: 10px 20px !important; margin: 18px auto 20px !important; border-radius: 999px !important; font-size: 14px !important; gap: 8px !important`; inline `background: gray; opacity: 0.5` (`js/scan.js:L1050-1052`) beats `L238` green gradient (verified in `home-complete.png`); `::before` `\f058` `16px !important` | `scan.html:L237-250, L7685-7715`, `js/scan.js:L1049-1052` |
| `.scan-status-card` | `315 x 87.3 px` (`90%` of 350 px); `margin: 12px auto 10px`; `padding: 12px 14px`; 2-col grid `46px 1fr`, `column-gap: 12px`; `border-radius: 18px`; `background: linear-gradient(135deg, #ffffff, #fff7ef)`; `border: 1px solid rgba(121,59,2,.12)`; `box-shadow: 0 7px 18px rgba(90,45,18,.08)`. Location error overrides to `#fffaf0 -> #fff4df !important` (`L7913`) | `scan.html:L68-86, L7913-7916, L8108-8111` |
| `.scan-status-icon` | `46 x 46 px`, `border-radius: 14px`, `font-size: 18px`, `color: #fff`; default `#7a3b12 -> #a16207`, success `#15803d -> #22c55e`, error `#b91c1c -> #ef4444`, location-error `#d97706 -> #f59e0b !important`, processing `#8a470f -> #b86a06 !important`, stopped `#475569 -> #64748b` | `scan.html:L88-101, L310-333, L7853-7921` |
| `#status` | `font-size: 14px; line-height: 1.28; font-weight: 900; color: #4b2a16` (`#8a4308 !important` on location error) | `scan.html:L119-135, L7923-7925` |
| `.scan-status-copy small` | `margin-top: 3px; font-size: 9px; line-height: 1.25; font-weight: 700; color: #9a7256` (`#9a5b20 !important` & `800 !important` on location error) | `scan.html:L137-144, L7927-7935` |
| `.info-box` | `w= 315 px` (`h= 288.7 px` with quote); `margin: 0 auto 96px; padding: 13px; border-radius: 18px; background: linear-gradient(180deg, #ffffff, #fffaf6); border: 1px solid rgba(121,59,2,.12); box-shadow: 0 7px 20px rgba(90,45,18,.08)` (`margin-top: 0 !important` when `scan-complete` sibling, `L7713`) | `scan.html:L885-895, L1623-1625, L7712-7715, L8053-8057` |
| `.presensi-card-grid` | `287 x 62.1 px`; 2 equal columns, `gap: 8px` | `scan.html:L937-941` |
| `.presensi-card-item` | `139.5 x 62.1 px`; `padding: 9px 10px; border-radius: 14px; gap: 8px; background: #fff; border: 1px solid rgba(121,59,2,.10); box-shadow: 0 4px 11px rgba(90,45,18,.05)` | `scan.html:L943-955` |
| `.presensi-card-item-icon` | `31 x 31 px`, `border-radius: 10px`, `font-size: 13px`; masuk `#ecfdf5` / `#15803d`; pulang `#eff6ff` / `#1d4ed8` | `scan.html:L957-993` |
| `.presensi-card-item-copy small` | `font-size: 8.5px; font-weight: 800; color: #9a7256; line-height: 1.1` | `scan.html:L999-1005` |
| `.presensi-card-item-copy strong` | `margin-top: 2px; font-size: 14px; font-weight: 900 !important; color: #5a2d12 !important; line-height: 1.1` | `scan.html:L1007-1014` |
| `.quote-hari-ini` | `287 x 178.6 px` (sample); `margin-top: 12px; margin-bottom: 8px; padding: 14px 15px; border-radius: 19px; background: linear-gradient(180deg, #fffaf6, #fff3ea); border: 1px solid #ead3c1; font-size: 13px; line-height: 1.58; font-family: Georgia, "Times New Roman", Inter, sans-serif; box-shadow: 0 5px 14px rgba(121,59,2,.10); text-align: center` | `scan.html:L1587-1603, L8025-8036` |
| `.quote-sapaan` | `margin-bottom: 7px !important; font-family: Inter, Arial, sans-serif; font-size: 15px; font-style: normal; font-weight: 900; color: #5a2d12; line-height: 1.35` | `scan.html:L2297-2305, L3206-3208` |
| `.quote-isi` | `color: #68310f; font-style: italic`; wrapped with `“` / `”` (`19px`, `#b98a62`) | `scan.html:L2346-2363` |

## Defects & API / UI-rule notes

- `.scan-status-copy small` (`9px`), `.presensi-card-item-copy small` (`8.5px`) are below `11 sp` minimum (`.agents/rules/ui-design.md`).
- Web uses `attendance/status_today`; Rust API uses `GET /v1/schedule/today` returning `{status, open_since, last_scan, earliest_checkout, schedule:{date, source, shifts}}` (`.agents/docs/api-contract.md:L29, L40`).
- Quote system & shift-3 label are client-side logic using local quote pools + `schedule/today` (and `holidays-id.json` if D2 approved).
